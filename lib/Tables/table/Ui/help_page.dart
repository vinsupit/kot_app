import 'package:flutter/material.dart';
// import 'package:kot/chairs/ui/table_chair_page.dart';

import '../../../Chairs/chair/Ui/table_chair_page.dart';

class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          elevation: 5.0,
          toolbarHeight: 90,
          title: const Text('Help',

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
                colors: <Color>[Color(0xFFe7333c), Colors.red.shade300],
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

        body: const SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Welcome to the Waiter App Help Center!',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'RobotoSlab',
                    // fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 16),
                Text(
                  'If you have any questions or need assistance, check the information below:',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    fontFamily: 'RobotoSlab',
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 16),
                Divider(color: Colors.redAccent),
                HelpSection(
                  title: 'Placing Orders',
                  subtitle: 'Learn how to efficiently take and place orders using the app.',
                  icon: Icons.shopping_cart,
                  iconColor: Colors.red,
                ),
                Divider(color: Colors.redAccent),
                HelpSection(
                  title: 'Order Status',
                  subtitle: 'Check the status of orders and understand different order statuses.',
                  icon: Icons.timer,
                  iconColor: Colors.red,
                ),
                Divider(color: Colors.redAccent),
                HelpSection(
                  title: 'Table Management',
                  subtitle: 'Learn how to manage tables and assign orders to specific tables.',
                  icon: Icons.table_chart,
                  iconColor: Colors.red,
                ),
                Divider(color: Colors.redAccent),
                HelpSection(
                  title: 'Troubleshooting',
                  subtitle: 'Common issues and solutions. Contact support if you need further assistance.',
                  icon: Icons.help,
                  iconColor: Colors.red,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class HelpSection extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;

  const HelpSection({super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: Colors.red.withOpacity(0.1),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.red.withOpacity(0.3),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            size: 30,
            color: iconColor,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            fontFamily: 'RobotoSlab',
            color: Colors.red,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: Text(
            subtitle,
            style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontFamily: 'RobotoSlab',
                fontSize: 16),
          ),
        ),
      ),
    );
  }
}
