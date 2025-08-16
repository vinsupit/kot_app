import 'package:flutter/material.dart';
import '../../../Icons/table_icons.dart';
import '../../../Tables/table/Ui/all_tables_page.dart';
import '../../../drawerShow.dart';
import '../Data/GetChairResponseData.dart';
import 'chairs_page.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  Future getChairData() async {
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
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        resizeToAvoidBottomInset: false,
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
                Icons.sort,
                size: 30,
                color: Colors.white,
              ),
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          ),
          flexibleSpace: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 10.0, bottom: 10),
                child: Image.asset(
                  'images/saravana.png',
                  fit: BoxFit.fill,
                  // height: 100,
                  width: 180,
                ),
              ),
            ],
          ),
        ),
        body: Container(
          height: MediaQuery.sizeOf(context).height,
          // width:MediaQuery.sizeOf(context).width,
          width: 500,
          decoration: BoxDecoration(
            image: DecorationImage(
              image: const AssetImage('images/alltable.jpg'),
              fit: BoxFit.fill,
              colorFilter: ColorFilter.mode(
                Colors.white.withOpacity(0.2),
                BlendMode.lighten,
              ),
            ),
          ),
          child: Column(
            children: [
              const SizedBox(height: 110),
              Padding(
                padding: const EdgeInsets.only(left: 10.0, top: 10),
                child: Container(
                  height: 160,
                  width: 160,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.black, width: 3),
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  child: InkWell(
                    onTap: () {
                      Navigator.of(context).push(MaterialPageRoute(builder: (context)=> const FirstTables()));
                    },
                    child: const Column(
                      children: [
                        Padding(
                          padding: EdgeInsets.all(30.0),
                          child: Text(
                            'Tables',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: Colors.black,
                                fontSize: 24.0,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'RobotoSlab'
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.only(right: 5),
                          child: Icon(
                            TableIcon.group,
                            size: 40,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 50),
              Padding(
                padding: const EdgeInsets.only(
                    left: 10.0
                ),
                child: Container(
                  height: 160,
                  width: 160,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.black, width: 3),
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  child: InkWell(
                    onTap: () {
                      getChairData();
                    },
                    child: const Column(
                      children: [
                        Padding(
                          padding: EdgeInsets.all(30.0),
                          child: Text(
                            'Chairs',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: Colors.black,
                                fontSize: 24.0,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'RobotoSlab'),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.only(right: 5),
                          child: Icon(
                            Icons.chair,
                            size: 55,
                            color: Colors.black,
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
      ),
    );
  }
}
