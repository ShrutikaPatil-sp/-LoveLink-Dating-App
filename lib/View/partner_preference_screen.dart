import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:loginpagefordatingapp/Widgets/bottomsheet.dart';
import '../main.dart';
import '../services/firestore_service.dart';

class PartnerPreferenceScreen extends StatefulWidget {
  const PartnerPreferenceScreen({super.key});

  @override
  State<PartnerPreferenceScreen> createState() =>
      _PartnerPreferenceScreenState();
}

class _PartnerPreferenceScreenState extends State<PartnerPreferenceScreen> {
  final List<Map<String, dynamic>> _questions = [
    {
      "question": "What type of relationship are you looking for?",
      "options": [
        "Casual",
        "Long-term",
        "Marriage",
        "Friendship",
      ],
    },
    {
      "question": "Preferred age range?",
      "options": [
        "18–25",
        "26–35",
        "36–45",
        "46+",
      ],
    },
    {
      "question": "How important is physical fitness to you?",
      "options": [
        "Very important",
        "Somewhat important",
        "Not important",
      ],
    },
    {
      "question": "Would you date someone who smokes?",
      "options": [
        "Yes",
        "Maybe",
        "No",
      ],
    },
    {
      "question": "Would you relocate for love?",
      "options": [
        "Yes, anywhere!",
        "Maybe for the right person",
        "Prefer not to",
      ],
    },
  ];

  int _currentIndex = 0;
  late List<bool> _selected;
  Map<String, dynamic> answers = {};

  @override
  void initState() {
    super.initState();
    _selected = List<bool>.filled(_questions[0]["options"].length, false);
  }

  Future<void> _next() async {
    final q = _questions[_currentIndex]["question"];
    final selectedIndex = _selected.indexWhere((v) => v == true);
    if (selectedIndex == -1) return;

    final selected = _questions[_currentIndex]["options"][selectedIndex];
    answers[q] = selected;

    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selected =
            List<bool>.filled(_questions[_currentIndex]["options"].length, false);
      });
    } else {
      await FirestoreService().savePartnerPreferences(answers);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text("Your preferences have been saved! 💕"),
        backgroundColor: Color(0xFF007BFF),
      ));

     Navigator.pushAndRemoveUntil(
  context,
  MaterialPageRoute(
    builder: (navContext) {
      return BottomNavigator(
        seedColor: const Color(0xFF89F7FE),
        isDark: false,
        onThemeChange: (color) =>
            MyApp.setThemeColor(navContext, color),
        onModeChange: (mode) {},
        likedProfiles: const [],
        currentUserId:
            FirebaseAuth.instance.currentUser?.uid ?? '',
      );
    },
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
            colors: [Colors.white, Color(0xFFE3F2FD)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.favorite, color:  Color(0xFF1565C0), size: 30),
                  SizedBox(width: 8),
                  Text(
                    "Your Partner Preferences 💖",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1565C0),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Progress bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 30),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(30),
                  child: LinearProgressIndicator(
                    value: (_currentIndex + 1) / _questions.length,
                    color:  Color(0xFF1565C0),
                    backgroundColor: Colors.pink.shade50,
                    minHeight: 8,
                  ),
                ),
              ),
              const SizedBox(height: 40),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  current["question"],
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1565C0),
                  ),
                ),
              ),
              const SizedBox(height: 30),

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
                          _selected =
                              List<bool>.filled(_selected.length, false);
                          _selected[index] = true;
                        }),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 14),
                          decoration: BoxDecoration(
                            gradient: isSelected
                                ? const LinearGradient(
                                    colors: [Color(0xFF66A6FF), Color(0xFF007BFF)])
                                : const LinearGradient(
                                    colors: [Colors.white, Color(0xFFF5F9FF)]),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: isSelected
                                  ? Colors.transparent
                                  : Colors.pink.shade100,
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black12.withOpacity(0.08),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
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
                              if (isSelected) ...[
                                const SizedBox(width: 8),
                                const Icon(Icons.favorite,
                                    color: Colors.white, size: 18),
                              ]
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: ElevatedButton.icon(
                  onPressed: _next,
                  icon: const Icon(Icons.arrow_forward_ios, color: Colors.white),
                  label: Text(
                    _currentIndex == _questions.length - 1
                        ? "Finish 💕"
                        : "Next",
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor:  const Color(0xFF007BFF),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 60, vertical: 14),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
