import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:shecurity/api/loginapi.dart';
import 'package:shecurity/api/registerapi.dart';

class Complaints extends StatefulWidget {
  const Complaints({super.key});

  @override
  State<Complaints> createState() => _ComplaintsState();
}

class _ComplaintsState extends State<Complaints> {
  final TextEditingController complaintController = TextEditingController();
  final Dio dio = Dio();

  bool loading = false;
  String? selectedType;
  List complaints = [];
  bool fetchingComplaints = true;

  @override
  void initState() {
    super.initState();
    fetchComplaints();
  }

  // === FUNCTION TO SEND COMPLAINT ===
  Future<void> sendComplaint() async {
    if (selectedType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please choose complaint type")),
      );
      return;
    }

    if (complaintController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please enter complaint")),
      );
      return;
    }

    setState(() => loading = true);

    final data = {
      "login_id": loginid, // your logged-in user ID
      "complaint_type": selectedType,
      "Complaints": complaintController.text,
    };

    try {
      final response = await dio.post(
        "$url/add_complaint/",
        data: data,
      );

      setState(() => loading = false);

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Complaint Submitted Successfully")),
        );
        complaintController.clear();
        selectedType = null;
        setState(() {});
        fetchComplaints(); // refresh the list after submission
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed! Try again.")),
        );
      }
    } catch (e) {
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  // === FUNCTION TO FETCH COMPLAINTS ===
  Future<void> fetchComplaints() async {
    setState(() => fetchingComplaints = true);

    try {
      final response = await dio.get("$url/get_complaints/$loginid/");
      if (response.statusCode == 200) {
        setState(() {
          complaints = response.data;
          fetchingComplaints = false;
        });
      } else {
        setState(() => fetchingComplaints = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to fetch complaints")),
        );
      }
    } catch (e) {
      setState(() => fetchingComplaints = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  Widget buildComplaintCard(Map complaint) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 6, horizontal: 0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        title: Text(
          "${complaint['complaint_type'].toUpperCase()} Complaint",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 6),
            Text("Complaint: ${complaint['Complaints']}"),
            SizedBox(height: 4),
            Text("Reply: ${complaint['Reply'] ?? 'No reply yet'}"),
            SizedBox(height: 4),
            Text("Date: ${complaint['date']}"),
          ],
        ),
        leading: Icon(Icons.report, color: Colors.red),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('COMPLAINT'),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(255, 203, 178, 127),
      ),
      body: Container(
        height: double.infinity,
        width: double.infinity,
        // Set background image
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/bg7.jpeg'), // your image path
            fit: BoxFit.cover,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(height: 10),

                // === DROPDOWN TO SELECT POLICE / TEACHER / LAWYER ===
                DropdownButtonFormField(
                  decoration: InputDecoration(
                    labelText: "Send to",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: [
                    DropdownMenuItem(value: "police", child: Text("Police")),
                    DropdownMenuItem(value: "teacher", child: Text("Teacher")),
                    DropdownMenuItem(value: "lawyer", child: Text("Lawyer")),
                  ],
                  onChanged: (value) {
                    selectedType = value.toString();
                  },
                  value: selectedType,
                ),

                SizedBox(height: 20),

                // === COMPLAINT TEXT BOX ===
                TextFormField(
                  controller: complaintController,
                  maxLines: 5,
                  decoration: InputDecoration(
                    labelText: 'Complaint',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

                SizedBox(height: 20),

                // === SUBMIT BUTTON ===
                loading
                    ? CircularProgressIndicator()
                    : ElevatedButton(
                        onPressed: sendComplaint,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color.fromARGB(255, 203, 178, 127),
                          foregroundColor: const Color.fromARGB(255, 246, 244, 244),
                          minimumSize: Size(200, 45),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(
                          'Submit',
                          style: TextStyle(fontSize: 18),
                        ),
                      ),

                SizedBox(height: 30),

                // === FETCHED COMPLAINTS ===
                fetchingComplaints
                    ? CircularProgressIndicator()
                    : complaints.isEmpty
                        ? Text("No complaints found")
                        : ListView.builder(
                            shrinkWrap: true,
                            physics: NeverScrollableScrollPhysics(),
                            itemCount: complaints.length,
                            itemBuilder: (context, index) {
                              return buildComplaintCard(complaints[index]);
                            },
                          ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
