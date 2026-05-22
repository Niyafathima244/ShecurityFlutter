import 'package:flutter/material.dart';
import 'package:shecurity/api/ipscreen.dart';
import 'package:shecurity/lawyer/lawyerhome.dart';

import 'package:shecurity/login.dart';
import 'package:shecurity/police/policehome.dart';


// import 'package:shecurity/viewalertsemcnts.dart';
// import 'package:shecurity/viewalertsteacher.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: SplashScreen(),
    );
  }
}
