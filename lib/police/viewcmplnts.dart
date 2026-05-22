import 'dart:async';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:shecurity/api/registerapi.dart'; // Make sure $url is defined here

class PoliceHomePagee extends StatefulWidget {
  @override
  _PoliceHomePageeState createState() => _PoliceHomePageeState();
}

class _PoliceHomePageeState extends State<PoliceHomePagee> {
  final Dio _dio = Dio();
  List complaints = [];
  bool loadingComplaints = true;

  Map<int, TextEditingController> replyControllers = {};
  Timer? autoRefreshTimer;

  @override
  void initState() {
    super.initState();
    fetchComplaints();

    // Auto-refresh every 10 seconds
    autoRefreshTimer = Timer.periodic(Duration(seconds: 10), (timer) {
      if (mounted) {
        fetchComplaints();
      }
    });
  }

  @override
  void dispose() {
    autoRefreshTimer?.cancel();
    replyControllers.forEach((key, controller) => controller.dispose());
    super.dispose();
  }

  // Fetch complaints from API
  Future<void> fetchComplaints() async {
    setState(() {
      loadingComplaints = true;
    });

    try {
      final response = await _dio.get("$url/complaints");
      if (response.statusCode == 200 || response.statusCode == 201) {
        setState(() {
          complaints = response.data;

          // Initialize controllers for new complaints
          for (var c in complaints) {
            replyControllers.putIfAbsent(c['id'], () => TextEditingController());
          }

          loadingComplaints = false;
        });
      } else {
        setState(() {
          complaints = [];
          loadingComplaints = false;
        });
      }
    } catch (e) {
      print("Error fetching complaints: $e");
      setState(() {
        complaints = [];
        loadingComplaints = false;
      });
    }
  }

  // Send reply to a complaint
  Future<void> sendReply(int complaintId) async {
    String replyText = replyControllers[complaintId]?.text.trim() ?? '';
    if (replyText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Reply cannot be empty!")));
      return;
    }

    try {
      final response = await _dio.post("$url/complaints/", data: {
        "complaint_id": complaintId,
        "reply": replyText,
      });

      if (response.statusCode == 200 || response.statusCode == 201) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("Reply sent successfully!")));
        replyControllers[complaintId]?.clear();

        // Update local complaints list
        setState(() {
          final complaintIndex = complaints.indexWhere((c) => c['id'] == complaintId);
          if (complaintIndex != -1) {
            complaints[complaintIndex]['Reply'] = replyText;
          }
        });
      } else {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("Failed to send reply.")));
      }
    } catch (e) {
      print("Error sending reply: $e");
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Error sending reply.")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Police Complaints"),
      ),
      body: loadingComplaints
          ? Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: fetchComplaints,
              child: ListView.builder(
                padding: EdgeInsets.all(12),
                itemCount: complaints.length,
                itemBuilder: (context, index) {
                  final complaint = complaints[index];
                  final id = complaint['id'];
                  final hasReply = complaint['Reply'] != null &&
                      complaint['Reply'].toString().isNotEmpty;

                  return Card(
                    margin: EdgeInsets.symmetric(vertical: 8),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Complaint ID: $id",
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          SizedBox(height: 4),
                          Text(
                            complaint['Complaints'] ?? '',
                            style: TextStyle(fontSize: 16),
                          ),
                          SizedBox(height: 8),

                          // Show existing reply if available
                          if (hasReply)
                            Container(
                              padding: EdgeInsets.all(8),
                              color: Colors.grey[200],
                              child: Text(
                                "Reply: ${complaint['Reply']}",
                                style: TextStyle(color: Colors.green[800]),
                              ),
                            ),

                          // Show TextField + button only if not replied
                          if (!hasReply) ...[
                            SizedBox(height: 8),
                            TextField(
                              controller: replyControllers[id],
                              decoration: InputDecoration(
                                labelText: "Enter reply",
                                border: OutlineInputBorder(),
                              ),
                              maxLines: 2,
                            ),
                            SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerRight,
                              child: ElevatedButton(
                                child: Text("Send Reply"),
                                onPressed: () => sendReply(id),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
