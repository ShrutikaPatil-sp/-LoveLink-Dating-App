import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AIIcebreakerBot {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  // ✅ Periodically check group activity
  void monitorActivity(String groupId) async {
    final groupRef = _firestore.collection('groupMessages').doc(groupId).collection('messages');
    final botActivityRef = _firestore.collection('botActivity').doc(groupId);

    final messages = await groupRef.orderBy('timestamp', descending: true).limit(100).get();
    final pairStats = <String, int>{};

    // Count interactions between users
    for (int i = 0; i < messages.docs.length - 1; i++) {
      final senderA = messages.docs[i]['senderId'];
      final senderB = messages.docs[i + 1]['senderId'];
      if (senderA != senderB) {
        final pairKey = [senderA, senderB]..sort();
        final key = "${pairKey[0]}_${pairKey[1]}";
        pairStats[key] = (pairStats[key] ?? 0) + 1;
      }
    }

    await botActivityRef.set({'pairStats': pairStats}, SetOptions(merge: true));

    _detectMatches(groupId, pairStats);
    _maybeAskIcebreaker(groupId);
  }

  // ✅ Detect frequent pairs and suggest private chat
  Future<void> _detectMatches(String groupId, Map<String, int> pairStats) async {
    pairStats.forEach((pairKey, count) async {
      if (count >= 8) {
        final users = pairKey.split('_');
        final userA = users[0];
        final userB = users[1];

        final messageRef = _firestore
            .collection('groupMessages')
            .doc(groupId)
            .collection('messages');

        // Message only visible to those 2 users
        await messageRef.add({
          'senderId': 'AI_BOT',
          'senderName': 'Icebreaker Bot 🤖',
          'text': "💞 Hey you two seem to click well! Would you like to start a private chat?",
          'visibleTo': [userA, userB],
          'timestamp': FieldValue.serverTimestamp(),
        });
      }
    });
  }

  // ✅ Ask icebreaker questions every few hours
  Future<void> _maybeAskIcebreaker(String groupId) async {
    final botActivityRef = _firestore.collection('botActivity').doc(groupId);
    final data = await botActivityRef.get();

    final lastAsked = data.data()?['lastIcebreaker'] as Timestamp?;
    final now = DateTime.now();

    if (lastAsked == null ||
        now.difference(lastAsked.toDate()).inHours >= 4) {
      final question = _generateIcebreaker(await _getGroupTopic(groupId));

      await _firestore
          .collection('groupMessages')
          .doc(groupId)
          .collection('messages')
          .add({
        'senderId': 'AI_BOT',
        'senderName': 'Icebreaker Bot 🤖',
        'text': question,
        'timestamp': FieldValue.serverTimestamp(),
      });

      await botActivityRef.set({'lastIcebreaker': FieldValue.serverTimestamp()},
          SetOptions(merge: true));
    }
  }

  Future<String> _getGroupTopic(String groupId) async {
    final doc = await _firestore.collection('groups').doc(groupId).get();
    return doc.data()?['topic'] ?? "General";
  }

  // ✅ Generate topic-based icebreakers
  String _generateIcebreaker(String topic) {
    final icebreakers = {
      "Anime Fans": [
        "🎬 If you could live in any anime world, which one would it be?",
        "🔥 Who’s your anime crush and why?",
        "⚔️ If you had a superpower from an anime, what would it be?",
      ],
      "Coffee Lovers": [
        "☕ Describe your ideal coffee date in 3 words.",
        "🥐 What’s your go-to coffee order?",
        "🌅 Morning or evening coffee person?",
      ],
      "Gym Freaks": [
        "💪 What song gets you hyped in the gym?",
        "🏋️‍♂️ Who’s your dream workout partner?",
        "🔥 Favorite post-workout meal?",
      ],
      "Movie Fans": [
        "🎥 What’s your all-time favorite movie?",
        "🍿 If you could act in a movie, what genre would it be?",
        "🎬 Which movie couple has the best chemistry?",
      ],
      "Gamers": [
        "🎮 What’s the one game you could play forever?",
        "⚔️ If you were a game character, what would be your special ability?",
        "👾 Favorite gaming moment ever?",
      ],
    };

    final list = icebreakers[topic] ?? ["💡 Share something about yourself!"];
    list.shuffle();
    return list.first;
  }
}
