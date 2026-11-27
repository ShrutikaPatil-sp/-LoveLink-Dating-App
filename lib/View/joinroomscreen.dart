import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../controller/doodle_controller.dart';
import 'doodle_game_screen.dart';

class JoinRoomScreen extends StatelessWidget {
  JoinRoomScreen({super.key});

  final TextEditingController inviteController = TextEditingController();
  final DoodleController controller = Get.find();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Join a Room")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: inviteController,
              decoration: const InputDecoration(
                labelText: "Enter Invite ID",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                final inviteId = inviteController.text.trim();
                final userId = FirebaseAuth.instance.currentUser!.uid;

                final success = await controller.joinRoom(inviteId, userId);
                if (success) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DoodleGameScreen(
                        roomId: inviteId,
                        userId: userId,
                        opponentId: '',
                      ),
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Invalid Invite ID")),
                  );
                }
              },
              child: const Text("Join Room"),
            ),
          ],
        ),
      ),
    );
  }
}
