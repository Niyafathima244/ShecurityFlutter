import 'package:flutter/material.dart';
import 'package:shecurity/api/complaintTecherpol.dart';

class TeacherComplaintPage extends StatefulWidget {
  @override
  _TeacherComplaintPageState createState() => _TeacherComplaintPageState();
}

class _TeacherComplaintPageState extends State<TeacherComplaintPage> {
  final _formKey = GlobalKey<FormState>();
  bool isLoading = false;

  TextEditingController studentName = TextEditingController();
  TextEditingController teacherName = TextEditingController();
  TextEditingController subject = TextEditingController();
  TextEditingController complaint = TextEditingController();

  final ApiService apiService = ApiService();

  Future<void> submitComplaint() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    Map<String, dynamic> body = {
      "student_name": studentName.text,
      "teacher_name": teacherName.text,
      "subject": subject.text,
      "complaint": complaint.text,
    };

    final response = await apiService.submitTeacherComplaint(body);

    setState(() => isLoading = false);

    if (response != null && response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Teacher complaint submitted successfully!")),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to submit complaint")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Teacher Complaint"),
        backgroundColor: Colors.deepPurple,
      ),

      body: Padding(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Text("Submit Teacher Complaint",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 20),

              TextFormField(
                controller: studentName,
                decoration: InputDecoration(labelText: "Student Name", border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? "Enter student name" : null,
              ),
              SizedBox(height: 15),

              TextFormField(
                controller: teacherName,
                decoration: InputDecoration(labelText: "Teacher Name", border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? "Enter teacher name" : null,
              ),
              SizedBox(height: 15),

              TextFormField(
                controller: subject,
                decoration: InputDecoration(labelText: "Subject", border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? "Enter subject" : null,
              ),
              SizedBox(height: 15),

              TextFormField(
                controller: complaint,
                maxLines: 5,
                decoration: InputDecoration(labelText: "Complaint Details", border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? "Enter complaint" : null,
              ),
              SizedBox(height: 20),

              isLoading
                  ? Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      onPressed: submitComplaint,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        padding: EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Text("Submit Complaint", style: TextStyle(fontSize: 16)),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
