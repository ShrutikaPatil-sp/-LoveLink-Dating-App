import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PersonalScreen extends StatefulWidget {
  final String chatId;
  final String senderId;
  final String receiverId;
  final String senderEmail;

  const PersonalScreen({
    super.key,
    required this.chatId,
    required this.senderId,
    required this.receiverId,
    required this.senderEmail,
  });

  @override
  State<PersonalScreen> createState() => _PersonalScreenState();
}

class _PersonalScreenState extends State<PersonalScreen> {
  final dbRef = FirebaseDatabase.instance.ref('messages');
  final firestore = FirebaseFirestore.instance;
  final msgController = TextEditingController();
  final currentUser = FirebaseAuth.instance.currentUser;

  void sendMessage() async {
    final text = msgController.text.trim();
    if (text.isEmpty) return;

    final messageRef = dbRef.child(widget.chatId).push();

    final messageData = {
      'senderId': widget.senderId,
      'receiverId': widget.receiverId,
      'message': text,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    };

    // ✅ Save to Realtime Database
    await messageRef.set(messageData);

    // ✅ Update Firestore chat lobby with last message
    await firestore.collection('chatLoby').doc(widget.chatId).set({
      'participants': [widget.senderEmail],
      'lastMessage': text,
      'lastUpdated': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    msgController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Chat",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder(
              stream: dbRef.child(widget.chatId).onValue,
              builder: (context, snapshot) {
                if (!snapshot.hasData ||
                    snapshot.data?.snapshot.value == null) {
                  return const Center(
                      child: Text("No messages yet 💬",
                          style: TextStyle(color: Colors.grey)));
                }

                final data = snapshot.data!.snapshot.value as Map;
                final messages = data.values.toList()
                  ..sort((a, b) => a['timestamp'].compareTo(b['timestamp']));

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final msg = messages[index];
                    final isMe = msg['senderId'] == widget.senderId;

                    return Align(
                      alignment:
                          isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(
                            vertical: 4, horizontal: 8),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color:
                              isMe ? Colors.pink[200] : Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          msg['message'],
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // 💬 Message input box
          Container(
            padding: const EdgeInsets.all(8),
            color: Colors.grey[100],
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: msgController,
                    decoration: const InputDecoration(
                      hintText: "Type a message...",
                      border: InputBorder.none,
                    ),
                    onSubmitted: (_) => sendMessage(),
                  ),
                ),
                IconButton(
                  onPressed: sendMessage,
                  icon: const Icon(Icons.send, color: Colors.pinkAccent),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
