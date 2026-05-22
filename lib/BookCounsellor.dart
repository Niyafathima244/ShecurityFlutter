import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:shecurity/api/loginapi.dart';
import 'package:shecurity/api/registerapi.dart' hide dio;
import 'package:shecurity/emergencycontact.dart' hide dio;

class BookCounsellor extends StatefulWidget {
  BookCounsellor({super.key});

  @override
  State<BookCounsellor> createState() => _AppointmentState();
}

bool isLoading = true;
Map<int, bool> bookingloading = {};
List<Map<String, dynamic>> doctors = [];
TextEditingController _reasonCotroller = TextEditingController();

class _AppointmentState extends State<BookCounsellor> {
  Future<void> fetchdoctors() async {
    setState(() => isLoading = true);
    try {
      final response = await dio.get('$url/viewcounsellors');
      print(response.data);
      print(response.data.runtimeType);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final List data = response.data;
        setState(() {
          doctors = data.map((e) {
            return {
              'id': e['id'],
              'Name': e['Name'],
              'Qualification': e['Qualification'],
              'Email': e['Email'],
            };
          }).toList();
        });
      }
    } catch (e) {
      print("error fetching doctors: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> bookappointments(
    int doctorId,
    DateTime selectedDate,
    String reason,
  ) async {
    setState(() {
      bookingloading[doctorId] = true;
    });
    final formattedDate =
        "${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}";

    try {
      final response = await dio.post(
        '$url/BookCounsellor/$loginid',
        data: {
          'Counsellor_id': doctorId,
          'date': formattedDate,
          'reason': reason,
        },
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Appointment booked successfully"),
            backgroundColor: Colors.green,
          ),
        );
        _reasonCotroller.clear();
      }
    } catch (e) {
      print("Booking error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error booking : $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        bookingloading[doctorId] = false;
      });
    }
  }

  Future<void> _showBookingDialog(int doctorId, String doctorname) async {
    DateTime? selectedDate;
    String reason = '';
    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text("Book Appointment with $doctorname"),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    ListTile(
                      leading: Icon(Icons.calendar_today, color: Colors.orange),
                      title: Text(
                        selectedDate == null
                            ? "Select Date"
                            : "Selected: ${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}",
                      ),
                      trailing: Icon(Icons.arrow_drop_down),
                      onTap: () async {
                        final DateTime? pickedDate = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate: DateTime(2100),
                        );
                        if (pickedDate != null) {
                          setDialogState(() {
                            selectedDate = pickedDate;
                          });
                        }
                      },
                    ),
                    SizedBox(height: 16),
                    Text(
                      "Reason for Appointment: ",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 8),
                    TextField(
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: "Describe Your Reason for Booking...",
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.all(12),
                      ),
                      onChanged: (value) {
                        setDialogState(() {
                          reason = value;
                        });
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: selectedDate == null || reason.isEmpty
                      ? null
                      : () {
                          Navigator.of(context).pop();
                          bookappointments(doctorId, selectedDate!, reason);
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color.fromARGB(255, 218, 110, 9),
                  ),
                  child: Text("Book Appointment"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  void initState() {
    fetchdoctors();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Medical Appointments'),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(255, 169, 135, 103),
      ),
      body: Container(
        constraints: const BoxConstraints.expand(), // full screen container
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/bg7.jpeg'), // background image
            fit: BoxFit.cover,
          ),
        ),
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : doctors.isEmpty
                ? const Center(child: Text("No doctors available"))
                : ListView.builder(
                    itemCount: doctors.length,
                    itemBuilder: (context, index) {
                      final d = doctors[index];
                      final doctorId = d['id'];
                      final bool isBtnLoading = bookingloading[doctorId] ?? false;
                      return Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: ListTile(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          tileColor: const Color.fromARGB(255, 232, 228, 226),
                          leading: CircleAvatar(
                            radius: 30,
                            child: Icon(Icons.person),
                            backgroundColor: Colors.white,
                          ),
                          title: Text(d['Name']),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [Text(d['Qualification']), Text(d['Email'])],
                          ),
                          trailing: isBtnLoading
                              ? SizedBox(
                                  height: 22,
                                  width: 22,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : ElevatedButton(
                                  onPressed: () {
                                    _showBookingDialog(d["id"], d['Name']);
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Color.fromARGB(255, 218, 110, 9),
                                    foregroundColor: Colors.white,
                                  ),
                                  child: Text("Book Now"),
                                ),
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}
