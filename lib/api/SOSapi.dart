import 'dart:async';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:dio/dio.dart';
import 'package:shecurity/api/loginapi.dart';
import 'package:shecurity/api/registerapi.dart';


class EmergencyService {
  static const platform = MethodChannel("sos_channel");

  StreamController<Map<String, dynamic>> _smsStatusController =
      StreamController.broadcast();
  Stream<Map<String, dynamic>> get smsStatusStream =>
      _smsStatusController.stream;

  bool _isSosActive = false;
  int _sosCount = 0;

  EmergencyService() {
    _setupMethodCallHandler();
  }

  void _setupMethodCallHandler() {
    platform.setMethodCallHandler((call) async {
      print("📲 Method call received: ${call.method} - ${call.arguments}");

      switch (call.method) {
        case "smsInitiated":
          final args = call.arguments as Map<dynamic, dynamic>;
          _smsStatusController.add({
            "type": "initiated",
            "phone": args['phone'],
            "count": args['count'],
          });
          break;

        case "smsSent":
          final args = call.arguments as Map<dynamic, dynamic>;
          _smsStatusController.add({
            "type": "sent",
            "phone": args['phone'],
            "count": args['count'],
          });
          break;

        case "smsFailed":
          final args = call.arguments as Map<dynamic, dynamic>;
          _smsStatusController.add({
            "type": "failed",
            "phone": args['phone'],
            "count": args['count'],
            "error": args['error'] ?? "Unknown error",
          });
          break;

        case "smsDelivered":
          final args = call.arguments as Map<dynamic, dynamic>;
          _smsStatusController.add({
            "type": "delivered",
            "phone": args['phone'],
            "count": args['count'],
          });
          break;

        case "smsNotDelivered":
          final args = call.arguments as Map<dynamic, dynamic>;
          _smsStatusController.add({
            "type": "not_delivered",
            "phone": args['phone'],
            "count": args['count'],
          });
          break;

        case "onSosStopped":
          _isSosActive = false;
          _smsStatusController.add({"type": "sos_stopped"});
          break;

        case "smsError":
          _smsStatusController.add({
            "type": "error",
            "error": call.arguments,
          });
          break;

        case "onPermissionResult":
          final granted = call.arguments as bool;
          _smsStatusController.add({
            "type": "permission_result",
            "granted": granted,
          });
          break;
      }
    });
  }

  Future<List<String>> fetchEmergencyNumbers() async {
    try {
      final dio = Dio();
      final response = await dio.get("$url/GetAllNumbers/$loginid");
      print("📞 API Response: ${response.data}");
      
      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        
        // Combine all categories into one list
        List<dynamic> allNumbers = [
          ...(data['teacher_numbers'] ?? []),
          // ...(data['police_numbers'] ?? []),
          ...(data['emergency_numbers'] ?? []),
        ];
        
        // Remove duplicates and format
        final uniqueNumbers = allNumbers.toSet().toList();
        print("📞 Found ${uniqueNumbers.length} unique numbers");
        
        return uniqueNumbers.map<String>((number) {
          String cleanedNumber = number.toString().replaceAll(RegExp(r'\D'), '');
          if (!cleanedNumber.startsWith('91') && cleanedNumber.length == 10) {
            cleanedNumber = '91$cleanedNumber';
          }
          final formattedNumber = '+$cleanedNumber';
          print("📞 Formatted: $number -> $formattedNumber");
          return formattedNumber;
        }).toList();
      }
      return [];
    } catch (e) {
      print("❌ Error fetching emergency numbers: $e");
      return [];
    }
  }

  Future<String> getCurrentLocation() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return "Location permission denied";
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return "Location permission permanently denied";
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      return "📍 Location: https://maps.google.com/?q=${position.latitude},${position.longitude}";
    } catch (e) {
      print("❌ Error getting location: $e");
      return "📍 Unable to get location";
    }
  }

//   Future<void> startSOS(List<String> emergencyNumbers) async {
//     if (_isSosActive) {
//       print("⚠️ SOS is already active");
//       return;
//     }

//     _isSosActive = true;
//     _sosCount = 0;

//     String location = await getCurrentLocation();

//     String baseMessage = """
// 🚨 EMERGENCY SOS ALERT! 🚨

// I need immediate help!
// $location

// Time: ${DateTime.now()}
// This is an automated emergency message.
// Please contact authorities immediately!
// """;

//     print("🚨 Starting SOS with ${emergencyNumbers.length} contacts");
//     print("📍 Location: $location");

//     try {
//       await platform.invokeMethod("sendSOS", {
//         "phoneNumbers": emergencyNumbers,
//         "message": baseMessage,
//       });

//       print("✅ SOS started successfully with ${emergencyNumbers.length} contacts");
//     } catch (e) {
//       print("❌ Error starting SOS: $e");
//       _isSosActive = false;
//       _smsStatusController.add({
//         "type": "error",
//         "error": "Failed to start SOS: $e",
//       });
//     }
//   }
// ...existing code...
  Future<void> startSOS(List<String> emergencyNumbers) async {
    if (_isSosActive) {
      print("⚠️ SOS is already active");
      return;
    }

    // Filter out unwanted numbers (remove +112 / 112)
    final filteredNumbers = emergencyNumbers.where((n) {
      final cleaned = n.toString().replaceAll(RegExp(r'\D'), '');
      return cleaned != '112';
    }).toList();

    if (filteredNumbers.isEmpty) {
      print("⚠️ No valid emergency numbers to send (all were filtered out)");
      return;
    }

    _isSosActive = true;
    _sosCount = 0;

    String location = await getCurrentLocation();

    String baseMessage = """
🚨 EMERGENCY SOS ALERT! 🚨

I need immediate help!
$location

Time: ${DateTime.now()}
This is an automated emergency message.Dont reply. its for an Academic project
Please contact authorities immediately!
""";

    print("🚨 Starting SOS with ${filteredNumbers.length} contacts (original: ${emergencyNumbers.length})");
    print("📍 Location: $location");
    print("📲 Sending phoneNumbers: $filteredNumbers");

    try {
      await platform.invokeMethod("sendSOS", {
        "phoneNumbers": filteredNumbers,
        "message": baseMessage,
      });

      print("✅ SOS started successfully with ${filteredNumbers.length} contacts");
    } catch (e) {
      print("❌ Error starting SOS: $e");
      _isSosActive = false;
      _smsStatusController.add({
        "type": "error",
        "error": "Failed to start SOS: $e",
      });
    }
  }
// ...existing code...
  Future<void> stopSOS() async {
    if (!_isSosActive) {
      return;
    }

    try {
      await platform.invokeMethod("stopSOS");
      _isSosActive = false;
      _sosCount = 0;
      print("🛑 SOS stopped");
    } catch (e) {
      print("❌ Error stopping SOS: $e");
    }
  }

  Future<bool> checkSmsPermission() async {
    try {
      final bool hasPermission = await platform.invokeMethod("checkSmsPermission");
      print("📋 SMS Permission: $hasPermission");
      return hasPermission;
    } on PlatformException catch (e) {
      print("❌ Failed to check permission: '${e.message}'");
      return false;
    }
  }

  Future<void> requestSmsPermission() async {
    try {
      await platform.invokeMethod("requestSmsPermission");
      print("📋 SMS permission requested");
    } on PlatformException catch (e) {
      print("❌ Failed to request permission: '${e.message}'");
    }
  }

  bool get isSosActive => _isSosActive;
  int get sosCount => _sosCount;

  void dispose() {
    stopSOS();
    _smsStatusController.close();
  }
}