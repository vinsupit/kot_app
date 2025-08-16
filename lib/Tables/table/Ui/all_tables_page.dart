import 'dart:convert';
import 'package:carousel_slider/carousel_controller.dart';
import 'package:carousel_slider/carousel_options.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:table_chair/Tables/table_items/Ui/item.dart';
import '../../../Chairs/chair/Ui/table_chair_page.dart';
import '../../../Chairs/chair_items/Ui/item.dart';
import '../../../Icons/table_icons.dart';
import '../../../constants.dart';
import '../../../drawerShow.dart';
import '../Data/GetTableResponseData.dart' as RestaurantTable;
import '../Data/GetTableResponseData.dart';
import 'ordered_list.dart';

enum AllTableState { initial, loading, failed, success }

class FirstTables extends StatefulWidget {
  static String? tableNo;
  static int? tableId;
  static num? active;
  static String? members;
  static List<RestaurantTable.Table> tableList = [];

  const FirstTables({super.key});

  @override
  State<FirstTables> createState() => _TablesState();
}

class _TablesState extends State<FirstTables> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  AllTableState allTableState = AllTableState.initial;
  List imageList = [
    {"id": 1, "image_path": 'images/food.jpg'},
    {"id": 2, "image_path": 'images/dosa.jpg'},
    {"id": 3, "image_path": 'images/meals.jpg'}
  ];
  final CarouselController carouselController = CarouselController();
  int currentIndex = 0;

  @override
  void initState() {
    getTableData();
    super.initState();
  }

  Future getTableData() async {
    setState(() {
      allTableState = AllTableState.initial;
    });
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String token = prefs.getString('authToken') ?? "";
      String url = '$baseUrl/get_table';
      http.Response getTableResponse = await http
          .get(Uri.parse(url), headers: {"Authorization": "Bearer ${token}"});
      debugPrint(
          'getTableResponse = ${getTableResponse.statusCode}-${getTableResponse.body}');
      dynamic responseData = json.decode(getTableResponse.body);
      GetTableResponseData getTableResponseData =
          GetTableResponseData.fromJson(responseData);
      setState(() {
        FirstTables.tableList = getTableResponseData.table ?? [];
        allTableState = AllTableState.success;
      });
      debugPrint('Api call success');
    } catch (e) {
      debugPrint(e.toString());
      setState(() {
        allTableState = AllTableState.failed;
      });
    }
  }

  Widget buildTableStateWidget() {
    switch (allTableState) {
      case AllTableState.initial:
        return const Text("Welcome");
      case AllTableState.loading:
        return const CircularProgressIndicator();
      case AllTableState.success:
        return GridView.builder(
          shrinkWrap: true,
          itemCount: FirstTables.tableList.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 15,
            crossAxisSpacing: 10,
          ),
          itemBuilder: (BuildContext context, int index) {
            return CardDesign(
              text: FirstTables.tableList[index].tableNo.toString(),
              onTap: () {
                setState(() {
                  FirstTables.tableNo = FirstTables.tableList[index].tableNo;
                  FirstTables.members = FirstTables.tableList[index].members;
                  FirstTables.tableId = FirstTables.tableList[index].id as int;
                  FirstTables.active = FirstTables.tableList[index].active;
                });
                debugPrint('Status : ${FirstTables.active}');
                if (FirstTables.tableList[index].active == 0) {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const ItemList(),
                    ),
                  );
                } else {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => OrderedList(),
                    ),
                  );
                }
              },
              isActive: FirstTables.tableList[index].active == 0,
            );
          },
        );
      case AllTableState.failed:
        return const Text("Something went wrong");
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        key: _scaffoldKey,
        drawer: const Padding(
          padding: EdgeInsets.only(top: 30, bottom: 30),
          child: Drawer(
            child: MainDrawer(),
          ),
        ),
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
              onPressed: () {
              Navigator.of(context).pop();
              },
            ),
          ),
          title: const Text(
            'All Tables',
            style: TextStyle(
              fontSize: 25.0,
              fontFamily: 'RobotoSlab',
              color: Colors.white,
            ),
          ),
        ),
        body: Stack(
          // Background Image Container
          children: [
            Container(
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
            ),
            SingleChildScrollView(
              child: Center(
                child: RefreshIndicator(
                  onRefresh: () async {
                    print('Started');
                    await getTableData();
                    print('Completed');
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        decoration: const BoxDecoration(
                          image: DecorationImage(
                            image: AssetImage('images/logoss.png'),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(
                            top: 130.0, left: 20.0, right: 20.0),
                        child: buildTableStateWidget(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CardDesign extends StatelessWidget {
  // static bool isBooked=false;
  const CardDesign(
      {super.key,
      required this.text,
      required this.onTap,
      required this.isActive});
  final String text;
  final void Function() onTap;
  final bool isActive;
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      // isActive ? onTap : null,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.black, width: 2),
          borderRadius: BorderRadius.circular(10.0),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 10.0),
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: Colors.black,
                    fontSize: 23.0,
                    fontWeight: FontWeight.bold),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 5),
              child: Icon(
                TableIcon.group,
                size: 35.0,
                color: isActive ? Colors.black : Colors.red,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
