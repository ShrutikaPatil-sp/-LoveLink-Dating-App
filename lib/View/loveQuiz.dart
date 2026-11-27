import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:confetti/confetti.dart';

class ThisOrThatPage extends StatefulWidget {
  const ThisOrThatPage({super.key});

  @override
  State<ThisOrThatPage> createState() => _ThisOrThatPageState();
}

class _ThisOrThatPageState extends State<ThisOrThatPage>
    with SingleTickerProviderStateMixin {
  List<List<String>> pairs = [];
  int currentIndex = 0;
  String? selectedOption;
  String? partnerSelection;
  bool isMatch = false;

  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    loadPairs();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 2));
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  Future<void> loadPairs() async {
    final String response =
        await rootBundle.loadString('assets/data/this_or_that.json');
    final data = await json.decode(response);

    setState(() {
      pairs = List<List<String>>.from(
        (data['pairs'] as List).map((pair) => List<String>.from(pair)),
      );
    });
  }

  void selectOption(String choice) {
    setState(() {
      selectedOption = choice;
      partnerSelection =
          Random().nextBool() ? pairs[currentIndex][0] : pairs[currentIndex][1];
      isMatch = (partnerSelection == selectedOption);
    });

    if (isMatch) {
      _confettiController.play();
    }

    // move to next after delay
    Future.delayed(const Duration(seconds: 2), () {
      if (currentIndex < pairs.length - 1) {
        setState(() {
          currentIndex++;
          selectedOption = null;
          partnerSelection = null;
          isMatch = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (pairs.isEmpty) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final currentPair = pairs[currentIndex];

    return Scaffold(
      body: Stack(
        alignment: Alignment.center,
        children: [
          // Gradient background
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFF48FB1), Color(0xFFBA68C8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          // Confetti
          ConfettiWidget(
            confettiController: _confettiController,
            blastDirectionality: BlastDirectionality.explosive,
            emissionFrequency: 0.05,
            numberOfParticles: 25,
            colors: const [Colors.pink, Colors.purple, Colors.amber],
          ),

          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  "💞 This or That 💞",
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    shadows: [Shadow(blurRadius: 10, color: Colors.black26)],
                  ),
                ),
                const SizedBox(height: 40),

                AnimatedContainer(
                  duration: const Duration(milliseconds: 500),
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: Colors.white70, width: 2),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        "Pick One 👇",
                        style: TextStyle(
                            color: Colors.white70,
                            fontSize: 20,
                            fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 20),
                      ...currentPair.map((option) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 400),
                              curve: Curves.easeInOut,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: selectedOption == option
                                    ? Colors.pinkAccent
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(20),
                                onTap: selectedOption == null
                                    ? () => selectOption(option)
                                    : null,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 18, horizontal: 16),
                                  child: Center(
                                    child: Text(
                                      option,
                                      style: TextStyle(
                                        fontSize: 20,
                                        color: selectedOption == option
                                            ? Colors.white
                                            : Colors.black87,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          )),
                    ],
                  ),
                ),
                const SizedBox(height: 40),

                if (selectedOption != null)
                  AnimatedOpacity(
                    opacity: isMatch ? 1 : 0,
                    duration: const Duration(milliseconds: 400),
                    child: Column(
                      children: const [
                        Text(
                          "💖 It’s a Match! 💖",
                          style: TextStyle(
                              fontSize: 26,
                              color: Colors.white,
                              fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 10),
                        Text(
                          "You both picked the same one!",
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 16,
                          ),
                        ),
                      ],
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
