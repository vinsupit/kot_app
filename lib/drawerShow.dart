import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'Login/login_page.dart';
import 'Tables/table/Ui/about_page.dart';
import 'Tables/table/Ui/contact_page.dart';
import 'Tables/table/Ui/help_page.dart';
import 'constants.dart';

class MainDrawer extends StatefulWidget {
  const MainDrawer({super.key});

  @override
  State<MainDrawer> createState() => _MainDrawerState();
}

class _MainDrawerState extends State<MainDrawer> {
  void logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String token = prefs.getString('authToken') ?? "";
    try {
      final response = await http.post(
          Uri.parse('$baseUrl/logout'),
          headers: {"Authorization": "Bearer $token"}
      );

      if (response.statusCode == 200) {
        debugPrint('Logout successfully');
        prefs.clear();
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (context) {
              return waiter();
            }));
      } else {
        debugPrint('Logout failed:${response.body}');
      }
    } catch (e) {
      debugPrint('Error during logout: $e');
    }
  }


  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.only(top: 80.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Padding(
                padding: EdgeInsets.only(
                  left: 15.0,
                  right: 5.0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [],
                ),
              ),
              CircleAvatar(
                radius: 50,
                backgroundColor: Colors.white70,
                child: Image.asset('images/profile.png', height: 300),
              ),
            ],
          ),
        ),
        const SizedBox(
          height: 20.0,
        ),
        ListTile(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) {
              return ContactPage();
            }),
          ),
          leading: const Icon(
            Icons.phone_android,
            color: Colors.teal,
          ),
          title: const Text(
            "Contacts",
            style: TextStyle(
              // fontFamily: 'Poppins',
              fontSize: 18,
              fontFamily: 'RobotoSlab',
              fontWeight: FontWeight.w500,
              color:  Colors.red,
            ),
          ),
        ),
        ListTile(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) {
              return AboutKOTPage();
            }),
          ),
          leading: const Icon(
            Icons.support,
            color:  Colors.teal,
          ),
          title: const Text(
            "About",
            style: TextStyle(
              fontFamily: 'RobotoSlab',
              // fontFamily: 'Poppins',
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color:  Colors.red,
            ),
          ),
        ),
        const SizedBox(
          height: 10.0,
        ),
        ListTile(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) {
              return HelpPage();
            }),
          ),
          leading: const Icon(
            Icons.help_outline_sharp,
            color:  Colors.teal,
          ),
          title: const Text(
            "Help",
            style: TextStyle(
              fontFamily: 'RobotoSlab',
              // fontFamily: 'Poppins',
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color:  Colors.red,
            ),
          ),
        ),
        const SizedBox(
          height: 90.0,
        ),
        Center(
          child: Container(
            height: 44,
            width: 138,
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(30.0)),
              color:  Colors.red,
            ),
            child: MaterialButton(
              onPressed: () {
                logout();
              },
              child: const Row(
                children: [
                  SizedBox(width: 5.0),
                  Icon(Icons.logout, color: Colors.white),
                  SizedBox(width: 5.0),
                  Text(
                    'Log Out',
                    style: TextStyle(
                      // fontFamily: 'Poppins',
                        fontSize: 16,
                        fontFamily: 'RobotoSlab',
                        fontWeight: FontWeight.w500,
                        color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
        ),
      ]),
    );
  }
}
