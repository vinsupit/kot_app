import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lottie/lottie.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'Login/login_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize:  const Size(390, 844),
      builder: (context, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          home:  Container(
            height: 844.sh,
            decoration: const BoxDecoration(
              color: Colors.white,
            ),
            child: MyHomePage(),
          ),
        );
      },
    );
  }
}
class MyHomePage extends StatefulWidget {
  @override
  State<MyHomePage> createState() => MyHomePageState();
}

class MyHomePageState extends State<MyHomePage> {
  @override
  void initState() {
    super.initState();
    Timer(
        const Duration(seconds: 3),
            () => Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (context) => waiter())));
  }
  @override
  Widget build(BuildContext context) {
    return Animate(
      child: Container(
        // padding: const EdgeInsets.only(bottom: 200.0),
        decoration: const BoxDecoration(
          // color: Color(0xFFd5ffca),
        ),
        height: 900.h,
        child: Column(
          children: [
            SizedBox(height: 200.h),
            // Center(child: Lottie.asset('assets/spoons.json')),
            Center(
              child: Animate(
                effects: const [FadeEffect(), ScaleEffect()],
                child: Lottie.asset('assets/splashscreen.json'),
                // child: Center(
                //   child: Image.asset(
                //     'images/logoss.png', // Replace with the actual path to your image asset
                //     fit: BoxFit.contain,
                //     height: 300,
                //     width: 400,// Set the desired height for the image
                //   ),
              ),
            ),
            // ),
          ],
        ),
      ),
    );
  }
}
