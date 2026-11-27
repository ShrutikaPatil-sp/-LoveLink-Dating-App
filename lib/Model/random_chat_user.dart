// lib/models/random_chat_user.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class RandomChatUser {
  final String uid;
  final bool consented;
  final String? activeChatId;
  final Timestamp? joinedOn;

  RandomChatUser({
    required this.uid,
    required this.consented,
    this.activeChatId,
    this.joinedOn,
  });

  factory RandomChatUser.fromMap(Map<String, dynamic> data, String uid) {
    return RandomChatUser(
      uid: uid,
      consented: data['consented'] ?? false,
      activeChatId: data['activeChatId'],
      joinedOn: data['joinedOn'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'consented': consented,
      'activeChatId': activeChatId,
      'joinedOn': joinedOn ?? FieldValue.serverTimestamp(),
    };
  }
}
