import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../chair_verify/Data/PostTableOrderData.dart';
import '../../../Tables/table/Ui/all_tables_page.dart';
import '../../chair/Data/PostReorderData.dart';
import '../../chair/Data/PostReorderDataResponse.dart';
import '../../chair/Ui/chairs_page.dart';
import '../../chair_items/Ui/item.dart';

class OrderedData extends StatefulWidget {
  OrderedData({
    Key? key,
  }) : super(key: key);
  @override
  State<OrderedData> createState() => _OrderedDataState();
}

class _OrderedDataState extends State<OrderedData> {
  String? chairId;
  TextEditingController tableController = TextEditingController();
  TextEditingController nameController = TextEditingController();
  TextEditingController contactController = TextEditingController();
  TextEditingController totalController = TextEditingController();
  Dio dio = Dio();
  String status = "1";

  Map<String, int> calculateOverallTotal() {
    Map<String, int> overallTotalMap = {};
    for (PostReorderDataResponse data in getOrderData) {
      String itemName = data.itemName ?? '';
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

  num calculateOverallTotalPriceForAllItems(
      List<PostReorderDataResponse> dataList) {
    return dataList.fold(
        0, (sum, item) => sum + (item.price ?? 0) * (item.qty ?? 0));
  }

  num calculateOverallTotalPrice(
      String itemName, List<PostReorderDataResponse> dataList) {
    final items = dataList.where((data) => data.itemName == itemName).toList();
    return items.fold(
        0, (sum, item) => sum + (item.price ?? 0) * (item.qty ?? 0));
  }

  List<PostReorderDataResponse> getOrderData = [];
  void postChairId() async {
    List<String> cNames = Chair.selectedChairsString3.split(', ');
    List<num> cIds =
        cNames.map((String id) => num.tryParse(id.trim()) ?? 0).toList();
    PostReorderData postreorderData = PostReorderData(
      chair: cIds,
    );
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String token = prefs.getString('authToken') ?? "";
      dio.options.headers['content-Type'] = 'application/json';
      dio.options.headers['Authorization'] = '$token';
      var response = await dio.post(
          "https://respos.vinsupinfotech.com/public/api/get_chair_data",
          data: postreorderData.toJson());

      if (response.statusCode == 200) {
        List<PostReorderDataResponse> orderList =
            List<PostReorderDataResponse>.from(
          response.data.map((item) => PostReorderDataResponse.fromJson(item)),
        );
        for (PostReorderDataResponse order in orderList) {
          String? chairId = order.chairId;
         debugPrint('chair selected id :$chairId');
          debugPrint(
            'ID: ${order.itemName},'
            ' Item ID: ${order.id},'
            ' Quantity: ${order.qty},'
            'Price:${order.price}',
            // 'chair_name:${order.chairName}'
          );
          chairId = order.chairId;
          print(chairId);
          setState(() {
            getOrderData = orderList;
          });
        }
        debugPrint('Success');
        debugPrint('${postreorderData.toJson()}');
      }
    } catch (e, stack) {
      debugPrint(e.toString());
      debugPrint(stack.toString());
    }
  }

  void postOrder(String contactNumber, name) async {
    List<Submition> submitions = calculateOverallTotal().entries.map((entry) {
      String itemName = entry.key;
      int overallQuantity = entry.value;
      List itemId = getIdforItem(itemName, getOrderData);
      List command = getCommandsForItem(itemName, getOrderData);
      List prices = getPriceForItem(itemName, getOrderData);
      // List prices = calculateOverallTotalPrice(itemName, getData) as List;
      // Calculate the total price for the current item
      num totalPrice = prices.fold(0, (a, b) => a + b);
      return Submition(
        itemId: itemId.toString(),
        itemName: itemName,
        itemQuantity: overallQuantity,
        itemPrice: totalPrice.toString(),
        command: command.join(),
        chair: Chair.selectedChairs.toString(),
      );
    }).toList();
    PostTableOrderData postTableOrderData = PostTableOrderData(
      customerContact: contactNumber,
      submition: submitions,
      customerName: name,
      tableId: Chair.tableId.toString(),
    );

    debugPrint('Request = ${postTableOrderData.toJson()}');

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String token = prefs.getString('authToken') ?? "";
      dio.options.headers['content-Type'] = 'application/json';
      dio.options.headers['Authorization'] = '$token';
      var response = await dio.post(
          "https://respos.vinsupinfotech.com/public/api/get_order",
          data: postTableOrderData);
      if (response.statusCode == 200) {
        debugPrint('Success');
        Chair.selectedChairs.clear();
        ChairItemList.selectedItemsMap.clear();
        setState(() {
          getOrderData.clear();
        });
        showBillDialog(context);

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
    postChairId();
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
                Chair.selectedChairs.clear();
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (context) => Chair(),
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
                  'Chair No : ${Chair.selectedChairs}',
                  style: TextStyle(
                    fontSize: 18.0,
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
                                // DataColumn(
                                //     label: Text(
                                //       'Chair_ID',
                                //       style: TextStyle(
                                //           fontFamily: 'RobotoSlab',
                                //           fontWeight: FontWeight.w700,
                                //           fontSize: 15),
                                //     )),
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
                                    itemName, getOrderData);
                                final commands =
                                    getCommandsForItem(itemName, getOrderData);
                                final serialNumber = overallTotalMap.keys
                                        .toList()
                                        .indexOf(itemName) +
                                    1;
                                return DataRow(
                                  cells: [
                                    DataCell(
                                      Text(
                                        '$serialNumber',
                                        style: const TextStyle(
                                          fontFamily: 'RobotoSlab',
                                          fontWeight: FontWeight.w500,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                    // DataCell(
                                    //   Text(
                                    //     '$chairId',
                                    //     style: const TextStyle(
                                    //       fontFamily: 'RobotoSlab',
                                    //       fontWeight: FontWeight.w500,
                                    //       fontSize: 16,
                                    //     ),
                                    //   ),
                                    // ),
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
                                        '$totalPrice',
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
                                'Total: ${calculateOverallTotalPriceForAllItems(getOrderData)}',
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
                            builder: (context) => ChairItemList(
                              selectedChairs: Chair.selectedChairs,
                            ),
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
              SizedBox(
                height: 10,
              ),
            ],
          ),
        ),
      ),
    );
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
                // const ImageIcon(AssetImage('images/RedTick.png')),
                Lottie.asset('assets/success.json'),
                // const SizedBox(height: 16),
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
                    Navigator.of(context).pop(); // Close the success dialog
                    Navigator.push(
                      context,
                      PageRouteBuilder(
                        pageBuilder: (c, a1, a2) => const Chair(),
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
  List getCommandsForItem(
      String itemName, List<PostReorderDataResponse> dataList) {
    final items = dataList.where((data) => data.itemName == itemName).toList();
    return items.map((item) => item.command ?? '').toList();
  }

  List getPriceForItem(
      String itemName, List<PostReorderDataResponse> dataList) {
    final items = dataList.where((data) => data.itemName == itemName).toList();
    return items.map((item) => item.price ?? 0).toList();
  }

  List getIdforItem(String itemName, List<PostReorderDataResponse> dataList) {
    final items = dataList.where((data) => data.itemName == itemName).toList();
    return items.map((item) => item.itemId ?? 0).toList();
  }
}
