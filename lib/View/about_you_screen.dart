import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import 'partner_preference_screen.dart';

class AboutYouScreen extends StatefulWidget {
  const AboutYouScreen({super.key});

  @override
  State<AboutYouScreen> createState() => _AboutYouScreenState();
}

class _AboutYouScreenState extends State<AboutYouScreen> {
  final List<Map<String, dynamic>> _questions = [
    {
      "question": "Are you a morning person or night owl?",
      "options": ["Morning", "Night", "Depends on mood"],
    },
    {
      "question": "Do you drink?",
      "options": ["Never", "Occasionally", "Socially", "Regularly"],
    },
    {
      "question": "Do you smoke?",
      "options": ["No", "Sometimes", "Yes"],
    },
    {
      "question": "What’s your ideal weekend plan?",
      "options": [
        "Chilling at home",
        "Exploring new places",
        "Partying with friends",
        "Reading or gaming"
      ],
    },
    {
      "question": "How do you describe yourself?",
      "options": ["Introvert", "Extrovert", "Ambivert"],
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
    final selectedIndex = _selected.indexWhere((v) => v == true);
    if (selectedIndex == -1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select an option to continue")),
      );
      return;
    }

    final q = _questions[_currentIndex]["question"];
    final selected = _questions[_currentIndex]["options"][selectedIndex];
    answers[q] = selected;

    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selected = List<bool>.filled(
          _questions[_currentIndex]["options"].length,
          false,
        );
      });
    } else {
      await FirestoreService().saveAboutYourself(answers);
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const PartnerPreferenceScreen()),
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
            colors: [Color(0xFFE3F2FD), Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Icon(Icons.person_pin, color: Color(0xFF007BFF), size: 30),
                    Text(
                      "Tell us more 💬",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1565C0),
                      ),
                    ),
                    Icon(Icons.favorite, color: Color(0xFF007BFF), size: 28),
                  ],
                ),
              ),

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
                          _selected = List<bool>.filled(_selected.length, false);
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
                          child: Text(
                            current["options"][index],
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? Colors.white
                                  : Colors.blueGrey.shade700,
                            ),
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
                        ? "Next ❤️"
                        : "Continue",
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF007BFF),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 60, vertical: 14),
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
