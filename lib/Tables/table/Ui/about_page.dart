import 'package:flutter/material.dart';
// import 'package:kot/tables/ui/table_chair_page.dart';

// import '../../chairs/ui/table_chair_page.dart';
import '../../../Chairs/chair/Ui/table_chair_page.dart';
import 'all_tables_page.dart';

class AboutKOTPage extends StatelessWidget {
  const AboutKOTPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          elevation: 5.0,
          toolbarHeight: 90,
          title: const Text('About',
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
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                height: 150,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15.0),
                  image:  DecorationImage(
                    image: const AssetImage('images/pic1.jpg'),
                    fit: BoxFit.cover,
                    colorFilter: ColorFilter.mode(
                      Colors.black.withOpacity(0.3),
                      BlendMode.darken,
                    ),
                  ),
                ),
                child: Center(
                  child: Image.asset(
                    'images/logoss.png',
                    height: 200,
                    width: 300,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Welcome to KOT - Kitchen Order Ticket!',
                style: TextStyle(
                  fontFamily: 'RobotoSlab',
                  fontSize: 25,
                  fontWeight: FontWeight.w600,
                  color: Colors.red, // Change text color
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'Empowering Waiters for Efficient Service',
                style: TextStyle(
                  fontFamily: 'RobotoSlab',
                  fontSize: 17,
                  color: Colors.grey, // Change text color
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              const Divider(color: Colors.grey), // Change divider color
              const Text(
                'Key Benefits for Waiters:',
                style: TextStyle(
                  fontSize: 19,
                  fontFamily: 'RobotoSlab',
                  fontWeight: FontWeight.bold,
                  color: Colors.orange, // Change text color
                ),
              ),
              const SizedBox(height: 8),
              const ListTile(
                leading: Icon(Icons.check, color: Colors.orange), // Change icon color
                title: Text('Instant order updates from the kitchen',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'RobotoSlab',
                  ),),
              ),
              const ListTile(
                leading: Icon(Icons.check, color: Colors.orange), // Change icon color
                title: Text('Clear communication with kitchen staff',style: TextStyle(
                  fontSize: 16,
                  fontFamily: 'RobotoSlab',
                ),),
              ),
              const ListTile(
                leading: Icon(Icons.check, color: Colors.orange), // Change icon color
                title: Text('Reduced order processing time',style: TextStyle(
                  fontSize: 16,
                  fontFamily: 'RobotoSlab',
                ),),
              ),
              // const SizedBox(height: 16),
              // ElevatedButton(
              //   onPressed: () {
              //     // Add functionality, e.g., navigating to a specific page
              //   },
              //   style: ElevatedButton.styleFrom(
              //     primary: Colors.deepOrange, // Change button color
              //     shape: RoundedRectangleBorder(
              //       borderRadius: BorderRadius.circular(10.0),
              //     ),
              //   ),
              //   child: const Padding(
              //     padding: EdgeInsets.symmetric(vertical: 12),
              //     child: Text(
              //       'Explore More',
              //       style: TextStyle(
              //         fontSize: 16,
              //         color: Colors.white, // Change text color
              //       ),
              //     ),
              //   ),
              // ),
            ],
          ),
        ),
      ),
    );
  }
}
