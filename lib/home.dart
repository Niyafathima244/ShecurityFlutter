import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shecurity/api/SOSapi.dart';
import 'package:shecurity/BookCounsellor.dart';
import 'package:shecurity/complaint.dart';
import 'package:shecurity/emergencycontact.dart';
import 'package:shecurity/feedback.dart';
import 'package:shecurity/history.dart';
import 'package:shecurity/login.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final EmergencyService emergencyService = EmergencyService();
  List<String> emergencyNumbers = [];
  bool sosActive = false;
  int sosCount = 0;

  @override
  void initState() {
    super.initState();
    _fetchEmergencyContacts();
    _setupSOSListener();
  }

  void _setupSOSListener() {
    emergencyService.smsStatusStream.listen((event) {
      final type = event['type'];
      final phone = event['phone'] ?? '';
      final count = event['count'] ?? 0;

      if (!mounted) return;

      switch (type) {
        case 'sent':
          setState(() => sosCount = count);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("✅ SOS #$count sent to ${_formatPhone(phone)}"),
            ),
          );
          break;

        case 'sos_stopped':
          setState(() {
            sosActive = false;
            sosCount = 0;
          });
          break;
      }
    });
  }

  String _formatPhone(String phone) {
    if (phone.length > 4) {
      return '***${phone.substring(phone.length - 4)}';
    }
    return phone;
  }

  Future<void> _fetchEmergencyContacts() async {
    emergencyNumbers = await emergencyService.fetchEmergencyNumbers();
    if (!mounted) return;
    setState(() {});
  }
Future<void> _sendSOS() async {
  if (!mounted) return;

  // If SOS already active → stop it
  if (sosActive) {
    await emergencyService.stopSOS();
    setState(() {
      sosActive = false;
      sosCount = 0;
    });
    return;
  }

  // 🔐 STEP 1: Check SMS permission
  final hasPermission = await emergencyService.checkSmsPermission();

  // 🔁 STEP 2: If not granted, ask AGAIN and stop
  if (!hasPermission) {
    await emergencyService.requestSmsPermission();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("⚠️ SMS permission required. Please allow and press SOS again."),
      ),
    );
    return; // 🚨 DO NOT START SOS
  }

  // 📞 STEP 3: Fetch numbers
  await _fetchEmergencyContacts();
  if (emergencyNumbers.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("⚠️ No emergency contacts found")),
    );
    return;
  }

  // ✅ STEP 4: Permission granted → start SOS
  setState(() => sosActive = true);
  await emergencyService.startSOS(emergencyNumbers);
}

  // Future<void> _sendSOS() async {
  //   if (!mounted) return;

  //   if (sosActive) {
  //     await emergencyService.stopSOS();
  //     setState(() {
  //       sosActive = false;
  //       sosCount = 0;
  //     });
  //     return;
  //   }

  //   await _fetchEmergencyContacts();
  //   if (emergencyNumbers.isEmpty) return;

  //   setState(() => sosActive = true);
  //   await emergencyService.startSOS(emergencyNumbers);
  // }

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> features = [
      {
        'title': 'Emergency Contacts',
        'icon': Icons.phone,
        'color': const Color(0xFFFFC1CC) // pastel pink
      },
      {
        'title': 'Complaints',
        'icon': Icons.report,
        'color': const Color(0xFFFFD6DC) // lighter pastel pink
      },
      {
        'title': 'Feedback',
        'icon': Icons.feedback,
        'color': const Color(0xFFFFE0E5) // very light pastel pink
      },
      {
        'title': 'Appointment',
        'icon': Icons.calendar_today,
        'color': const Color(0xFFFFB3C6) // darker pastel pink
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('SHECURITY'),
        centerTitle: true,
        backgroundColor: const Color(0xFFC2185B),
        foregroundColor: Colors.white,
      ),

      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Color(0xFFD81B60)),
              child: Text(
                "SHEcurity App",
                style: TextStyle(color: Colors.white, fontSize: 22),
              ),
            ),ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text("Booking History"),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => History()),
                
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text("Logout"),
              onTap: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => LoginPage()),
                  (route) => false,
                );
              },
            ),
          ],
        ),
      ),

      body: Container(
        constraints: const BoxConstraints.expand(),
        decoration: const BoxDecoration(
          // Set background image
          image: DecorationImage(
            image: AssetImage('assets/images/BG3.jpeg'), // your image path
            fit: BoxFit.cover, // make it cover the whole screen
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              if (sosActive)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8BBD0),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: Colors.red, width: 2),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.warning, color: Colors.red),
                      const SizedBox(width: 8),
                      Text(
                        "SOS ACTIVE - Count: $sosCount",
                        style: const TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

              Expanded(
                child: ListView.separated(
                  itemCount: features.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 16),
                  itemBuilder: (context, index) {
                    final feature = features[index];

                    return GestureDetector(
                      onTap: () {
                        if (feature['title'] == 'Emergency Contacts') {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => Emergencycontact()),
                          );
                        } else if (feature['title'] == 'Complaints') {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const Complaints()),
                          );
                        } else if (feature['title'] == 'Feedback') {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => FeedbackScreen()),
                          );
                        } else if (feature['title'] == 'Appointment') {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => BookCounsellor()),
                          );
                        }
                      },
                      child: Container(
                        height: 100,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: feature['color'],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              feature['icon'],
                              color: Colors.white,
                              size: 40,
                            ),
                            const SizedBox(width: 16),
                            Flexible(
                              child: Text(
                                feature['title'],
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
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

      floatingActionButton: FloatingActionButton.extended(
        onPressed: _sendSOS,
        label: Text(
          sosActive ? "STOP SOS ($sosCount)" : "SOS",
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        icon: Icon(sosActive ? Icons.stop : Icons.warning, size: 28),
        backgroundColor: sosActive ? Colors.orange : Colors.red,
        foregroundColor: Colors.white,
      ), 

      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  @override
  void dispose() {
    emergencyService.dispose();
    super.dispose();
  }
}
