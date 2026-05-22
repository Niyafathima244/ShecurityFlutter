import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:shecurity/api/registerapi.dart'; // make sure $url is defined here

class ViewComplaints extends StatefulWidget {
  const ViewComplaints({super.key});

  @override
  _ViewComplaintsState createState() => _ViewComplaintsState();
}

class _ViewComplaintsState extends State<ViewComplaints> {
  final Dio _dio = Dio();
  List complaints = [];
  bool loading = true;

  // Controllers for replies (use index as key)
  Map<int, TextEditingController> replyControllers = {};

  @override
  void initState() {
    super.initState();
    fetchComplaints();
  }

  // Fetch complaints from API
  Future<void> fetchComplaints() async {
    try {
      final response = await _dio.get("$url/complaintslawyer/");
      print(response.data);
      if (response.statusCode == 200 || response.statusCode == 201) {
        setState(() {
          complaints = response.data;
          // Initialize controllers using index
          for (int i = 0; i < complaints.length; i++) {
            replyControllers.putIfAbsent(i, () => TextEditingController());
          }
          loading = false;
        });
      } else {
        setState(() {
          complaints = [];
          loading = false;
        });
      }
    } catch (e) {
      print("Error fetching complaints: $e");
      setState(() {
        complaints = [];
        loading = false;
      });
    }
  }

  // Send reply via POST API
  Future<void> sendReply(int index) async {
    final complaint = complaints[index];
    String replyText = replyControllers[index]?.text.trim() ?? '';

    if (replyText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Reply cannot be empty!")),
      );
      return;
    }

    try {
      final response = await _dio.post("$url/complaintsteacher/", data: {
        "complaint_id": complaint['id'], // Use username or other identifier
        "reply": replyText,
      });

      if (response.statusCode == 200 || response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Reply sent successfully!")),
        );

        replyControllers[index]?.clear();

        // Update local list to show reply immediately
        setState(() {
          complaints[index]['Reply'] = replyText;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to send reply.")),
        );
      }
    } catch (e) {
      print("Error sending reply: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error sending reply.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(' Complaints'),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(255, 221, 165, 231),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: fetchComplaints,
              child: ListView.builder(
                padding: const EdgeInsets.all(8),
                itemCount: complaints.length,
                itemBuilder: (context, index) {
                  final complaint = complaints[index];
                  final reply = complaint['Reply']?.toString() ?? '';

                  return Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    color: const Color.fromARGB(255, 225, 137, 194),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Student: ${complaint['username'] ?? 'Unknown'}",
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            "Date: ${complaint['date'] ?? 'N/A'}",
                            style: const TextStyle(fontSize: 14),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            complaint['Complaints'] ?? 'No complaint text',
                            style: const TextStyle(fontSize: 15),
                          ),
                          const SizedBox(height: 8),
                          if (reply.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.all(8),
                              color: Colors.grey[200],
                              child: Text(
                                "Reply: $reply",
                                style: const TextStyle(color: Colors.green),
                              ),
                            ),
                          if (reply.isEmpty) ...[
                            TextField(
                              controller: replyControllers[index],
                              decoration: const InputDecoration(
                                labelText: "Enter reply",
                                border: OutlineInputBorder(),
                              ),
                              maxLines: 2,
                            ),
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerRight,
                              child: ElevatedButton(
                                onPressed: () => sendReply(index),
                                child: const Text('Send Reply'),
                              ),
                            ),
                          ]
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
