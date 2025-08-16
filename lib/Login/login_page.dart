import 'dart:convert';
import 'package:email_validator/email_validator.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:table_chair/constants.dart';
import '../Chairs/chair/Ui/table_chair_page.dart';
class waiter extends StatefulWidget {
  // static String? authToken;
  @override
  State<waiter> createState() => _waiterState();
}

class _waiterState extends State<waiter> {
  @override
  void initState() {
    super.initState();
    checkLoginStatus();
  }

  Future<void> checkLoginStatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool loggedIn = (prefs.getString('authToken') ?? "").isNotEmpty;
    if (loggedIn) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) =>Home()),
      );
    }
  }

  final _formKey = GlobalKey<FormState>();
  bool pwdVisible = true;
  TextEditingController email = TextEditingController();
  TextEditingController pwd = TextEditingController();
  bool isLoading = false;
  void login(String email, password) async {
    setState(() {
      isLoading = true;
    });
    try {
      Response response = await post(
          Uri.parse('$baseUrl/res_login'),
          body: {'email': email, 'password': password});
      if (response.statusCode == 200) {
        dynamic data = jsonDecode(response.body);
        // waiter.authToken = data['token'];
        debugPrint(data['token']);
        debugPrint('Login successfully');
        SharedPreferences prefs = await SharedPreferences.getInstance();
        prefs.setString('authToken', data['token']);
        debugPrint('$prefs');
        Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (c, a1, a2) => Home(),
            transitionsBuilder: (c, anim, a2, child) =>
                FadeTransition(opacity: anim, child: child),
            transitionDuration: const Duration(milliseconds: 1000),
          ),
        );
      } else {
        debugPrint('Failed');
        if (response.statusCode == 401) {
          print('Account not registered');
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Please check your email and password'),
              backgroundColor: Colors.teal,
              duration: Duration(seconds: 2),
            ),
          );
        } else {
          debugPrint('Login Failed');
        }
      }
    } catch (e) {
      debugPrint(e.toString());
    } finally {
      setState(() {
        isLoading = false; // Set loading back to false after login attempt
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body:Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: const AssetImage('images/img4.png'),
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(
                  Colors.black12.withOpacity(0.7),
                  BlendMode.darken,
                ),
              ),
            ),
            padding: const EdgeInsets.only(top: 20, left: 20, right: 20),
            child: ListView(
              children: <Widget>[
                Form(
                  key: _formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Column(
                        children: <Widget>[
                          const SizedBox(
                            height: 20,
                          ),
                          Image.asset("images/saravana.png"),
                          const SizedBox(
                            height: 50,
                          ),
                          const Center(
                            child: Text(
                              'Welcome to SARAVANA Hotel',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 28,
                                fontFamily: 'RobotoSlab',
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(
                            height: 50,
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'E-mail',
                            style: TextStyle(
                              fontWeight: FontWeight.w400,
                              fontSize: 20.0,
                              fontFamily: 'RobotoSlab',
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 15.0),
                          TextFormField(
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: Colors.white, fontSize: 19),
                            controller: email,
                            validator: (email) =>
                            email != null && !EmailValidator.validate(email)
                                ? 'Enter a valid email'
                                : null,
                            textInputAction: TextInputAction.next,
                            keyboardType: TextInputType.emailAddress,
                            onSaved: (email) {},
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(
                                  vertical: 10.0, horizontal: 10.0),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(30.0),
                                borderSide: const BorderSide(
                                    color: Colors.white, width: 2),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(30.0),
                                borderSide: const BorderSide(
                                    color: Colors.white, width: 4),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20.0),
                          const Text(
                            'Password',
                            style: TextStyle(
                              fontWeight: FontWeight.w400,
                              fontSize: 20.0,
                              fontFamily: 'RobotoSlab',
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 15.0),
                          TextFormField(
                            textAlign: TextAlign.center,
                            controller: pwd,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your password';
                              }
                              return null;
                            },
                            style: const TextStyle(
                                color: Colors.white, fontSize: 19),
                            textInputAction: TextInputAction.done,
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(
                                  vertical: 10.0, horizontal: 10.0),
                              enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(30.0),
                                  borderSide: const BorderSide(
                                      color: Colors.white, width: 2)),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(30.0),
                                borderSide: const BorderSide(
                                    color: Colors.white, width: 4),
                              ),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  pwdVisible
                                      ? Icons.visibility
                                      : Icons.visibility_off,
                                  color: Colors.white,
                                ),
                                onPressed: () {
                                  setState(
                                        () {
                                      pwdVisible = !pwdVisible;
                                    },
                                  );
                                },
                              ),
                            ),
                            obscureText: pwdVisible,
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 50,
                      ),
                      Container(
                        height: 50.0,
                        width: 180.0,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(30.0),
                          gradient: LinearGradient(
                            colors: [
                              const Color(0xFFe7333c), Colors.red.shade300
                            ],
                          ),
                        ),
                        child: ElevatedButton(
                          onPressed: () {
                            login(email.text.toString(), pwd.text.toString());
                          },
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent),
                          child: const Text(
                            'Login',
                            style: TextStyle(
                                color: Colors.white,
                                fontFamily: 'RobotoSlab',
                                fontSize: 20),
                          ),
                        ),
                      ),
                      const SizedBox(
                        height: 50,
                      ),
                    ],
                  ),
                )
              ],
            ),
          ),
      ),
    );
  }
}
