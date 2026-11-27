import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class FlamesAnimatedGame extends StatefulWidget {
  const FlamesAnimatedGame({super.key});

  @override
  State<FlamesAnimatedGame> createState() => _FlamesAnimatedGameState();
}

class _FlamesAnimatedGameState extends State<FlamesAnimatedGame>
    with TickerProviderStateMixin {
  final TextEditingController name1Controller = TextEditingController();
  final TextEditingController name2Controller = TextEditingController();

  String result = "";
  String emoji = "";

  late AnimationController scaleController;
  late AnimationController glowController;
  late Animation<double> scaleAnimation;
  late Animation<double> glowAnimation;

  @override
  void initState() {
    super.initState();

    scaleController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));

    scaleAnimation = Tween<double>(begin: 0.4, end: 1.4).animate(
      CurvedAnimation(parent: scaleController, curve: Curves.elasticOut),
    );

    glowController = AnimationController(
        vsync: this, duration: const Duration(seconds: 2))
      ..repeat(reverse: true);

    glowAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: glowController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    scaleController.dispose();
    glowController.dispose();
    super.dispose();
  }

  // ✅ FLAMES Logic
  String calculateFlames(String name1, String name2) {
    name1 = name1.toLowerCase().replaceAll(" ", "");
    name2 = name2.toLowerCase().replaceAll(" ", "");

    List<String> list1 = name1.split("");
    List<String> list2 = name2.split("");

    for (int i = 0; i < list1.length; i++) {
      for (int j = 0; j < list2.length; j++) {
        if (list1[i] == list2[j]) {
          list1.removeAt(i);
          list2.removeAt(j);
          i = -1;
          break;
        }
      }
    }

    int remaining = list1.length + list2.length;
    List<String> flames = [
      "Friends",
      "Lovers",
      "Affection",
      "Marriage",
      "Enemies",
      "Soulmates"
    ];

    int index = 0;
    while (flames.length > 1) {
      index = (index + remaining - 1) % flames.length;
      flames.removeAt(index);
    }

    return flames.first;
  }

  void onCalculate() {
    final name1 = name1Controller.text.trim();
    final name2 = name2Controller.text.trim();

    if (name1.isEmpty || name2.isEmpty) return;

    setState(() {
      result = calculateFlames(name1, name2);

      if (result == "Friends") {
        emoji = "🤝";
      } else if (result == "Lovers") emoji = "❤️";
      else if (result == "Affection") emoji = "🥰";
      else if (result == "Marriage") emoji = "💍";
      else if (result == "Enemies") emoji = "⚔️";
      else emoji = "💞";

      scaleController.forward(from: 0);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        color: Theme.of(context).scaffoldBackgroundColor,

        /// ✅ Makes content center vertically and take full screen
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 40),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  "FLAMES ❤️ Calculator",
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                Lottie.asset("assets/animations/E V E.json",
                    height: 160, fit: BoxFit.contain),

                const SizedBox(height: 20),

                _nameInput(name1Controller, "Your Name"),
                const SizedBox(height: 12),
                _nameInput(name2Controller, "Partner Name"),

                const SizedBox(height: 25),

                ScaleTransition(
                  scale: glowAnimation,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      elevation: 10,
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 35, vertical: 18),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: onCalculate,
                    child: const Text(
                      "CHECK RESULT",
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                if (result.isNotEmpty)
                  ScaleTransition(
                    scale: scaleAnimation,
                    child: Column(
                      children: [
                        Text(emoji, style: const TextStyle(fontSize: 70)),
                        Text(
                          result,
                          style: const TextStyle(
                            fontSize: 40,
                            fontWeight: FontWeight.bold,
                            color: Color.fromARGB(255, 207, 74, 74),
                          ),
                        ),
                      ],
                    ),
                  )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _nameInput(TextEditingController controller, String label) {
    return TextField(
      controller: controller,
      style: const TextStyle(fontSize: 18),
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
