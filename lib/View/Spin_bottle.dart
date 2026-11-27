import 'dart:math';
import 'package:flutter/material.dart';

class SpinTheBottleGame extends StatefulWidget {
  const SpinTheBottleGame({super.key});

  @override
  State<SpinTheBottleGame> createState() => _SpinTheBottleGameState();
}

class _SpinTheBottleGameState extends State<SpinTheBottleGame>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  double _currentAngle = 0.0;
  final Random _random = Random();

  // Romantic Prompts for Couples
  final List<String> prompts = [
    "Truth",
    "Dare",
    "Kiss",
    "Massage",
    "Secret",
    "Hug"
  ];

  String selectedPrompt = "";

  @override
  void initState() {
    super.initState();

    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 3));

    _controller.addListener(() {
      setState(() {
        _currentAngle = _animation.value;
      });
    });

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        int promptIndex =
            ((_currentAngle % (2 * pi)) / (2 * pi) * prompts.length).floor();
        setState(() {
          selectedPrompt = prompts[promptIndex];
        });
      }
    });
  }

  void spinBottle() {
    double randomSpin = _random.nextDouble() * 6 * pi + 4 * pi; // 2–3 spins
    _animation = Tween<double>(
      begin: _currentAngle,
      end: _currentAngle + randomSpin,
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );

    _controller.reset();
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildPlayerCircle(double size) {
    final center = size / 2;
    final radius = size / 2.5;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Circle background
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.pink.shade50,
              boxShadow: const [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 6,
                  offset: Offset(0, 4),
                ),
              ],
            ),
          ),
          // Prompts positioned around the circle
          for (int i = 0; i < prompts.length; i++)
            Positioned(
              left: center + radius * cos(2 * pi * i / prompts.length) - 30,
              top: center + radius * sin(2 * pi * i / prompts.length) - 30,
              child: CircleAvatar(
                radius: 30,
                backgroundColor: Theme.of(context).colorScheme.primary,
                child: Padding(
                  padding: const EdgeInsets.all(4.0),
                  child: FittedBox(
                    child: Text(
                      prompts[i],
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
            ),
          // Rotating bottle
          Transform.rotate(
            angle: _currentAngle,
            child: Image.asset(
              "assets/images/bottle.png",
              width: 100,
              height: 100,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 237, 207, 218),
      appBar: AppBar(
        title: const Text("Spin the Bottle"),
        // backgroundColor: Colors.pinkAccent,
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildPlayerCircle(300),
            const SizedBox(height: 50),
            ElevatedButton(
              onPressed: spinBottle,
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text(
                "SPIN",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 30),
            if (selectedPrompt.isNotEmpty)
              Text(
                "Bottle points to: $selectedPrompt",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
