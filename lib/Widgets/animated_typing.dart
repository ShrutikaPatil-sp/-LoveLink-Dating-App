import 'package:flutter/material.dart';

class AnimatedTyping extends StatefulWidget {
  const AnimatedTyping({super.key});
  @override
  State<AnimatedTyping> createState() => _AnimatedTypingState();
}

class _AnimatedTypingState extends State<AnimatedTyping> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<int> _dots;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: const Duration(milliseconds: 900), vsync: this)..repeat();
    _dots = StepTween(begin: 0, end: 3).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _dots,
      builder: (_, __) {
        final dots = '.' * _dots.value;
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(16)),
          child: Text('Typing$dots', style: TextStyle(color: Colors.black54)),
        );
      },
    );
  }
}
