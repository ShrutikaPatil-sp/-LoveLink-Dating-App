// ignore_for_file: use_build_context_synchronously
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';
import 'package:google_fonts/google_fonts.dart';

class ChatScreen extends StatefulWidget {
  final String peerId;
  final String peerName;

  const ChatScreen({super.key, required this.peerId, required this.peerName});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final TextEditingController _messageController = TextEditingController();

  bool _isTyping = false;

  @override
  void initState() {
    super.initState();

    /// ✅ Prevent opening chat with yourself
    final uid = _auth.currentUser!.uid;
    if (widget.peerId == uid) {
      Future.delayed(Duration.zero, () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("You cannot chat with yourself"),
            backgroundColor: Colors.red,
          ),
        );
        Navigator.pop(context);
      });
    }
  }

  /// ✅ Generate Chat ID based on UIDs (sorted alphabetically to match ChatListPage & FavouriteScreen)
  String getChatId(String a, String b) {
    final ids = [a, b]..sort();
    return ids.join('_');
  }

  /// ✅ Update typing status
  void updateTypingStatus(bool isTyping) {
    final uid = _auth.currentUser!.uid;
    if (widget.peerId == uid) return; // 🔒 Don't update typing with self

    _firestore.collection("chats").doc(getChatId(uid, widget.peerId)).set({
      "typing_$uid": isTyping,
    }, SetOptions(merge: true));
  }

  /// ✅ Pick Image and upload
  Future<void> pickImage() async {
    if (widget.peerId == _auth.currentUser!.uid) return; // stop sending image to self

    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image == null) return;

    final uid = _auth.currentUser!.uid;
    final chatId = getChatId(uid, widget.peerId);
    File file = File(image.path);

    final ref = FirebaseStorage.instance
        .ref()
        .child("chat_images")
        .child("$chatId-${DateTime.now().millisecondsSinceEpoch}.jpg");

    await ref.putFile(file);
    final imageUrl = await ref.getDownloadURL();

    _firestore.collection("chats").doc(chatId).collection("messages").add({
      "message": "",
      "imageUrl": imageUrl,
      "senderId": uid,
      "receiverId": widget.peerId,
      "timestamp": FieldValue.serverTimestamp(),
    });
  }

  /// ✅ Delete chat only for me
  Future<void> deleteChatForMe() async {
    final uid = _auth.currentUser!.uid;
    final chatId = getChatId(uid, widget.peerId);

    final messages = await _firestore
        .collection("chats")
        .doc(chatId)
        .collection("messages")
        .where("senderId", isEqualTo: uid)
        .get();

    WriteBatch batch = _firestore.batch();
    for (var msg in messages.docs) {
      batch.delete(msg.reference);
    }
    await batch.commit();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text("Chat deleted for you"),
        backgroundColor: Colors.green,
      ),
    );
  }

  /// ✅ Delete chat for both users
  Future<void> deleteChatForBoth() async {
    final uid = _auth.currentUser!.uid;
    final chatId = getChatId(uid, widget.peerId);

    final messages = await _firestore
        .collection("chats")
        .doc(chatId)
        .collection("messages")
        .get();

    WriteBatch batch = _firestore.batch();
    for (var msg in messages.docs) {
      batch.delete(msg.reference);
    }
    await batch.commit();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text("Chat deleted for both users"),
        backgroundColor: Colors.green,
      ),
    );
  }

  /// ✅ Popup for delete options
  void showDeleteOption() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete Chat"),
        content: const Text("Choose delete option"),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              deleteChatForMe();
            },
            child: const Text("Delete For Me"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              deleteChatForBoth();
            },
            child: const Text(
              "Delete For Both",
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    final uid = _auth.currentUser!.uid;
    final chatId = getChatId(uid, widget.peerId);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        leadingWidth: 40,
        title: StreamBuilder<DocumentSnapshot>(
          stream: _firestore.collection("users").doc(widget.peerId).snapshots(),
          builder: (context, snapshot) {
            final data = snapshot.data?.data() as Map<String, dynamic>? ?? {};
            final profilePhoto = data["profilePhoto"] ?? data["image"] ?? "";
            final isOnline = data["isOnline"] ?? false;

            return Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: Colors.grey.shade100,
                  backgroundImage: profilePhoto.isNotEmpty ? NetworkImage(profilePhoto) : null,
                  child: profilePhoto.isEmpty ? const Icon(Icons.person, size: 20) : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.peerName,
                        style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: isOnline ? Colors.green : Colors.grey.shade400,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isOnline ? "Active now" : "Offline",
                            style: GoogleFonts.inter(fontSize: 11, color: Colors.black54),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
        actions: [
          IconButton(icon: const Icon(Icons.videocam_outlined, color: Colors.black54), onPressed: () {}),
          IconButton(icon: const Icon(Icons.call_outlined, color: Colors.black54), onPressed: () {}),
          PopupMenuButton(
            icon: const Icon(Icons.more_vert, color: Colors.black54),
            onSelected: (value) {
              if (value == "delete") showDeleteOption();
            },
            itemBuilder: (_) => const [PopupMenuItem(value: "delete", child: Text("Delete Chat"))],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          const Divider(height: 1, thickness: 0.5),
          Expanded(
            child: Container(
              color: const Color(0xFFFBFBFB),
              child: StreamBuilder(
                stream: _firestore
                    .collection("chats")
                    .doc(chatId)
                    .collection("messages")
                    .orderBy("timestamp", descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                  var messages = snapshot.data!.docs;

                  return ListView.builder(
                    reverse: true,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                    itemCount: messages.length,
                    itemBuilder: (context, i) {
                      var msg = messages[i];
                      bool isMe = msg["senderId"] == uid;
                      bool isLast = i == 0 || messages[i - 1]["senderId"] != msg["senderId"];

                      return _buildMessageBubble(msg, isMe, isLast);
                    },
                  );
                },
              ),
            ),
          ),
          _buildTypingIndicator(chatId),
          _buildInputArea(uid, chatId),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(DocumentSnapshot msg, bool isMe, bool isLast) {
    final hasImage = msg.data().toString().contains("imageUrl") && msg["imageUrl"] != "";

    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 12 : 4),
      child: Column(
        crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          if (hasImage)
            GestureDetector(
              onTap: () {
                // Show full screen image
              },
              child: Container(
                constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.7),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10)],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.network(
                    msg["imageUrl"],
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, progress) {
                      if (progress == null) return child;
                      return Container(
                        height: 200,
                        width: 200,
                        color: Colors.grey.shade100,
                        child: const Center(child: CircularProgressIndicator()),
                      );
                    },
                  ),
                ),
              ),
            )
          else
            Container(
              constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                gradient: isMe
                    ? const LinearGradient(
                        colors: [Color(0xFFFD297B), Color(0xFFFF655B)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                color: isMe ? null : Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(20),
                  topRight: const Radius.circular(20),
                  bottomLeft: Radius.circular(isMe ? 20 : 5),
                  bottomRight: Radius.circular(isMe ? 5 : 20),
                ),
                boxShadow: [
                  if (!isMe)
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 5,
                      offset: const Offset(0, 2),
                    ),
                ],
              ),
              child: Text(
                msg["message"] ?? "",
                style: GoogleFonts.inter(
                  color: isMe ? Colors.white : Colors.black87,
                  fontSize: 15,
                  height: 1.4,
                ),
              ),
            ),
          if (isLast)
            Padding(
              padding: const EdgeInsets.only(top: 4, left: 4, right: 4),
              child: Text(
                _formatTimestamp(msg["timestamp"]),
                style: GoogleFonts.inter(fontSize: 10, color: Colors.grey.shade400),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTypingIndicator(String chatId) {
    return StreamBuilder<DocumentSnapshot>(
      stream: _firestore.collection("chats").doc(chatId).snapshots(),
      builder: (context, snapshot) {
        final data = snapshot.data?.data() as Map<String, dynamic>? ?? {};
        bool peerTyping = data["typing_${widget.peerId}"] ?? false;

        if (!peerTyping) return const SizedBox.shrink();

        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: Row(
            children: [
              Text(
                "${widget.peerName} is typing",
                style: GoogleFonts.inter(fontSize: 12, color: Colors.grey.shade500, fontStyle: FontStyle.italic),
              ),
              const SizedBox(width: 4),
              _dotAnimation(),
            ],
          ),
        );
      },
    );
  }

  Widget _dotAnimation() {
    // Simplified dot animation or just text
    return const Text("...", style: TextStyle(fontWeight: FontWeight.bold));
  }

  Widget _buildInputArea(String uid, String chatId) {
    return Container(
      padding: EdgeInsets.fromLTRB(16, 8, 16, MediaQuery.of(context).padding.bottom + 8),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, -2)),
        ],
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline, color: Color(0xFFFD297B), size: 28),
            onPressed: pickImage,
          ),
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F2F5),
                borderRadius: BorderRadius.circular(25),
              ),
              child: TextField(
                controller: _messageController,
                onChanged: (text) {
                  setState(() => _isTyping = text.isNotEmpty);
                  updateTypingStatus(_isTyping);
                },
                decoration: InputDecoration(
                  hintText: "Type a message...",
                  hintStyle: GoogleFonts.inter(color: Colors.grey.shade500, fontSize: 15),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
                maxLines: 4,
                minLines: 1,
              ),
            ),
          ),
          GestureDetector(
            onTap: () {
              if (_messageController.text.trim().isEmpty || widget.peerId == uid) return;

              _firestore.collection("chats").doc(chatId).collection("messages").add({
                "message": _messageController.text.trim(),
                "senderId": uid,
                "receiverId": widget.peerId,
                "timestamp": FieldValue.serverTimestamp(),
              });

              updateTypingStatus(false);
              _messageController.clear();
            },
            child: Container(
              height: 44,
              width: 44,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFD297B), Color(0xFFFF655B)],
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: const Color(0xFFFD297B).withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 4)),
                ],
              ),
              child: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTimestamp(dynamic timestamp) {
    if (timestamp == null) return "";
    final date = (timestamp as Timestamp).toDate();
    final hour = date.hour > 12 ? date.hour - 12 : date.hour;
    final period = date.hour >= 12 ? "PM" : "AM";
    final minute = date.minute.toString().padLeft(2, '0');
    return "$hour:$minute $period";
  }
}