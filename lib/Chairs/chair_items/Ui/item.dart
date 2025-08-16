import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../Tables/table_verify/Data/PostTableOrderData.dart';
import '../../chair/Ui/chairs_page.dart';
import '../../chair_verify/Ui/chair_verify.dart';
import '../Data/GetCategoryResponseData.dart';
import '../Data/GetItemResponseData1.dart';
import 'ink_well_box.dart';
import 'package:http/http.dart' as http;

enum AllCategoryState {Initial, Loading, Failed, Success}

bool isExpanded = false;

class ChairItemList extends StatefulWidget {
  static Map<String, Submition> selectedItemsMap = {};
  final List<String> selectedChairs;
  const ChairItemList({
    super.key,
    required this.selectedChairs,
  });

  @override
  State<ChairItemList> createState() => _ChairItemListState();
}

class _ChairItemListState extends State<ChairItemList> {
  AllCategoryState allCategoryState = AllCategoryState.Success;
  List<Category> categoryList = [];
  late TextEditingController searchController = TextEditingController();

  int? selectedCategoryId;
  String? searchQuery = '';
  String? selectedCategoryName;
  num? selectedItemId;
  void onSearchChanged(String query) {
    setState(() {
      searchQuery = query;
    });
    getItemData();
  }

  @override
  void initState() {
    super.initState();
    getCategoryData();
  }

  List<ItemData> getFilteredItems() {
    return itemDataList
        .where((item) =>
            item.itemName!.toLowerCase().contains(searchQuery!.toLowerCase()))
        .toList();
  }

  List<ItemData> itemDataList = [];

