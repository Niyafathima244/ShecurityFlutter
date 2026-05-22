import 'package:dio/dio.dart';

class ApiService {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: "https://your-api-url.com/api",  // CHANGE THIS
      connectTimeout: Duration(seconds: 10),
      receiveTimeout: Duration(seconds: 10),
    ),
  );

  // ---------- POLICE COMPLAINT ----------
  Future<Response?> submitPoliceComplaint(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post("/police-complaint", data: data);
      return response;
    } catch (e) {
      print("Police complaint error: $e");
      return null;
    }
  }

  // ---------- TEACHER COMPLAINT ----------
  Future<Response?> submitTeacherComplaint(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post("/teacher-complaint", data: data);
      return response;
    } catch (e) {
      print("Teacher complaint error: $e");
      return null;
    }
  }
}
