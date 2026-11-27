import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RandomizedChatScreen extends StatefulWidget {
  const RandomizedChatScreen({super.key});

  @override
  State<RandomizedChatScreen> createState() => _RandomizedChatScreenState();
}

class _RandomizedChatScreenState extends State<RandomizedChatScreen> {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;
  final TextEditingController _controller = TextEditingController();
  String? chatId;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _findOrCreateChat();
  }

  Future<void> _findOrCreateChat() async {
    final uid = _auth.currentUser!.uid;
    final userRef = _firestore.collection('randomChatUsers').doc(uid);

    final existing = await _firestore
        .collection('randomChats')
        .where('users', arrayContains: uid)
        .limit(1)
        .get();

    if (existing.docs.isNotEmpty) {
      chatId = existing.docs.first.id;
    } else {
      final partner = await _firestore
          .collection('randomChatUsers')
          .where('consented', isEqualTo: true)
          .where('activeChatId', isNull: true)
          .where(FieldPath.documentId, isNotEqualTo: uid)
          .limit(1)
          .get();

      if (partner.docs.isNotEmpty) {
        final partnerId = partner.docs.first.id;
        final newChat = await _firestore.collection('randomChats').add({
          'users': [uid, partnerId],
          'createdAt': FieldValue.serverTimestamp(),
          'expiresInDays': 3,
        });
        chatId = newChat.id;

        await userRef.update({'activeChatId': chatId});
        await _firestore
            .collection('randomChatUsers')
            .doc(partnerId)
            .update({'activeChatId': chatId});
      }
    }
    setState(() => _isLoading = false);
  }

  void _sendMessage() {
    if (_controller.text.trim().isEmpty || chatId == null) return;
    _firestore
        .collection('randomChats')
        .doc(chatId)
        .collection('messages')
        .add({
      'sender': _auth.currentUser!.uid,
      'text': _controller.text.trim(),
      'timestamp': FieldValue.serverTimestamp(),
    });
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
          body: Center(child: CircularProgressIndicator()));
    }

    if (chatId == null) {
      return const Scaffold(
        body: Center(
          child: Text("Waiting for a partner to join..."),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Anonymous Chat"),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder(
              stream: _firestore
                  .collection('randomChats')
                  .doc(chatId)
                  .collection('messages')
                  .orderBy('timestamp', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final messages = snapshot.data!.docs;
                final uid = _auth.currentUser!.uid;

                return ListView.builder(
                  reverse: true,
                  itemCount: messages.length,
                  itemBuilder: (context, i) {
                    final msg = messages[i];
                    final isMe = msg['sender'] == uid;
                    return Align(
                      alignment:
                          isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin:
                            const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isMe
                              ? Colors.deepPurple.shade200
                              : Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          msg['text'],
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          /// ✅ Curved + Elevated TextField
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: Material(
                    elevation: 4,
                    borderRadius: BorderRadius.circular(30),
                    shadowColor: Colors.black.withOpacity(0.2),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: TextField(
                        controller: _controller,
                        decoration: InputDecoration(
                          hintText: "Type a message...",
                          contentPadding:
                              const EdgeInsets.symmetric(horizontal: 20),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                CircleAvatar(
                  backgroundColor: Colors.deepPurple,
                  radius: 26,
                  child: IconButton(
                    onPressed: _sendMessage,
                    icon: const Icon(Icons.send, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}