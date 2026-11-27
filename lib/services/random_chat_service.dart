// lib/services/random_chat_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:loginpagefordatingapp/Model/random_chat_user.dart';


class RandomChatService {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  /// Get current user as RandomChatUser
  Future<RandomChatUser?> getCurrentUser() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return null;

    final doc = await _firestore.collection('randomChatUsers').doc(uid).get();
    if (!doc.exists) return null;

    return RandomChatUser.fromMap(doc.data()!, uid);
  }

  /// Mark user as consented and available for random chat
  Future<void> registerUserConsent() async {
    final uid = _auth.currentUser!.uid;
    await _firestore.collection('randomChatUsers').doc(uid).set({
      'uid': uid,
      'consented': true,
      'activeChatId': null,
      'joinedOn': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Find or create a chat with another available user
  Future<String?> findOrCreateChat() async {
    final uid = _auth.currentUser!.uid;
    final userRef = _firestore.collection('randomChatUsers').doc(uid);

    // Check existing
    final existing = await _firestore
        .collection('randomChats')
        .where('users', arrayContains: uid)
        .limit(1)
        .get();

    if (existing.docs.isNotEmpty) return existing.docs.first.id;

    // Find random partner
    final partnerSnap = await _firestore
        .collection('randomChatUsers')
        .where('consented', isEqualTo: true)
        .where('activeChatId', isNull: true)
        .where(FieldPath.documentId, isNotEqualTo: uid)
        .limit(1)
        .get();

    if (partnerSnap.docs.isEmpty) return null;

    final partnerId = partnerSnap.docs.first.id;

    // Create chat document
    final newChat = await _firestore.collection('randomChats').add({
      'users': [uid, partnerId],
      'createdAt': FieldValue.serverTimestamp(),
      'expiresInDays': 3,
      'revealed': false,
    });

    // Update both users
    await userRef.update({'activeChatId': newChat.id});
    await _firestore
        .collection('randomChatUsers')
        .doc(partnerId)
        .update({'activeChatId': newChat.id});

    return newChat.id;
  }

  /// Send a message in chat
  Future<void> sendMessage(String chatId, String text) async {
    final uid = _auth.currentUser!.uid;
    await _firestore.collection('randomChats').doc(chatId).collection('messages').add({
      'sender': uid,
      'text': text,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  /// Reveal both users after 3 days (manual confirmation)
  Future<void> revealIdentities(String chatId) async {
    await _firestore.collection('randomChats').doc(chatId).update({'revealed': true});
  }

  /// Check if chat expired (for scheduled function or daily check)
  Future<bool> isChatExpired(String chatId) async {
    final doc = await _firestore.collection('randomChats').doc(chatId).get();
    if (!doc.exists) return true;

    final data = doc.data()!;
    final createdAt = (data['createdAt'] as Timestamp).toDate();
    final expiresInDays = data['expiresInDays'] ?? 3;

    final expiryDate = createdAt.add(Duration(days: expiresInDays));
    return DateTime.now().isAfter(expiryDate);
  }
}
