import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:table_chair/Chairs/chair/Ui/table_chair_page.dart';
import '../../chair_items/Ui/item.dart';
import '../../chair_verify/Ui/chairOrderedList.dart';
import '../Data/GetChairResponseData.dart';
import '../Data/PostReorderData.dart';

class Chair extends StatefulWidget {
  static num? tableId;
  static late List<ChairDetails> chairList;
  static List<TableData> tableArray = [];
  static List<String> selectedChairs = [];
  static List<String> selectedChairsString = [];
  static late String selectedChairsString3;
  static List<String> selectedChairIds = [];
  static late String selectedChairsStringId;

  const Chair({Key? key}) : super(key: key);

  @override
  State<Chair> createState() => _ChairState();
}

class _ChairState extends State<Chair> {
  Future getChair() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String token = prefs.getString('authToken') ?? "";
      String url = 'https://respos.vinsupinfotech.com/public/api/get_chair';
      http.Response getChairResponse = await http.get(
        Uri.parse(url),
        headers: {"Authorization": "Bearer $token"},
      );
      dynamic responseData = json.decode(getChairResponse.body);
      if (getChairResponse.statusCode == 200) {
        Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (c, a1, a2) => const Chair(),
            transitionsBuilder: (c, anim, a2, child) =>
                FadeTransition(opacity: anim, child: child),
            transitionDuration: const Duration(milliseconds: 1000),
          ),
        );
      } else {
        print("Failed");
      }
      if (responseData != null) {
        Chair.tableArray = [];
        responseData.forEach((dynamic tableJsonData) {
          Chair.tableArray.add(TableData.fromJson(tableJsonData));
        });
      }
      TableData getChairResponseData = TableData.fromJson(responseData);
      debugPrint('Api call success');

      debugPrint(
        'getChairResponse = ${getChairResponse.statusCode}-${getChairResponse.body}',
      );
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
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
                  Icons.arrow_back_ios,
                  size: 30,
                  color: Colors.white,
                ),
                onPressed: () => {
                      Chair.selectedChairs.clear(),
                      Navigator.push(
                        context,
                        PageRouteBuilder(
                          pageBuilder: (c, a1, a2) => const Home(),
                          transitionsBuilder: (c, anim, a2, child) =>
                              FadeTransition(opacity: anim, child: child),
                          transitionDuration:
                              const Duration(milliseconds: 1000),
                        ),
                      ),
                    }),
          ),
          title: const Text(
            'All Chairs',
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
        body: Container(
          width: 500,
          height: MediaQuery.of(context).size.height,
          decoration: BoxDecoration(
            image: DecorationImage(
              image: const AssetImage('images/chair img7.png'),
              fit: BoxFit.cover,
              colorFilter: ColorFilter.mode(
                Colors.black.withOpacity(0.0),
                BlendMode.darken,
              ),
            ),
          ),
          child: SingleChildScrollView(
            child: RefreshIndicator(
              onRefresh: () async {
                print('Started');
                await getChair();
                print('Completed');
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 80.0, width: 10),
                  Card(
                    child: GridView.builder(
                      physics: const ScrollPhysics(),
                      shrinkWrap: true,
                      itemCount: Chair.tableArray.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 1,
                        mainAxisSpacing: 50,
                        crossAxisSpacing: 80,
                        childAspectRatio: 3 / 3,
                      ),
                      itemBuilder: (BuildContext context, int index) {
                        return table_box(
                          members: Chair.tableArray[index].chairDetails?.length
                              .toString(),
                          text: Chair.tableArray[index].tableName.toString(),
                          onTableIdSelected: (selectedTableId) {
                            setState(() {
                              Chair.tableId = selectedTableId;
                            });
                            debugPrint('Selected Table ID: $selectedTableId');
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class table_box extends StatefulWidget {
  final String? members;
  final String text;

  final Function(int) onTableIdSelected;

  const table_box({
    Key? key,
    this.members,
    required this.text,
    required this.onTableIdSelected,
  }) : super(key: key);

  @override
  State<table_box> createState() => _table_boxState();
}

class _table_boxState extends State<table_box> {
  Dio dio = Dio();
  Future postChairData() async {
    PostReorderData postReorderData = PostReorderData(
      chair: [1, 2, 3],
    );
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String token = prefs.getString('authToken') ?? "";
      dio.options.headers['content-Type'] = 'application/json';
      dio.options.headers['Authorization'] = 'Bearer $token';
      var response = await dio.post(
        "https://respos.vinsupinfotech.com/public/api/get_chair_data",
        data: postReorderData.toJson(),
      );
      if (response.statusCode == 200) {
        Chair.selectedChairs.clear();
        ChairItemList.selectedItemsMap.clear();
        print('PostChairData Success');
      } else {
        print('Error: ${response.statusCode}');
      }
    } catch (e, stack) {
      print(e.toString());
      debugPrint(stack.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    int numberOfMembers = int.tryParse(widget.members ?? '0') ?? 0;
    void selectedChairId() {
      widget.onTableIdSelected(Chair.tableArray
          .firstWhere(
            (table) => table.tableName.toString() == widget.text,
          )
          .tableId!
          .toInt());
      Chair.selectedChairsString3 =
          Chair.selectedChairs.map((chair) => '"$chair"').join(', ');

      String selectedChairsString = jsonEncode(Chair.selectedChairs);
      print(' List String ${selectedChairsString}');
      List<num> selectedChairIds = Chair.tableArray
          .firstWhere(
            (table) => table.tableName.toString() == widget.text,
          )
          .chairDetails!
          .where(
              (chairDetail) => Chair.selectedChairs.contains(chairDetail.name))
          .map((chairDetail) => chairDetail.id!)
          .toList();

      print('Selected Chair Ids: $selectedChairIds');
      Chair.selectedChairsString3 =
          selectedChairIds.map((chair) => '$chair').join(', ');
      print('String:${Chair.selectedChairsString3}');
      Chair.selectedChairsStringId = jsonEncode(selectedChairIds);
      print('List chair id String ${Chair.selectedChairsStringId}');
    }

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Container(
        height: 220,
        width: 215,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.black, width: 4),
          borderRadius: BorderRadius.circular(10.0),
        ),
        child: Card(
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(10.0),
            child: ListView(
              shrinkWrap: true,
              children: [
                // const SizedBox(
                //   height: 25,
                // ),
                Center(
                  child: Text(
                    widget.text,
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const ScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 15,
                    crossAxisSpacing: 20,
                    childAspectRatio: 4 / 2,
                  ),
                  itemCount: numberOfMembers,
                  itemBuilder: (context, int index) {
                    return chair_box(
                      isActive: Chair.tableArray
                          .firstWhere(
                            (table) =>
                                table.tableName.toString() == widget.text,
                          )
                          .chairDetails![index],
                      text: Chair.tableArray
                              .firstWhere(
                                (table) =>
                                    table.tableName.toString() == widget.text,
                              )
                              .chairDetails?[index]
                              .name ??
                          "Unknown",
                    );
                  },
                ),
                const SizedBox(
                  height: 20,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 30, left: 10),
                      child: Container(
                        width: 100,
                        height: 25,
                        child: ElevatedButton(
                          onPressed: () {
                            if (Chair.selectedChairs.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content:
                                      Text('Please select at least one chair.'),
                                ),
                              );
                            } else {
                              // Check if chairs are from different tables
                              List<String> selectedTables = Chair.selectedChairs
                                  .map((chairName) => Chair.tableArray
                                      .firstWhere(
                                        (table) => table.chairDetails!.any(
                                            (chair) => chair.name == chairName),
                                      )
                                      .tableName
                                      .toString())
                                  .toSet()
                                  .toList();

                              if (selectedTables.length > 1) {
                                ScaffoldMessenger.of(context).showSnackBar(    // Show a Snackbar or message indicating chairs from different tables are selected
                                  const SnackBar(
                                    content: Text(
                                        'Please select chairs from only one table.',
                                    style: TextStyle(
                                      fontFamily: 'RobotoSlab',
                                      fontSize: 16
                                    ),),
                                  ),
                                );
                              } else {
                                selectedChairId();
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => OrderedData(),
                                  ),
                                );
                              }
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(50),
                            ),
                          ),
                          child: const Text(
                            'View KOT',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 10,
                              fontFamily: 'RobotoSlab',
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                    // SizedBox(
                    //   width: 15,
                    // ),
                    Padding(
                      padding: const EdgeInsets.only(top: 30, left: 10),
                      child: Container(
                        width: 100,
                        height: 25,
                        child: ElevatedButton(
                          onPressed: () {
                            if (Chair.selectedChairs.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content:
                                      Text('Please select at least one chair.',
                                        style: TextStyle(
                                            fontFamily: 'RobotoSlab',
                                            fontSize: 16
                                        ),),
                                ),
                              );
                            } else {
                              List<String> selectedTables = Chair.selectedChairs   // Check if chairs are from different tables
                                  .map((chairName) => Chair.tableArray
                                      .firstWhere(
                                        (table) => table.chairDetails!.any(
                                            (chair) => chair.name == chairName),
                                      )
                                      .tableName
                                      .toString())
                                  .toSet()
                                  .toList();

                              if (selectedTables.length > 1) {
                                ScaffoldMessenger.of(context).showSnackBar(     // Show a Snackbar or message indicating chairs from different tables are selected
                                  const SnackBar(
                                    content: Text(
                                        'Please select chairs from only one table...',
                                      style: TextStyle(
                                          fontFamily: 'RobotoSlab',
                                          fontSize: 16
                                      ),),
                                  ),
                                );
                              } else {
                                selectedChairId();
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ChairItemList(
                                        selectedChairs: Chair.selectedChairs),
                                  ),
                                );
                              }
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(50),
                            ),
                          ),
                          child: const Text(
                            'Next',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 10,
                              fontFamily: 'RobotoSlab',
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class chair_box extends StatefulWidget {
  final String text;
  final ChairDetails isActive;

  chair_box({
    Key? key,
    required this.text,
    required this.isActive,
  }) : super(key: key);

  @override
  State<chair_box> createState() => _chair_boxState();
}

class _chair_boxState extends State<chair_box> {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 90,
      width: 90,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black, width: 2),
        borderRadius: BorderRadius.circular(10.0),
      ),
      child: InkWell(
        onTap: () {
          setState(() {
            if (Chair.selectedChairs.contains(widget.text)) {
              Chair.selectedChairs.remove(widget.text);
            } else {
              Chair.selectedChairs.add(widget.text);
            }
          });
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Row(
              children: [
                Checkbox(
                  activeColor: Colors.red,
                  checkColor: Colors.white,
                  value: Chair.selectedChairs.contains(widget.text),
                  onChanged: (newValue) {
                    setState(() {
                      if (Chair.selectedChairs.contains(widget.text)) {
                        Chair.selectedChairs.remove(widget.text);
                      } else {
                        Chair.selectedChairs.add(widget.text);
                      }
                    });
                  },
                ),
                Text(
                  widget.text,
                  style: const TextStyle(
                    fontSize: 15,
                    fontFamily: 'RobotoSlab',
                    color: Colors.black,
                  ),
                ),
              ],
            ),
            Icon(Icons.chair_rounded,
                size: 20,
                color: widget.isActive.status == 0 ? Colors.black : Colors.red),
          ],
        ),
      ),
    );
  }
}
