import 'package:cloud_firestore/cloud_firestore.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Send a message
  Future<void> sendMessage(String chatId, String senderEmail, String message) async {
    await _firestore
        .collection('chatLoby')
        .doc(chatId)
        .collection('messages')
        .add({
      'senderEmail': senderEmail,
      'message': message,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  // Stream messages in real-time
  Stream<QuerySnapshot> getMessages(String chatId) {
    return _firestore
        .collection('chatLoby')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots();
  }
}
