// import 'package:dio/dio.dart';
// import 'package:flutter/material.dart';
// import 'package:shecurity/api/registerapi.dart';
// import 'package:shecurity/main.dart';

// Future<void> Loginapi({
//   required String username,
//   required String password,
//   context
// }) async {
//   try{
//     Response response = await dio.post(
//       '$url/LoginPage',
//       data:{
//       "Username": username,
//       "Password": password,
    
//       },
//     );
//     if (response.statusCode == 200||response.statusCode == 201){
//       Navigator.push(
//         context,
//         MaterialPageRoute(builder: (context) => MyApp()),
//       );
    
//     }
//   } catch(e){
//     print(e);
//   }
// }
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:shecurity/api/registerapi.dart';
import 'package:shecurity/home.dart';
import 'package:shecurity/lawyer/lawyerhome.dart';
import 'package:shecurity/lawyer/lawyerregister.dart';
import 'package:shecurity/main.dart';
import 'package:shecurity/police/policehome.dart';
import 'package:shecurity/teacher/home.dart';


final Dio dio = Dio();
int? loginid;
Future<void> Loginapi(Map<String, dynamic> data, BuildContext context) async {
  try {
    Response response = await dio.post('$url/LoginPage', data: data);

    if (response.statusCode == 200 || response.statusCode == 201) {
      var responseData = response.data;
      loginid = responseData["login_id"];
      print(responseData);
      // Assuming your Django API returns { "role": "user" } or { "role": "teacher" }
      String role = responseData['usertype'].toString().toLowerCase();

      if (role == 'user') {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const HomePage()),(Route)=> false
        );
      } else if (role == 'teacher') {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const TeacherHomePage()),(Route)=> false
        );
      } else if (role == 'lawyer') {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const LawyerHomePage()),(Route)=> false
        );
        
      }else if (role == 'police') {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) =>  PoliceHomePage()),(Route)=> false
        );}
      else {
        // Default case
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Invalid role')));
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Login failed, please try again')),
      );
    }
  } catch (e) {
    print('Login error: $e');
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Something went wrong')));
  }
}
