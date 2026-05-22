import 'package:flutter/material.dart';
import 'package:shecurity/api/lawyerapi.dart';
import 'package:shecurity/teacher/TeachRegister.dart';

TextEditingController name = TextEditingController();
TextEditingController phone = TextEditingController();
TextEditingController email = TextEditingController();
TextEditingController Gender = TextEditingController();
TextEditingController qualification = TextEditingController();
TextEditingController Username = TextEditingController();
TextEditingController Password = TextEditingController();

class Lawyerregister extends StatelessWidget {
  const Lawyerregister({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Lawyer Register'),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(255, 114, 104, 69),
      ),
      body: Container(
        constraints: const BoxConstraints.expand(), // full screen
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/bg7.jpeg'), // your background image
            fit: BoxFit.cover, // cover full screen
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(height: 10),
                TextFormField(
                  controller: name,
                  decoration: InputDecoration(
                    labelText: 'Name',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                SizedBox(height: 10),
                TextFormField(
                  controller: phone,
                  decoration: InputDecoration(
                    labelText: 'PhoneNo.',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                SizedBox(height: 10),
                TextFormField(
                  controller: email,
                  decoration: InputDecoration(
                    labelText: 'Email',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                SizedBox(height: 10),
                TextFormField(
                  controller: Gender,
                  decoration: InputDecoration(
                    labelText: 'Gender',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                SizedBox(height: 10),
                TextFormField(
                  controller: qualification,
                  decoration: InputDecoration(
                    labelText: 'Qualification',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                SizedBox(height: 10),
                TextFormField(
                  controller: Username,
                  decoration: InputDecoration(
                    labelText: 'Username',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                SizedBox(height: 10),
                TextFormField(
                  controller: Password,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                SizedBox(height: 30),
                ElevatedButton(
                  onPressed: () {
                    final data = {
                      "Name": name.text,
                      "Phone_number": phone.text,
                      "Email": email.text,
                      "Gender": Gender.text,
                      "Qualification": qualification.text,
                      "Username": email.text,
                      "Password": Password.text
                    };
                    lawyerapi(data: data, context: context);
                  },
                  child: Text('Submit'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 199, 176, 139),
                    foregroundColor: const Color.fromARGB(255, 246, 244, 244),
                    minimumSize: Size(200, 40),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () {},
                  child: Text('Cancel'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
