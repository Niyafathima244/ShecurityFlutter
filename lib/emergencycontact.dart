import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:shecurity/api/lawyerapi.dart';
import 'package:shecurity/api/loginapi.dart';
import 'package:shecurity/api/registerapi.dart';

class Emergencycontact extends StatefulWidget {
  Emergencycontact({super.key});

  @override
  State<Emergencycontact> createState() => _EmergencycontactState();
}

final Dio dio = Dio();
bool isLoading = false;

final TextEditingController nameController = TextEditingController();
final TextEditingController phoneController = TextEditingController();

List contacts = [];

String get apiUrl => "$url/EmergencyContacts/$loginid";
String deleteUrl(int id) => "$url/EmergencyContacts/$id";

class _EmergencycontactState extends State<Emergencycontact> {
  
  @override
  void initState() {
    super.initState();
    fetchContacts();
  }

  Future<void> fetchContacts() async {
    try {
      final response = await dio.get(apiUrl);

      if (response.statusCode == 200) {
        setState(() {
          contacts = response.data;
        });
      }
    } catch (e) {
      print("Fetch Error: $e");
    }
  }

  Future<void> addContact() async {
    final name = nameController.text.trim();
    final phone = phoneController.text.trim();

    if (name.isEmpty || phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please fill all fields"),
          backgroundColor: Color.fromARGB(255, 54, 244, 181),
        ),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final response = await dio.post(
        apiUrl,
        data: {"Name": name, "Phone_number": phone},
        options: Options(headers: {"Content-Type": "application/json"}),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Contact added"),
            backgroundColor: Colors.green,
          ),
        );

        nameController.clear();
        phoneController.clear();
        fetchContacts();
      }
    } catch (e) {
      print("Add Error:$e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> deleteContact(int id) async {
    try {
      final response = await dio.delete(deleteUrl(id));

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Deleted Successfully"),
            backgroundColor: Colors.green,
          ),
        );
        fetchContacts();
      }
    } catch (e) {
      print("Delete Error: $e");
    }
  }

  Future<void> confirmDelete(int id) async{
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirm Delete"),
        content: const Text("Are you sure you want to delete this contact?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      deleteContact(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('EMERGENCY CONTACTS'),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(255, 179, 154, 103),
      ),
      body: Container(
        // Set background image
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/bg7.jpeg'), // your image path
            fit: BoxFit.cover,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            children: [
              const SizedBox(height: 10),
              
              TextFormField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: 'Name',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              TextFormField(
                controller: phoneController,
                decoration: InputDecoration(
                  labelText: 'Phone No.',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 15),

              isLoading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                      onPressed: addContact,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color.fromARGB(255, 203, 178, 127),
                        foregroundColor: Colors.white,
                        minimumSize: const Size(200, 45),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text("ADD"),
                    ),

              const SizedBox(height: 20),

              Expanded(
                child: contacts.isEmpty
                    ? const Center(child: Text("No contacts found"))
                    : ListView.builder(
                        itemCount: contacts.length,
                        itemBuilder: (context, index) {
                          final c = contacts[index];
                          return Card(
                            child: ListTile(
                              title: Text(c["Name"]),
                              subtitle: Text(c["Phone_number"].toString()),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => confirmDelete(c["id"]),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
