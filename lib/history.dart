import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:shecurity/api/loginapi.dart';
import 'package:shecurity/api/registerapi.dart';

class History extends StatelessWidget {
  History({super.key});

  final Dio dio = Dio();

  Future<List<Map<String, dynamic>>> fetchHistory() async {
    final response = await dio.get(
      '$url/BookCounsellor/$loginid',
    );

    print(response.data);
    return List<Map<String, dynamic>>.from(response.data);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Medical Appointments Status'),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(255, 232, 160, 160),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: fetchHistory(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(child: Text('Something went wrong'));
          }

          final data = snapshot.data!;

          if (data.isEmpty) {
            return const Center(child: Text('No history found'));
          }

          return ListView.builder(
            itemCount: data.length,
            itemBuilder: (context, index) {
              final item = data[index];

              return Padding(
                padding: const EdgeInsets.all(8.0),
                child: ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  tileColor: const Color.fromARGB(255, 232, 228, 226),
                  leading: const CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.person),
                  ),
                  title: Text(item['name'] ?? ''),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Date: ${item['date']}'),
                      Text('Reason: ${item['reason']}'),
                    ],
                  ),

                  // 🔥 STATUS / CHAT BUTTON
                  trailing: item['status'] == 'accepted'
                      ? ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>ChatScreen(
  requestId: int.parse(item['support_request_id'].toString()),
  name: item['name'],
),
                              ),
                            );
                          },
                          icon: const Icon(Icons.chat, size: 18),
                          label: const Text('Chat'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        )
                      : Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.orange,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            item['status'],
                            style:
                                const TextStyle(color: Colors.white),
                          ),
                        ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}


class ChatScreen extends StatefulWidget {
  final int requestId;
  final String name;

  const ChatScreen({
    super.key,
    required this.requestId,
    required this.name,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final Dio dio = Dio();
  final TextEditingController messageController = TextEditingController();

  List chats = [];

  @override
  void initState() {
    super.initState();
    fetchChats();
  }

  // 🔹 GET CHAT MESSAGES
  Future<void> fetchChats() async {
    try {
      final response = await dio.get(
        '$url/chat/${widget.requestId}/',
      );

      setState(() {
        chats = response.data;
      });
    } catch (e) {
      print('Fetch error: $e');
    }
  }

  // 🔹 SEND MESSAGE
  Future<void> sendMessage() async {
    final msg = messageController.text.trim();
    if (msg.isEmpty) return;

    try {
      await dio.post(
        '$url/chat/${widget.requestId}/',
        data: {
          "sender": "user", // MUST be "user" or "counsellor"
          "message": msg,
        },
      );

      messageController.clear();
      fetchChats();
    } catch (e) {
      print('Send error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Chat with ${widget.name}'),
        backgroundColor: Colors.green,
      ),
      body: Column(
        children: [
          // 🔹 CHAT LIST
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: chats.length,
              itemBuilder: (context, index) {
                final chat = chats[index];
                final bool isMe = chat['sender'] == 'user';

                return Align(
                  alignment:
                      isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Column(
                    crossAxisAlignment: isMe
                        ? CrossAxisAlignment.end
                        : CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color:
                              isMe ? Colors.green : Colors.grey[300],
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          chat['message'],
                          style: TextStyle(
                            color:
                                isMe ? Colors.white : Colors.black,
                          ),
                        ),
                      ),
                      // 🔹 TIMESTAMP
                      Text(
                        chat['timestamp']
                            .toString()
                            .substring(11, 16),
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          // 🔹 INPUT FIELD
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: messageController,
                    decoration: const InputDecoration(
                      hintText: 'Type a message...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                IconButton(
                  icon:
                      const Icon(Icons.send, color: Colors.green),
                  onPressed: sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
