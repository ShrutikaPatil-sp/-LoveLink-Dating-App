import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:loginpagefordatingapp/Model/doodle_room_model.dart';
import 'package:loginpagefordatingapp/services/doodle_service.dart';

class DoodleResultScreen extends StatefulWidget {
  final String roomId; // ✅ ensure roomId is passed correctly
  const DoodleResultScreen({super.key, required this.roomId});

  @override
  State<DoodleResultScreen> createState() => _DoodleResultScreenState();
}

class _DoodleResultScreenState extends State<DoodleResultScreen> {
  final DoodleService _service = DoodleService();
  DoodleRoom? room;

  @override
  void initState() {
    super.initState();

    /// ✅ Listen to room updates safely
    _service.listenToRoom(widget.roomId).listen((roomData) {
      if (!mounted) return;
      setState(() => room = roomData);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),

      appBar: AppBar(
        title: const Text("Results"),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),

      body: room == null
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text("Prompt:", style: _headingStyle),
                  const SizedBox(height: 5),

                  Text(
                    room!.prompt,
                    textAlign: TextAlign.center,
                    style: _promptStyle,
                  ),

                  const SizedBox(height: 20),

                  Expanded(
                    child: Row(
                      children: [
                        _buildDrawingCard(room!.player1Drawing, "Player 1"),
                        const SizedBox(width: 16),
                        _buildDrawingCard(room!.player2Drawing, "Player 2"),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  Text(
                    "🥳 Winner: ${_getWinner()}",
                    style: _winnerStyle,
                  ),

                  const SizedBox(height: 20),

                  ElevatedButton(
                    onPressed: () {
                      Get.back(); // ✅ Go back to match screen
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.pinkAccent,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 30, vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text("Play Again"),
                  ),
                ],
              ),
            ),
    );
  }

  /// ✅ Convert Base64 to image safely
  Widget _buildDrawingCard(String? base64Img, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white10,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Text(label, style: _playerStyle),
            const SizedBox(height: 10),

            /// ✅ Fix crash when base64 string is empty or null
            if (base64Img == null || base64Img.isEmpty)
              const Expanded(
                child: Center(
                  child: Text(
                    "No drawing submitted",
                    style: TextStyle(color: Colors.white70),
                  ),
                ),
              )
            else
              Expanded(
                child: Image.memory(
                  base64Decode(base64Img),
                  fit: BoxFit.contain,
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// ✅ Winner Logic (random for now)
  String _getWinner() {
    if (room!.player1Drawing == null && room!.player2Drawing == null) {
      return "No Drawings Submitted";
    }
    if (room!.player1Drawing != null && room!.player2Drawing == null) {
      return "Player 1";
    }
    if (room!.player2Drawing != null && room!.player1Drawing == null) {
      return "Player 2";
    }

    return (["Player 1", "Player 2"]..shuffle()).first;
  }
}

/// ✅ TEXT STYLES
const TextStyle _headingStyle = TextStyle(
  fontSize: 20,
  color: Colors.white70,
  fontWeight: FontWeight.w600,
);

const TextStyle _promptStyle = TextStyle(
  fontSize: 26,
  color: Colors.white,
  fontWeight: FontWeight.bold,
);

const TextStyle _winnerStyle = TextStyle(
  fontSize: 24,
  color: Colors.greenAccent,
  fontWeight: FontWeight.w700,
);

const TextStyle _playerStyle = TextStyle(
  fontSize: 18,
  color: Colors.white,
);
