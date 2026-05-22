// import 'package:flutter/material.dart';
// import 'package:shecurity/api/teacherapi.dart'; 
// List<Map<String, dynamic>> colleges = [];
//   TextEditingController name = TextEditingController();
//   TextEditingController phone = TextEditingController();
//   TextEditingController email = TextEditingController();
//   TextEditingController Gender = TextEditingController();
//   TextEditingController qualification= TextEditingController();
//   TextEditingController College_name=TextEditingController();
//   TextEditingController Username=TextEditingController();
//   TextEditingController Password=TextEditingController();
// class Teachregister extends StatelessWidget {
//    Teachregister({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('TeacherRegister'),
//         centerTitle: true,
//         backgroundColor: Colors.amberAccent,
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(8.0),
//         child: SingleChildScrollView(
//           child: Column(
//             children: [
//               SizedBox(height: 10),
//               TextFormField(
//                 controller: name,
//                 decoration: InputDecoration(
//                   labelText: 'Name',
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                 ),
//               ),
//               SizedBox(height: 10),
//               TextFormField(
//                 controller: phone,
//                 decoration: InputDecoration(
//                   labelText: 'PhoneNo.',
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                 ),
//               ),
//               SizedBox(height: 10),
//               TextFormField(
//                 controller: email,
//                 decoration: InputDecoration(
//                   labelText: 'Email',
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                 ),
//               ),
//               SizedBox(height: 10),
//               TextFormField(
//                 controller: Gender,
//                 decoration: InputDecoration(
//                   labelText: 'Gender',
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                 ),
//               ),
//               SizedBox(height: 10),
//               TextFormField(
//                 controller: qualification,
//                 decoration: InputDecoration(
//                   labelText: 'Qualification',
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                 ),
//               ),
//               SizedBox(height: 10),
//               TextFormField(
//                 controller: College_name,
//                 decoration: InputDecoration(
//                   labelText: 'College_name',
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                 ),
//               ),
//                SizedBox(height: 10),
//               TextFormField(
//                 controller: Username,
//                 decoration: InputDecoration(
//                   labelText: 'Username',
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                 ),
//               ),
//                SizedBox(height: 10),
//               TextFormField(
//                 controller: Password,
//                 decoration: InputDecoration(
//                   labelText: 'Password',
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                 ),
//               ),
//               SizedBox(height: 30),
//               ElevatedButton(
//                 onPressed: () { final data={"Name":name.text,"Phone_number":phone.text,"Email":email.text,"Gender":Gender.text,"Qualification":qualification.text,"college_id":College_name.text,"Username":email.text,"Password":Password.text};
//                   teacherapi(data: data,context: context);
                  
//                 },
//                    child: Text('Submit'),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: const Color.fromARGB(255, 68, 255, 246),
//                   foregroundColor: const Color.fromARGB(255, 246, 244, 244),
//                   minimumSize: Size(200, 40),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadiusGeometry.circular(16),
//                   ),
//                 )
                
//               ),
//               TextButton(onPressed: () {}, child: Text('Cancel')),
             
//              ] ,
//           ),
//         ),
//       ),
//     );
//   }
// }

  
  
  

  
              
            
    import 'package:flutter/material.dart';
import 'package:shecurity/api/teacherapi.dart';

class Teachregister extends StatefulWidget {
  Teachregister({super.key});

  @override
  State<Teachregister> createState() => _TeachregisterState();
}

class _TeachregisterState extends State<Teachregister> {
  TextEditingController name = TextEditingController();
  TextEditingController phone = TextEditingController();
  TextEditingController email = TextEditingController();
  TextEditingController gender = TextEditingController();
  TextEditingController qualification = TextEditingController();
  TextEditingController collegeName = TextEditingController();
  TextEditingController username = TextEditingController();
  TextEditingController password = TextEditingController();

  String? selectedGender;

  void submitForm() {
    String nameVal = name.text.trim();
    String phoneVal = phone.text.trim();
    String emailVal = email.text.trim();
    String genderVal = selectedGender ?? gender.text.trim();
    String qualificationVal = qualification.text.trim();
    String collegeVal = collegeName.text.trim();
    String usernameVal = username.text.trim();
    String passwordVal = password.text.trim();

    if (nameVal.isEmpty ||
        phoneVal.isEmpty ||
        emailVal.isEmpty ||
        genderVal.isEmpty ||
        qualificationVal.isEmpty ||
        collegeVal.isEmpty ||
        usernameVal.isEmpty ||
        passwordVal.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Please fill all fields")));
      return;
    }

    // Phone must be exactly 10 digits
    if (phoneVal.length != 10 || int.tryParse(phoneVal) == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Phone number must be exactly 10 digits")));
      return;
    }

    // Email validation
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(emailVal)) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please enter a valid email")));
      return;
    }

    if (passwordVal.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Password must be at least 6 characters")));
      return;
    }

    // API call
    final data = {
      "Name": nameVal,
      "Phone_number": phoneVal,
      "Email": emailVal,
      "Gender": genderVal,
      "Qualification": qualificationVal,
      "college_id": collegeVal,
      "Username": usernameVal,
      "Password": passwordVal,
    };

    teacherapi(data: data, context: context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Teacher Register'),
        centerTitle: true,
        backgroundColor: Colors.amberAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 10),
              TextFormField(
                controller: name,
                decoration: InputDecoration(
                  labelText: 'Name',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: phone,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: 'PhoneNo.',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: email,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  labelText: 'Gender',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                value: selectedGender,
                items: ['Male', 'Female', 'Other']
                    .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                    .toList(),
                onChanged: (v) => setState(() => selectedGender = v),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: qualification,
                decoration: InputDecoration(
                  labelText: 'Qualification',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: collegeName,
                decoration: InputDecoration(
                  labelText: 'College Name',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: username,
                decoration: InputDecoration(
                  labelText: 'Username',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: password,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: submitForm,
                child: const Text('Submit'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 68, 255, 246),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(200, 40),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
              ),
              TextButton(onPressed: () {}, child: const Text('Cancel')),
            ],
          ),
        ),
      ),
    );
  }
}
