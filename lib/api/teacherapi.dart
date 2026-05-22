import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:shecurity/api/registerapi.dart';
import 'package:shecurity/login.dart';
import 'package:shecurity/teacher/TeachRegister.dart';

final Dio dio=Dio();

Future<void>teacherapi({required
data,

  required BuildContext context,
}) async {
  try {
    Response response = await dio.post(
      '$url/TeacherReg',
      data: data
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
