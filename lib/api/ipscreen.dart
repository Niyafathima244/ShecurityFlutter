import 'package:flutter/material.dart';
import 'package:shecurity/api/registerapi.dart';
import 'package:shecurity/login.dart';

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final TextEditingController ipController = TextEditingController();



  void continueToApp() {
    String ip = ipController.text.trim();

    if (ip.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please enter IP address")),
      );
      return;
    }

    setState(() {
      url = "http://$ip";
    });

    print("Base URL: $url");

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => LoginPage()),
      
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Enter Server IP"),
            SizedBox(height: 20),
            TextField(
              controller: ipController,
              // keyboardType: TextInputType.number,
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                hintText: "192.168.1.10",
              ),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: continueToApp,
              child: Text("Continue"),
            ),
          ],
        ),
      ),
    );
  }
}