  Future getItemData() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String token = prefs.getString('authToken') ?? "";
      String url =
          'https://respos.vinsupinfotech.com/public/api/get_item/$selectedCategoryId?search=$searchQuery';
      http.Response response = await http
          .get(Uri.parse(url), headers: {"Authorization": "Bearer $token"});
      dynamic responseData = json.decode(response.body);
      GetItemResponseData1 getItemResponseData1 =
          GetItemResponseData1.fromJson(responseData);
      setState(() {
        itemDataList = getItemResponseData1.itemData ?? [];
      });
      debugPrint('Itemlist Api call success');
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  Future getCategoryData() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String token = prefs.getString('authToken') ?? "";
      String url = 'https://respos.vinsupinfotech.com/public/api/get_category';
      http.Response response = await http.get(Uri.parse(url),
          headers: {"Authorization": "Bearer  $token"});
      dynamic responseData = json.decode(response.body);
      GetCategoryResponseData getCategoryResponseData =
          GetCategoryResponseData.fromJson(responseData);
      setState(() {
        categoryList = getCategoryResponseData.category ?? [];
      });
      showDialogCustom();
      debugPrint('category Api call success');
    } catch (e) {
      setState(() {
        allCategoryState = AllCategoryState.Failed;
      });
      debugPrint(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 5.0,
          toolbarHeight: 90,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new,
              color: Colors.white,
              size: 26.0,
            ),
              onPressed: () => {
                Chair.selectedChairs.clear(),
                ChairItemList.selectedItemsMap.clear(),
                Navigator.push(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (c, a1, a2) => const Chair(),
                    transitionsBuilder: (c, anim, a2, child) =>
                        FadeTransition(opacity: anim, child: child),
                    transitionDuration:
                    const Duration(milliseconds: 1000),
                  ),
                ),
              }),

          title: Text(
            'Items (Chair No : ${widget.selectedChairs.join(", ")})',
            style: const TextStyle(
                fontSize: 20.0, fontFamily: 'RobotoSlab', color: Colors.white),
          ),
          flexibleSpace: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: <Color>[const Color(0xFFe7333c), Colors.red.shade300],
              ),
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(26.0),
              ),
            ),
          ),
        ),
        body: SingleChildScrollView(
          scrollDirection: Axis.vertical,
          physics: const ScrollPhysics(),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextField(
                  onChanged: onSearchChanged,
                  controller: searchController,
                  decoration: InputDecoration(
                    labelText: 'Search',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20.0),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 5.0),
                child: Container(
                  margin: const EdgeInsets.only(left: 24, right: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Text(
                            selectedCategoryName ?? "None",
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 20.0,
                              fontFamily: 'RobotoSlab',
                            ),
                          )
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const ScrollPhysics(),
                  scrollDirection: Axis.vertical,
                  itemCount: getFilteredItems().length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 7,
                    crossAxisSpacing: 7,
                  ),
                  itemBuilder: (BuildContext context, int index) {
                    return InkWell(
                      onTap: () {
                        setState(() {
                          selectedItemId = itemDataList[index].id;
                          print("Selected Item ID: $selectedItemId");
                        });
                      },
                      child: ItemMenuWidget(
                        rupees: getFilteredItems()[index].price.toString(),
                        pName: getFilteredItems()[index].itemName.toString(),
                        key: UniqueKey(),
                        data: getFilteredItems()[index],
                      ),
                    );
                  },
                ),
              ),
              // GridViewDesign(),
            ],
          ),
        ),
        bottomNavigationBar: const BlackBottomNavBar(),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            showDialogCustom();
          },
          tooltip: 'Center FAB',
          backgroundColor: Colors.white,
          child: const Icon(Icons.arrow_upward, size: 35, color: Colors.black),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      ),
    );
  }

  void showDialogCustom() {
    showModalBottomSheet<dynamic>(
      constraints: BoxConstraints.loose(
        Size(
          MediaQuery.of(context).size.width,
          MediaQuery.of(context).size.height * 0.65,
        ),
      ),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(50),
          topRight: Radius.circular(50),
        ),
      ),
      isDismissible: true,
      backgroundColor: Colors.transparent,
      useRootNavigator: true,
      context: context,
      builder: (context) {
        return Container(
          margin: const EdgeInsets.only(right: 20, left: 20, bottom: 70.0),
          width: 380,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30.0),
            border: Border.all(
              color: Colors.red,
              width: 3,
            ),
          ),
          child: ListView.builder(
            itemBuilder: (_, pos) {
              return Column(
                children: [
                  ListTile(
                    title: Text(
                      "  ${categoryList[pos].categoryName}",
                      style: const TextStyle(
                          fontFamily: 'RobotoSlab',
                          fontSize: 22,
                          fontWeight: FontWeight.w600),
                    ),
                    onTap: () {
                      setState(() {
                        selectedCategoryId = categoryList[pos].id as int?;
                        selectedCategoryName = categoryList[pos].categoryName;
                        debugPrint("$selectedCategoryId");
                      });
                      Navigator.of(context).pop();
                      getItemData();
                    },
                  ),
                  const DividerLine(),
                ],
              );
            },
            itemCount: categoryList.length,
          ),
        );
      },
    );
  }
}

class BlackBottomNavBar extends StatefulWidget {
  const BlackBottomNavBar({Key? key}) : super(key: key);

  @override
  State<BlackBottomNavBar> createState() => _BlackBottomNavBarState();
}

class _BlackBottomNavBarState extends State<BlackBottomNavBar> {
  @override
  Widget build(BuildContext context) {
    return BottomAppBar(
      color: Colors.black,
      shape: const CircularNotchedRectangle(),
      child: Column(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              InkWell(
                onTap: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (context) =>
                          VerifyChairs(selectedChairs: Chair.selectedChairs),
                    ),
                  );
                },
                child: Row(
                  children: [
                    const Text(
                      'View Order',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18.0,
                        fontFamily: 'RobotoSlab',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 100),
                    Lottie.asset('assets/right arrow.json'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ListTileName extends StatelessWidget {
  late String name;
  final void Function() ontap;

  ListTileName({super.key, required this.name, required this.ontap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: ontap,
      title: Text(
        name,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 22),
      ),
    );
  }
}

class DividerLine extends StatelessWidget {
  const DividerLine({super.key});

  @override
  Widget build(BuildContext context) {
    return const Divider(
      height: 7,
      color: Colors.grey,
      thickness: 0.2,
      indent: 5,
      endIndent: 5,
    );
  }
}
