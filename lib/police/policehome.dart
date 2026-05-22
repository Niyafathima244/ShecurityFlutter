import 'package:flutter/material.dart';
import 'package:shecurity/lawyer/lawyerhome.dart';
import 'package:shecurity/login.dart';
import 'package:shecurity/police/viewcmplnts.dart';


class PoliceHomePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Police Home'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ElevatedButton.icon(
              icon: Icon(Icons.report),
              label: Text('View Complaints'),
              style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, 50),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => PoliceHomePagee()),
                );
              },
            ),
            SizedBox(height: 20),
            ElevatedButton.icon(
              icon: Icon(Icons.reply),
              label: Text('LOGOUT'),
              style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, 50),
              ),
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => LoginPage()),(route) => false,
                );
              },
            ),
            SizedBox(height: 20),
            // ElevatedButton.icon(
            //   icon: Icon(Icons.notifications),
            //   label: Text('View Alert Messages'),
            //   style: ElevatedButton.styleFrom(
            //     minimumSize: Size(double.infinity, 50),
            //   ),
            //   onPressed: () {
            //     Navigator.push(
            //       context,
            //       MaterialPageRoute(builder: (context) => AlertMessagesPage()),
            //     );
            //   },
            // ),
          ],
        ),
      ),
    );
  }
}
