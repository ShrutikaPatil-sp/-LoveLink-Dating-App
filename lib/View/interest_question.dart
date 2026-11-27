import 'package:flutter/material.dart';
import 'package:loginpagefordatingapp/View/about_you_screen.dart';
import '../services/firestore_service.dart';

class QuestionScreen extends StatefulWidget {
  const QuestionScreen({super.key});

  @override
  State<QuestionScreen> createState() => _QuestionScreenState();
}

class _QuestionScreenState extends State<QuestionScreen>
    with SingleTickerProviderStateMixin {
  final List<Map<String, dynamic>> _questions = [
    {
      "question": "What kind of movie do you like to watch?",
      "options": ["Anime", "Comedy", "Rom-com", "Horror", "Fiction"],
    },
    {
      "question": "Which type of music do you enjoy?",
      "options": ["Pop", "Rock", "Jazz", "Classical", "Hip-Hop"],
    },
    {
      "question": "What’s your favorite sport?",
      "options": ["Football", "Cricket", "Tennis", "Basketball", "Badminton"],
    },
    {
      "question": "Which cuisine do you prefer?",
      "options": ["Italian", "Chinese", "Indian", "Mexican", "Thai"],
    },
    {
      "question": "Which activities do you enjoy?",
      "options": ["Reading", "Traveling", "Gaming", "Cooking", "Gym"],
    },
  ];

  int _currentIndex = 0;
  late List<bool> _selected;
  Map<String, dynamic> answers = {};

  Color seedColor = Color(0xFF89F7FE);
  bool isDark = false;

  void updateTheme(Color color) => setState(() => seedColor = color);
  void toggleDarkMode(bool value) => setState(() => isDark = value);

  @override
  void initState() {
    super.initState();
    _selected = List<bool>.filled(_questions[0]["options"].length, false);
  }

  Future<void> _next() async {
    final q = _questions[_currentIndex]["question"];
    final selectedOptions = <String>[];
    for (int i = 0; i < _selected.length; i++) {
      if (_selected[i]) {
        selectedOptions.add(_questions[_currentIndex]["options"][i]);
      }
    }
    answers[q] = selectedOptions;

    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selected = List<bool>.filled(
          _questions[_currentIndex]["options"].length,
          false,
        );
      });
    } else {
      await FirestoreService().saveInterests(answers);
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => AboutYouScreen()
        ),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final current = _questions[_currentIndex];

    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFE3F2FD),
              Color(0xFFFFFFFF),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // App bar (custom love theme)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Icon(Icons.favorite, color: Color(0xFF007BFF), size: 30),
                    Text(
                      "MatchMate 💙",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue.shade800,
                      ),
                    ),
                    const Icon(Icons.favorite_border, color: Color(0xFF007BFF), size: 28),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              // Progress bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 30),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(30),
                  child: LinearProgressIndicator(
                    value: (_currentIndex + 1) / _questions.length,
                    color: Colors.blueAccent,
                    backgroundColor: Colors.blue.shade100,
                    minHeight: 8,
                  ),
                ),
              ),

              const SizedBox(height: 40),

              // Question Text
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  current["question"],
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1565C0),
                    height: 1.4,
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // Options as romantic cards
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.center,
                    children: List.generate(current["options"].length, (index) {
                      final isSelected = _selected[index];
                      return GestureDetector(
                        onTap: () => setState(() {
                          _selected[index] = !_selected[index];
                        }),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 14),
                          decoration: BoxDecoration(
                            gradient: isSelected
                                ? const LinearGradient(
                                    colors: [Color(0xFF66A6FF), Color(0xFF007BFF)],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  )
                                : const LinearGradient(
                                    colors: [Colors.white, Color(0xFFF5F9FF)],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black12.withOpacity(0.08),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                            border: Border.all(
                              color: isSelected
                                  ? Colors.transparent
                                  : Colors.blue.shade100,
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (isSelected)
                                const Icon(Icons.favorite, color: Colors.white, size: 18),
                              if (isSelected) const SizedBox(width: 6),
                              Text(
                                current["options"][index],
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected
                                      ? Colors.white
                                      : Colors.blueGrey.shade700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),

              // Next button
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: ElevatedButton.icon(
                  onPressed: _next,
                  icon: const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 18),
                  label: Text(
                    _currentIndex == _questions.length - 1
                        ? "Finish ❤️"
                        : "Next",
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF007BFF),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 60, vertical: 14),
                    elevation: 6,
                    shadowColor: Colors.blueAccent.withOpacity(0.3),
                  ),
                ),
              ),

              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}
