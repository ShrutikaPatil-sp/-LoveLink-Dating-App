import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:loginpagefordatingapp/Model/group_model.dart';
import 'ai_icebreaker_bot.dart';

class GroupChatScreen extends StatefulWidget {
  final GroupModel group;
  const GroupChatScreen({super.key, required this.group});

  @override
  State<GroupChatScreen> createState() => _GroupChatScreenState();
}

class _GroupChatScreenState extends State<GroupChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;
  final ScrollController _scrollController = ScrollController();
  late String currentUid;
  final bot = AIIcebreakerBot();

  @override
  void initState() {
    super.initState();
    currentUid = _auth.currentUser!.uid;
    _joinGroup();
  }

  Future<void> _joinGroup() async {
    final groupRef = _firestore.collection('groups').doc(widget.group.id);
    await groupRef.set({
      'members': FieldValue.arrayUnion([currentUid])
    }, SetOptions(merge: true));
  }

  void _sendMessage() {
    if (_controller.text.trim().isEmpty) return;
    _firestore
        .collection('groupMessages')
        .doc(widget.group.id)
        .collection('messages')
        .add({
      'senderId': currentUid,
      'senderName': _auth.currentUser!.displayName ?? 'User',
      'senderPhoto': _auth.currentUser!.photoURL ?? '',
      'text': _controller.text.trim(),
      'timestamp': FieldValue.serverTimestamp(),
    });
    _controller.clear();
    bot.monitorActivity(widget.group.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        // backgroundColor: Colors.deepPurpleAccent,
        elevation: 3,
        title: Row(
          children: [
            CircleAvatar(
              backgroundImage: NetworkImage(widget.group.imageUrl),
            ),
            const SizedBox(width: 10),
            Text(
              widget.group.name,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder(
              stream: _firestore
                  .collection('groupMessages')
                  .doc(widget.group.id)
                  .collection('messages')
                  .orderBy('timestamp', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final messages = snapshot.data!.docs;

                return ListView.builder(
                  reverse: true,
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final msg = messages[index];
                    final data = msg.data() as Map<String, dynamic>? ?? {};
                    final isMe = data['senderId'] == currentUid;
                    final isBot = data['senderId'] == 'AI_BOT';
                    final senderPhoto = (data['senderPhoto'] ?? '').toString();
                    final myPhoto = _auth.currentUser?.photoURL ?? '';
                    final time = data['timestamp'] != null
                        ? DateFormat('hh:mm a')
                            .format((data['timestamp'] as Timestamp).toDate())
                        : '';

                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4.0),
                      child: Row(
                        mainAxisAlignment: isMe
                            ? MainAxisAlignment.end
                            : MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          if (!isMe && !isBot)
                            CircleAvatar(
                              radius: 18,
                              backgroundColor: Colors.grey.shade300,
                              backgroundImage: senderPhoto.isNotEmpty
                                  ? NetworkImage(senderPhoto)
                                  : null,
                              child: senderPhoto.isEmpty
                                  ? const Icon(Icons.person, size: 18, color: Colors.black54)
                                  : null,
                            ),
                          if (!isMe && !isBot) const SizedBox(width: 8),

                          // Chat bubble
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isBot
                                    ? Colors.amber[100]
                                    : isMe
                                        ? Colors.deepPurpleAccent
                                        : Colors.grey[300],
                                gradient: isBot
                                    ? null
                                    : isMe
                                        ? const LinearGradient(
                                            colors: [
                                              Color(0xFF6A5AE0),
                                              Color(0xFF8E6CF2)
                                            ],
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                          )
                                        : null,
                                borderRadius: BorderRadius.only(
                                  topLeft: const Radius.circular(16),
                                  topRight: const Radius.circular(16),
                                  bottomLeft: Radius.circular(isMe ? 16 : 0),
                                  bottomRight: Radius.circular(isMe ? 0 : 16),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (!isMe)
                                    Text(
                                      data['senderName']?.toString() ?? 'User',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  Text(
                                    data['text']?.toString() ?? '',
                                    style: TextStyle(
                                      fontSize: 15,
                                      color: isMe
                                          ? Colors.white
                                          : Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    time,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: isMe
                                          ? Colors.white70
                                          : Colors.black54,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          if (isMe) const SizedBox(width: 8),
                          if (isMe)
                            CircleAvatar(
                              radius: 18,
                              backgroundColor: Colors.deepPurple.shade100,
                              backgroundImage: myPhoto.isNotEmpty
                                  ? NetworkImage(myPhoto)
                                  : null,
                              child: myPhoto.isEmpty
                                  ? const Icon(Icons.person, size: 18, color: Colors.deepPurple)
                                  : null,
                            ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // Message input field
          SafeArea(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(30),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: TextField(
                        controller: _controller,
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          hintText: "Type a message...",
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: const Color.fromARGB(255, 114, 233, 231),
                    child: IconButton(
                      icon: const Icon(Icons.send, color: Colors.white),
                      onPressed: _sendMessage,
                    ),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}