import 'package:flutter/material.dart';
import 'package:shecurity/api/complaintTecherpol.dart';

class PoliceComplaintPage extends StatefulWidget {
  @override
  _PoliceComplaintPageState createState() => _PoliceComplaintPageState();
}

class _PoliceComplaintPageState extends State<PoliceComplaintPage> {
  final _formKey = GlobalKey<FormState>();
  bool isLoading = false;

  TextEditingController name = TextEditingController();
  TextEditingController phone = TextEditingController();
  TextEditingController location = TextEditingController();
  TextEditingController complaint = TextEditingController();

  final ApiService apiService = ApiService();

  Future<void> submitComplaint() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    Map<String, dynamic> body = {
      "name": name.text,
      "phone": phone.text,
      "location": location.text,
      "complaint": complaint.text,
    };

    final response = await apiService.submitPoliceComplaint(body);

    setState(() => isLoading = false);

    if (response != null && response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Police complaint submitted successfully!")),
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
        title: Text("Police Complaint"),
        backgroundColor: Colors.indigo,
      ),

      body: Padding(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Text("Submit Complaint",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 20),

              TextFormField(
                controller: name,
                decoration: InputDecoration(labelText: "Your Name", border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? "Enter name" : null,
              ),
              SizedBox(height: 15),

              TextFormField(
                controller: phone,
                decoration: InputDecoration(labelText: "Phone", border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? "Enter phone" : null,
              ),
              SizedBox(height: 15),

              TextFormField(
                controller: location,
                decoration: InputDecoration(labelText: "Location", border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? "Enter location" : null,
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
                        backgroundColor: Colors.indigo,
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
