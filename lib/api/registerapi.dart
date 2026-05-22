import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:shecurity/login.dart';

final Dio dio = Dio();
   String url = "";


Future<void> Registerapi({
  required String Name,
  required int Phone,
  required String Email,
  required String Gender,
  required int Age,
  required String Password,
  required int College, 
  required BuildContext context,
}) async {
  try {
    Response response = await dio.post(
      '$url/UserReg',
      data: {
        "Name": Name,
        "Phone_number": Phone,
        "Email": Email,
        "Gender": Gender,
        "Age": Age,
        "Password": Password,
        "College_id": College,
        "Username": Email,
      },
    );
    if (response.statusCode == 200||response.statusCode == 201) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => LoginPage()),
      );
    }
  } catch (e) {
    print(e);
  }
}
