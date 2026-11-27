import 'dart:math';
import 'package:flutter/material.dart';

class WouldYouRatherGame extends StatefulWidget {
  const WouldYouRatherGame({super.key});

  @override
  State<WouldYouRatherGame> createState() => _WouldYouRatherGameState();
}

class _WouldYouRatherGameState extends State<WouldYouRatherGame>
    with SingleTickerProviderStateMixin {
  final Random random = Random();
  int selected = -1; // No option selected initially

  List<Map<String, String>> questions = [
    {
      "a": "Go on a long night drive together 🚗✨",
      "b": "Watch movies and cuddle at home 🎬💕"
    },
    {
      "a": "Share a single milkshake 🍨",
      "b": "Feed each other dessert 🍰😳"
    },
    {
      "a": "Hold hands in public 🤝",
      "b": "Secret romantic texts all day ✉💘"
    },
    {
      "a": "Slow dance with no music 💃🕺",
      "b": "Sing a duet together 🎤❤"
    },
  ];

  late Map<String, String> currentQuestion;

  @override
  void initState() {
    currentQuestion = getRandomQuestion();
    super.initState();
  }

  Map<String, String> getRandomQuestion() {
    return questions[random.nextInt(questions.length)];
  }

  void selectOption(int option) {
    if (selected != -1) return;

    setState(() => selected = option);

    Future.delayed(const Duration(seconds: 2), () {
      setState(() {
        selected = -1;
        currentQuestion = getRandomQuestion();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Would You Rather? 💞"),
        centerTitle: true,
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 700),
        transitionBuilder: (child, animation) =>
            SlideTransition(
              position: Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
                  .animate(animation),
              child: child,
            ),
        child: Column(
          key: ValueKey(currentQuestion),
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "Pick one...",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 30),

            // OPTION A
            GestureDetector(
              onTap: () => selectOption(0),
              child: buildOption(
                currentQuestion["a"]!,
                selected == 0,
                color,
                "62% people choose this"
              ),
            ),

            const SizedBox(height: 25),

            // OPTION B
            GestureDetector(
              onTap: () => selectOption(1),
              child: buildOption(
                currentQuestion["b"]!,
                selected == 1,
                Colors.pinkAccent,
                "38% people choose this"
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildOption(String text, bool isSelected, Color color, String result) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: 330,
      padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 16),
      decoration: BoxDecoration(
        color: isSelected ? color : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color, width: 2),
        boxShadow: [
          BoxShadow(
            blurRadius: 14,
            color: Colors.black.withOpacity(0.15),
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Center(
        child: Text(
          isSelected ? result : text,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: isSelected ? Colors.white : Colors.black87,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}