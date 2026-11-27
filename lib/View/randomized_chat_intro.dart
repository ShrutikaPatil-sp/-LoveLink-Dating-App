import 'package:flutter/material.dart';
import 'randomized_chat_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RandomizedChatIntro extends StatefulWidget {
  const RandomizedChatIntro({super.key});

  @override
  State<RandomizedChatIntro> createState() => _RandomizedChatIntroState();
}

class _RandomizedChatIntroState extends State<RandomizedChatIntro> {
  bool _accepted = false;
  bool _loading = true;
  bool _alreadyConsented = false;

  @override
  void initState() {
    super.initState();
    _checkConsentStatus();
  }

  Future<void> _checkConsentStatus() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final doc = await FirebaseFirestore.instance
        .collection('randomChatUsers')
        .doc(uid)
        .get();

    if (doc.exists && doc.data()?['consented'] == true) {
      // user already accepted before, go straight to chat
      setState(() {
        _alreadyConsented = true;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const RandomizedChatScreen()),
        );
      });
    } else {
      setState(() => _loading = false);
    }
  }

  Future<void> _acceptAndContinue() async {
    setState(() => _loading = true);
    final uid = FirebaseAuth.instance.currentUser!.uid;
    await FirebaseFirestore.instance.collection('randomChatUsers').doc(uid).set({
      'uid': uid,
      'consented': true,
      'activeChatId': null,
      'joinedOn': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    setState(() => _loading = false);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const RandomizedChatScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading || _alreadyConsented) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: Colors.deepPurple.shade50,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.deepPurple.withOpacity(0.2),
                  blurRadius: 12,
                  offset: const Offset(0, 8),
                )
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.chat_bubble_outline,
                    color: Colors.deepPurple, size: 80),
                const SizedBox(height: 16),
                const Text(
                  "Welcome to Randomized Chat 💬",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  "You’ll be paired randomly with another user for 3 days of anonymous chat. After that, you can decide to reveal your identities.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 20),
                CheckboxListTile(
                  activeColor: Colors.deepPurple,
                  title: const Text("I agree to join randomized chat."),
                  value: _accepted,
                  onChanged: (v) => setState(() => _accepted = v!),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  onPressed: _accepted && !_loading ? _acceptAndContinue : null,
                  child: _loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("Join Now"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}