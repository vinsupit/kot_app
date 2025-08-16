import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:table_chair/Chairs/chair/Ui/chairs_page.dart';
import 'package:table_chair/Tables/table_items/Ui/item.dart';
import '../../../Chairs/chair_items/Ui/item.dart';
import '../../../constants.dart';
import '../../table_verify/Data/PostTableOrderData.dart';
import '../Data/GetReorderData.dart';
import 'all_tables_page.dart';

class OrderedList extends StatefulWidget {
  OrderedList({
    Key? key,
  }) : super(key: key);
  @override
  State<OrderedList> createState() => _OrderedListState();
}

class _OrderedListState extends State<OrderedList> {
  TextEditingController tableController = TextEditingController();
  TextEditingController nameController = TextEditingController();
  TextEditingController contactController = TextEditingController();
  TextEditingController totalController = TextEditingController();
  Dio dio = Dio();
  String status = "1";

  Map<String, int> calculateOverallTotal() {
    Map<String, int> overallTotalMap = {};
    for (GetReorderData data in getData) {
      String itemName = data.name ?? '';
      int quantity = data.qty ?? 0;
      num price = data.price ?? 0;

      if (overallTotalMap.containsKey(itemName)) {
        overallTotalMap[itemName] = overallTotalMap[itemName]! + quantity;
      } else {
        overallTotalMap[itemName] = quantity;
      }
    }
    return overallTotalMap;
  }

  num calculateOverallTotalPriceForAllItems(List<GetReorderData> dataList) {
    return dataList.fold(
        0, (sum, item) => sum + (item.price ?? 0) * (item.qty ?? 0));
  }

  num calculateOverallTotalPrice(
      String itemName, List<GetReorderData> dataList) {
    final items = dataList.where((data) => data.name == itemName).toList();
    return items.fold(
        0, (sum, item) => sum + (item.price ?? 0) * (item.qty ?? 0));
  }

