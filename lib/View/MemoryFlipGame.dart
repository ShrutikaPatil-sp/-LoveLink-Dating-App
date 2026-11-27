import 'dart:async';
import 'package:flutter/material.dart';

class MemoryFlipGame extends StatefulWidget {
  const MemoryFlipGame({super.key});

  @override
  State<MemoryFlipGame> createState() => _MemoryFlipGameState();
}

class _MemoryFlipGameState extends State<MemoryFlipGame> {
  List<String> emojis = [
    "❤", "💋", "😍", "🌹", // romantic set
    "❤", "💋", "😍", "🌹",
  ];

  List<bool> flipped = [];
  List<bool> matched = [];
  int firstIndex = -1;
  int moves = 0;
  int score = 0;

  @override
  void initState() {
    emojis.shuffle();
    flipped = List.generate(emojis.length, (_) => false);
    matched = List.generate(emojis.length, (_) => false);
    super.initState();
  }

  void flipCard(int index) {
    if (flipped[index] || matched[index]) return;

    setState(() => flipped[index] = true);

    if (firstIndex == -1) {
      firstIndex = index;
    } else {
      moves++;
      if (emojis[firstIndex] == emojis[index]) {
        // match found
        matched[firstIndex] = true;
        matched[index] = true;
        score++;
        firstIndex = -1;

        if (score == emojis.length ~/ 2) {
          Future.delayed(const Duration(milliseconds: 500), () {
            showWinDialog();
          });
        }
      } else {
        // mismatch → hide both cards
        Future.delayed(const Duration(milliseconds: 800), () {
          setState(() {
            flipped[firstIndex] = false;
            flipped[index] = false;
          });
          firstIndex = -1;
        });
      }
    }
  }

  void restartGame() {
    setState(() {
      emojis.shuffle();
      flipped = List.generate(emojis.length, (_) => false);
      matched = List.generate(emojis.length, (_) => false);
      firstIndex = -1;
      moves = 0;
      score = 0;
    });
  }

  void showWinDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("💘 Perfect Match!"),
        content: Text("You finished in $moves moves.\n\nGreat bonding!"),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              restartGame();
            },
            child: const Text("Play Again"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Memory Match ❤"),
        centerTitle: true,
      ),

      body: Column(
        children: [
          const SizedBox(height: 20),

          Text(
            "Match the romantic pairs 🤝",
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 10),

          Text("Moves: $moves   •   Score: $score",
              style: TextStyle(fontSize: 16, color: color)
          ),

          const SizedBox(height: 20),

          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(20),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: emojis.length,
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () => flipCard(index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    decoration: BoxDecoration(
                      color: flipped[index] || matched[index]
                          ? Colors.pinkAccent
                          : Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 6,
                          offset: const Offset(0, 4),
                        )
                      ],
                    ),
                    alignment: Alignment.center,
                    child: AnimatedScale(
                      duration: const Duration(milliseconds: 200),
                      scale: flipped[index] || matched[index] ? 1 : 0,
                      child: Text(
                        flipped[index] || matched[index] ? emojis[index] : "",
                        style: const TextStyle(fontSize: 48),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}