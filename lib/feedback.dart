import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:shecurity/api/loginapi.dart';
import 'package:shecurity/api/registerapi.dart'; // Make sure $url is defined

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  _FeedbackScreenState createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final TextEditingController _feedbackController = TextEditingController();
  final Dio _dio = Dio();
  bool _loading = false;
  int _rating = 0; // Rating from 1 to 5

  // Send feedback + rating via POST API
  Future<void> submitFeedback() async {
    String feedbackText = _feedbackController.text.trim();

    if (feedbackText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Feedback cannot be empty!")),
      );
      return;
    }

    if (_rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a rating!")),
      );
      return;
    }

    setState(() {
      _loading = true;
    });

    try {
      final response = await _dio.post("$url/feed/$loginid", data: {
        "feedback": feedbackText,
        "rating": _rating,
      });

      if (response.statusCode == 200 || response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Feedback submitted successfully!")),
        );
        _feedbackController.clear();
        setState(() {
          _rating = 0;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to submit feedback.")),
        );
      }
    } catch (e) {
      print("Error submitting feedback: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error submitting feedback.")),
      );
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  // Widget for star rating
  Widget _buildRatingStars() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (index) {
        int starIndex = index + 1;
        return IconButton(
          onPressed: () {
            setState(() {
              _rating = starIndex;
            });
          },
          icon: Icon(
            Icons.star,
            color: _rating >= starIndex ? Colors.amber : Colors.grey,
            size: 36,
          ),
        );
      }),
    );
  }

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Feedback & Rating'),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(255, 179, 154, 103),
      ),
      body: Container(
        constraints: const BoxConstraints.expand(), // Make container full screen
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/bg7.jpeg'), // your background image
            fit: BoxFit.cover, // cover entire screen
          ),
        ),
        child: SafeArea( // avoid status bar
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _feedbackController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      labelText: 'Feedback',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "Rate us:",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  _buildRatingStars(),
                  const SizedBox(height: 30),
                  _loading
                      ? const CircularProgressIndicator()
                      : ElevatedButton(
                          onPressed: submitFeedback,
                          child: const Text('Submit'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color.fromARGB(255, 179, 154, 103),
                            foregroundColor: Colors.white,
                            minimumSize: const Size(200, 40),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16)),
                          ),
                        ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