  void postOrder(String contactNumber, name) async {
    List<Submition> submitions = calculateOverallTotal().entries.map((entry) {
      String itemName = entry.key;
      int overallQuantity = entry.value;
      List itemId=getIdForItem(itemName, getData);
      List command = getCommandsForItem(itemName, getData);
      List prices = getPriceForItem(itemName, getData);
      num totalPrice = prices.fold(0, (a, b) => a + b);
      return Submition(
        itemId: itemId.toString(),
          itemName: itemName,
          itemQuantity: overallQuantity,
          itemPrice: totalPrice.toString(),
          command: command.join(),
          chair: 'A1');
    }).toList();
    PostTableOrderData postTableOrderData = PostTableOrderData(
      customerContact: contactNumber,
      submition: submitions,
      customerName: name,
      tableId: FirstTables.tableId.toString(),
    );

    debugPrint('Request = ${postTableOrderData.toJson()}');

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String token = prefs.getString('authToken') ?? "";
      dio.options.headers['content-Type'] = 'application/json';
      dio.options.headers['Authorization'] = token;
      var response = await dio.post(
          "$baseUrl/get_order",
          data: postTableOrderData);
      if (response.statusCode == 200) {
        showBillDialog(context);
        ChairItemList.selectedItemsMap.clear();
        setState(() {
          getData.clear();
        });
        print('Success');
      }
    } catch (e, stack) {
      print(e.toString());
      debugPrint(stack.toString());
    }
  }

  List<GetReorderData> getData = [];

  Future<void> getItemData() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String token = prefs.getString('authToken') ?? "";
      Response response = await dio.get(
        "$baseUrl/get_kot_data/${FirstTables.tableId}",
        options: Options(
          headers: {
            'Authorization': "Bearer ${token}",
          },
        ),
      );
      if (response.statusCode == 200) {
        List<GetReorderData> orderList = List<GetReorderData>.from(
          response.data.map((item) => GetReorderData.fromJson(item)),
        );
        for (GetReorderData order in orderList) {
          print(
            'ID: ${order.name},'
            ' Item ID: ${order.id},'
            ' Quantity: ${order.qty},'
            'Price:${order.price}',
            // 'chair_name:${order.chairName}'
          );
          setState(() {
            getData = orderList;
          });
        }
      } else {
        print('Error: ${response.statusCode}');
      }
    } catch (e, stack) {
      print(e.toString());
      debugPrint(stack.toString());
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    setState(() {
      tableController = TextEditingController(text: FirstTables.tableNo);
    });
    super.initState();
    getItemData();
  }

  void clearText() {
    nameController.clear();
    contactController.clear();
  }

  @override
  Widget build(BuildContext context) {
    Map<String, int> overallTotalMap = calculateOverallTotal();
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          backgroundColor: Colors.red,
          elevation: 5.0,
          toolbarHeight: 90,
          leading: Builder(
            builder: (context) => IconButton(
              icon: const Icon(
                Icons.arrow_back,
                size: 30,
                color: Colors.white,
              ),
              onPressed: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (context) => const FirstTables(),
                  ),
                );
              },
            ),
          ),
          title: const Text(
            'Ordered List',
            style: TextStyle(
              fontSize: 25.0,
              fontFamily: 'RobotoSlab',
              color: Colors.white,
            ),
          ),
          flexibleSpace: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: <Color>[const Color(0xFFe7333c), Colors.red.shade300],
              ),
            ),
          ),
        ),
        body: SingleChildScrollView(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 20.0, left: 20.0),
                child: Text(
                  'Table No : ${FirstTables.tableNo}',
                  style: TextStyle(
                    fontSize: 20.0,
                    fontFamily: 'RobotoSlab',
                    color: Colors.red.shade700,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(15.0),
                child: SingleChildScrollView(
                  // scrollDirection: Axis.horizontal,
                  child: Container(
                    height: 500,
                    // width: 550,
                    child: Padding(
                      padding: const EdgeInsets.only(
                          top: 10.0, left: 10.0, right: 10),
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            DataTable(
                              columnSpacing: 25,
                              columns: const [
                                DataColumn(
                                    label: Text(
                                  '#',
                                  style: TextStyle(
                                      fontFamily: 'RobotoSlab',
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15),
                                )),
                                DataColumn(
                                    label: Text(
                                  'Item',
                                  style: TextStyle(
                                      fontFamily: 'RobotoSlab',
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15),
                                )),
                                DataColumn(
                                    label: Text(
                                  'Qty',
                                  style: TextStyle(
                                      fontFamily: 'RobotoSlab',
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15),
                                )),
                                DataColumn(
                                    label: Text(
                                  'Price',
                                  style: TextStyle(
                                      fontFamily: 'RobotoSlab',
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15),
                                )),
                              ],
                              rows: overallTotalMap.entries.map((entry) {
                                final itemName = entry.key;
                                final quantity = entry.value;
                                // final price =
                                //     getPriceForItem(itemName, getData);
                                final totalPrice = calculateOverallTotalPrice(
                                    itemName, getData);
                                final commands =
                                    getCommandsForItem(itemName, getData);
                                final serialNumber = overallTotalMap.keys
                                        .toList()
                                        .indexOf(itemName) +
                                    1;

                                return DataRow(
                                  cells: [
                                    DataCell(
                                      Text(
                                        '${serialNumber}',
                                        style: const TextStyle(
                                          fontFamily: 'RobotoSlab',
                                          fontWeight: FontWeight.w500,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                    DataCell(
                                      Text(
                                        '$itemName',
                                        style: const TextStyle(
                                          fontFamily: 'RobotoSlab',
                                          fontWeight: FontWeight.w500,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                    DataCell(
                                      Text(
                                        '$quantity',
                                        style: const TextStyle(
                                          fontFamily: 'RobotoSlab',
                                          fontWeight: FontWeight.w500,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                    DataCell(
                                      Text(
                                        '${totalPrice}',
                                        style: const TextStyle(
                                          fontFamily: 'RobotoSlab',
                                          fontWeight: FontWeight.w500,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 5),
                            const Padding(
                              padding: EdgeInsets.only(left: 30.0),
                              child: Text(
                                '-----------------------------',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontFamily: 'RobotoSlab',
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.only(left: 30.0, top: 2),
                              child: Text(
                                'Total: ${calculateOverallTotalPriceForAllItems(getData)}',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontFamily: 'RobotoSlab',
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.only(left: 30.0),
                              child: Text(
                                '-----------------------------',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontFamily: 'RobotoSlab',
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(
                      width: 20.0,
                    ),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (context) => const ItemList(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.all(0),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(50),
                        ),
                      ),
                      child: Ink(
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(10),
                          // gradient: LinearGradient(
                          //   colors: [const Color(0xFFe7333c), Colors.red.shade300],
                          // ),
                          //  borderRadius: BorderRadius.circular(10),
                        ),
                        child: Container(
                          width: 100,
                          height: 40,
                          alignment: Alignment.center,
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.add_circle_outline_outlined,
                                color: Colors.white,
                                size: 18.0,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Add',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontFamily: 'RobotoSlab',
                                  fontSize: 18.0,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(
                      width: 8.0,
                    ),
                    ElevatedButton(
                      onPressed: () {
                        postOrder(
                          contactController.text.toString(),
                          nameController.text.toString(),
                        );
                        // _showConfirmationDialog();
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.all(0),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(50),
                        ),
                      ),
                      child: Ink(
                        decoration: BoxDecoration(
                          color: Colors.red,
                          // gradient: LinearGradient(
                          //   colors: [
                          //     const Color(0xFFe7333c), Colors.red.shade300
                          //   ],
                          // ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Container(
                          width: 100,
                          height: 40,
                          alignment: Alignment.center,
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.subject,
                                color: Colors.white,
                                size: 18.0,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Bill',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontFamily: 'RobotoSlab',
                                  fontSize: 18.0,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(
                height: 25,
              ),
            ],
          ),
        ),
      ),
    );
  }

  List getCommandsForItem(String itemName, List<GetReorderData> dataList) {
    final items = dataList.where((data) => data.name == itemName).toList();
    return items.map((item) => item.command ?? '').toList();
  }

  List getPriceForItem(String itemName, List<GetReorderData> dataList) {
    final items = dataList.where((data) => data.name == itemName).toList();
    return items.map((item) => item.price ?? 0).toList();
  }

  List getIdForItem(String itemName, List<GetReorderData> dataList) {
    final items = dataList.where((data) => data.name == itemName).toList();
    return items.map((item) => item.id ?? 0).toList();
  }
}

void showBillDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0),
        ),
        elevation: 0.0,
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.0),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Lottie.asset('assets/success.json'),
              const Text(
                'Success!',
                style: TextStyle(
                  fontSize: 24,
                  fontFamily: 'RobotoSlab',
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
              /*const SizedBox(height: 16),
              const Text(
                '',
                style: TextStyle(
                  fontSize: 18,
                  fontFamily: 'RobotoSlab',
                  color: Colors.black54,
                ),
                textAlign: TextAlign.center,
              ),*/
              const SizedBox(height: 24),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.push(
                    context,
                    PageRouteBuilder(
                      pageBuilder: (c, a1, a2) => const FirstTables(),
                      transitionsBuilder: (c, anim, a2, child) =>
                          FadeTransition(opacity: anim, child: child),
                      transitionDuration: const Duration(milliseconds: 1000),
                    ),
                  );
                },
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  child: Text(
                    'Got It',
                    style: TextStyle(
                      color: Colors.white,
                      fontFamily: 'RobotoSlab',
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}