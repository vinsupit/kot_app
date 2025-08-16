import 'package:flutter/material.dart';
// import 'package:kot/chairs/ui/table_chair_page.dart';

import '../../../Chairs/chair/Ui/table_chair_page.dart';
import 'all_tables_page.dart';


class ContactPage extends StatelessWidget {
  const ContactPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          elevation: 5.0,
          toolbarHeight: 90,
          title: const Text('Contact Us',

            style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                fontFamily: 'RobotoSlab',
                color: Colors.white
            ),),
          flexibleSpace: Container(
            decoration:  BoxDecoration(
              // color: Color(0xFF018980),
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: <Color>[const Color(0xFFe7333c), Colors.red.shade300],
              ),
            ),
          ),
          leading: Builder(
            builder: (context) => IconButton(
              icon: const Icon(
                Icons.arrow_back,
                size: 30,
                color: Colors.white,
              ),
              onPressed: () {
                Navigator.of(context).pop();

              },
            ),
          ),
          // backgroundColor: Colors.teal,
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Image.asset(
                'images/contact1.jpg',
                height: 150,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 16),
              const Text(
                'Need Assistance?',
                style: TextStyle(
                  fontSize: 24,
                  fontFamily: 'RobotoSlab',
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              const Text(
                'Feel free to reach out to us. We are here to help!',
                style: TextStyle(fontSize: 16, fontFamily: 'RobotoSlab',),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              const Divider(color: Colors.red),
              const ContactInfo(
                title: 'Customer Support',
                details: 'saravana@gmail.com\n 9841011300',
                icon: Icons.mail_outline,
              ),
              const Divider(color: Colors.red),
              const ContactInfo(
                title: 'Restaurant Management',
                details: 'saravana@gmail.com\n 9841011300',
                icon: Icons.person_outline,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ContactInfo extends StatelessWidget {
  final String title;
  final String details;
  final IconData icon;

  const ContactInfo({super.key,
    required this.title,
    required this.details,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        icon,
        size: 40,
        color: Colors.red,
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          fontFamily: 'RobotoSlab',
          color: Colors.red,
        ),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 8.0),
        child: Text(
          details,
          style: const TextStyle(fontSize: 16, fontFamily: 'RobotoSlab',),
        ),
      ),
    );
  }
}
