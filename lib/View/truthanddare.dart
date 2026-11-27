import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:confetti/confetti.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'package:firebase_database/firebase_database.dart';

class TruthOrDarePage extends StatefulWidget {
  const TruthOrDarePage({super.key});

  @override
  State<TruthOrDarePage> createState() => _TruthOrDarePageState();
}

class _TruthOrDarePageState extends State<TruthOrDarePage>
    with SingleTickerProviderStateMixin {
  List<String> truths = [];
  List<String> dares = [];
  List<String> players = ["Player 1", "Player 2", "Player 3"]; // 🔹 Add your players here
  int currentPlayerIndex = 0;

  String? currentPrompt;
  String? currentType;

  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    loadPrompts();

    _controller =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _scaleAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeOutBack);
    _confettiController = ConfettiController(duration: const Duration(seconds: 2));
  }

  @override
  void dispose() {
    _controller.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  Future<void> loadPrompts() async {
    final String response =
        await rootBundle.loadString('assets/data/truth_or_dare.json');
    final data = await json.decode(response);

    setState(() {
      truths = List<String>.from(data['truths']);
      dares = List<String>.from(data['dares']);
    });
  }

  void showRandomPrompt(String type) {
    final random = Random();
    String prompt = "";

    if (type == "truth" && truths.isNotEmpty) {
      prompt = truths[random.nextInt(truths.length)];
    } else if (type == "dare" && dares.isNotEmpty) {
      prompt = dares[random.nextInt(dares.length)];
    }

    setState(() {
      currentPrompt = prompt;
      currentType = type;
    });

    _controller.forward(from: 0);
    _confettiController.play();
  }

  void nextPlayer() {
    setState(() {
      currentPlayerIndex = (currentPlayerIndex + 1) % players.length;
      currentPrompt = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    String currentPlayer = players[currentPlayerIndex];

    return Scaffold(
      body: Stack(
        alignment: Alignment.center,
        children: [
          // 🌈 Gradient Background
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFF48FB1), Color(0xFFBA68C8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          // 🎊 Confetti Animation
          ConfettiWidget(
            confettiController: _confettiController,
            blastDirectionality: BlastDirectionality.explosive,
            shouldLoop: false,
            colors: const [
              Colors.red,
              Colors.blue,
              Colors.yellow,
              Colors.green,
              Colors.purple
            ],
          ),

          // 🧠 Game Content
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "🎮 Truth or Dare 💖",
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        color: Colors.black,
                        blurRadius: 8,
                        offset: const Offset(2, 2),
                      )
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  "👤 $currentPlayer's Turn",
                  style: const TextStyle(
                    fontSize: 22,
                    color: Colors.white70,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 30),

                if (currentPrompt != null)
                  ScaleTransition(
                    scale: _scaleAnimation,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeInOut,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: currentType == "truth"
                              ? [Colors.purpleAccent, Colors.blueAccent]
                              : [Colors.redAccent, Colors.orangeAccent],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 12,
                            offset: Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Text(
                        currentPrompt!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                          height: 1.5,
                        ),
                      ),
                    ),
                  )
                else
                  const Text(
                    "Pick a side 👇",
                    style: TextStyle(
                      fontSize: 20,
                      color: Colors.white70,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                const SizedBox(height: 40),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton(
                      onPressed: () => showRandomPrompt("truth"),
                      style: ElevatedButton.styleFrom(
                        // backgroundColor: Colors.purpleAccent,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 40, vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        elevation: 10,
                      ),
                      child: const Text(
                        "Truth 😇",
                        style: TextStyle(fontSize: 18, color: Colors.white),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () => showRandomPrompt("dare"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 40, vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        elevation: 10,
                      ),
                      child: const Text(
                        "Dare 😈",
                        style: TextStyle(fontSize: 18, color: Colors.white),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 40),

                if (currentPrompt != null)
                  ElevatedButton.icon(
                    onPressed: nextPlayer,
                    icon: const Icon(Icons.arrow_forward_ios),
                    label: const Text("Next Player"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.greenAccent.shade400,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 40, vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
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
