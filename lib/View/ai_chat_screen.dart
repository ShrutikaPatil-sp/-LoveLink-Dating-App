
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:loginpagefordatingapp/services/ai_chat_service.dart';

class AIChatScreen extends StatefulWidget {
  const AIChatScreen({super.key});

  @override
  State<AIChatScreen> createState() => _AIChatScreenState();
}

class _AIChatScreenState extends State<AIChatScreen>
    with SingleTickerProviderStateMixin {

  final AIChatService _aiService = AIChatService();
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  late stt.SpeechToText _speechToText;
  late AnimationController _pulseController;

  bool _isListening = false;
  bool _isProcessing = false;
  bool _speechAvailable = false;
  bool _hasSubmitted = false;

  String _userText = "Tap the microphone to speak...";
  String _aiText =
      "Hi! I am FlirtMate, your loyal dating companion.";

  String _userGender = "unknown";

  String _recognizedText = "";

  @override
  void initState() {
    super.initState();

    _speechToText = stt.SpeechToText();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    );

    _loadUserGender();
  }

  @override
  void dispose() {
    _speechToText.stop();
    _aiService.stopSpeaking();
    _pulseController.dispose();
    super.dispose();
  }

  // LOAD USER GENDER FROM FIREBASE

  Future<void> _loadUserGender() async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) return;

      final doc = await _db
          .collection("users")
          .doc(user.uid)
          .get();

      if (!mounted) return;

      if (doc.exists) {
        final data = doc.data();

        setState(() {
          _userGender = data?["gender"]?.toString() ?? "unknown";
        });
      }
    } catch (e) {
      debugPrint("Gender loading error: $e");
    }
  }

  // START OR STOP MICROPHONE

  Future<void> _toggleListening() async {
    if (_isProcessing) return;

    await _aiService.stopSpeaking();

    if (_isListening) {
      await _stopListening();
    } else {
      await _startListening();
    }
  }

  // START LISTENING

  Future<void> _startListening() async {
    try {
      _recognizedText = "";
      _hasSubmitted = false;

      if (mounted) {
        setState(() {
          _isListening = true;
          _userText = "Listening...";
          _aiText = "I'm listening...";
        });

        _pulseController.repeat(reverse: true);
      }

      _speechAvailable = await _speechToText.initialize(
        onStatus: (status) {
          debugPrint("Speech Status: $status");

          if (status == "done" || status == "notListening") {
            if (mounted) {
              setState(() {
                _isListening = false;
              });
              _pulseController.stop();
              _pulseController.reset();
            }

            // Automatically process speech after listening ends.
            _submitRecognizedText();
          }
        },
        onError: (error) {
          debugPrint("Speech Recognition Error: $error");

          if (!mounted) return;

          setState(() {
            _isListening = false;
            _aiText = "Microphone error. Please try again.";
          });

          _pulseController.stop();
          _pulseController.reset();
        },
      );

      if (!_speechAvailable) {
        if (!mounted) return;

        setState(() {
          _isListening = false;
          _aiText =
              "Speech recognition is unavailable. Check microphone permission.";
        });

        _pulseController.stop();
        return;
      }

      await _speechToText.listen(
        onResult: (result) {
          if (!mounted) return;

          _recognizedText = result.recognizedWords;

          setState(() {
            _userText = _recognizedText;
          });

          debugPrint("Recognized Text: $_recognizedText");
        },
      );

    } catch (e) {
      debugPrint("Start Listening Error: $e");

      if (!mounted) return;

      setState(() {
        _isListening = false;
        _aiText = "Unable to start microphone. Please try again.";
      });

      _pulseController.stop();
      _pulseController.reset();
    }
  }

  // STOP LISTENING

  Future<void> _stopListening() async {
    try {
      await _speechToText.stop();

      if (!mounted) return;

      setState(() {
        _isListening = false;
      });

      _pulseController.stop();
      _pulseController.reset();

      _submitRecognizedText();

    } catch (e) {
      debugPrint("Stop Listening Error: $e");
    }
  }

  // SEND RECOGNIZED TEXT TO AI

  Future<void> _submitRecognizedText() async {
    if (_hasSubmitted || _isProcessing) return;

    final message = _recognizedText.trim();

    if (message.isEmpty) {
      if (!mounted) return;

      setState(() {
        _aiText = "I couldn't hear you. Please try again.";
        _userText = "Tap the microphone to speak...";
      });

      return;
    }

    _hasSubmitted = true;

    await _processTalk(message);
  }

  // PROCESS AI RESPONSE

  Future<void> _processTalk(String message) async {
    if (_isProcessing) return;

    if (!mounted) return;

    setState(() {
      _isProcessing = true;
      _aiText = "Thinking...";
    });

    try {
      debugPrint("Sending message to AI: $message");

      final aiReply = await _aiService.getAIResponse(
        [
          {
            "sender": "user",
            "text": message,
          }
        ],
        userGender: _userGender,
      );

      if (!mounted) return;

      setState(() {
        _aiText = aiReply;
        _isProcessing = false;
      });

      debugPrint("AI Response: $aiReply");

      // SPEAK AI RESPONSE

      await _aiService.speakOppositeGender(
        aiReply,
        _userGender,
      );

    } catch (e) {
      debugPrint("AI Service Error: $e");

      if (!mounted) return;

      setState(() {
        _aiText =
            "Sorry! The server is currently busy. Please try again.";
        _isProcessing = false;
      });

    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  // BUILD UI

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const BackButton(
          color: Colors.white,
        ),
        title: const Text(
          "FlirtMate AI",
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
      ),

      body: SafeArea(
        child: Column(
          children: [

            // AI RESPONSE

            Expanded(
              flex: 4,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                ),
                child: Center(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 400),
                    child: Text(
                      _aiText,
                      key: ValueKey(_aiText),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 27,
                        fontWeight: FontWeight.w300,
                        height: 1.4,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // USER SPEECH TEXT

            Expanded(
              flex: 2,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                  ),
                  child: Text(
                    _userText,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.6),
                      fontSize: 18,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ),
            ),

            // LOADING INDICATOR

            if (_isProcessing)
              const Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(
                  color: Colors.white,
                ),
              )
            else
              const SizedBox(height: 60),

            // MICROPHONE BUTTON

            Padding(
              padding: const EdgeInsets.only(bottom: 45),
              child: GestureDetector(
                onTap: _isProcessing
                    ? null
                    : _toggleListening,

                child: AnimatedBuilder(
                  animation: _pulseController,

                  builder: (context, child) {
                    final pulse = _pulseController.value;

                    return Container(
                      height: 105,
                      width: 105,

                      decoration: BoxDecoration(
                        shape: BoxShape.circle,

                        boxShadow: [
                          if (_isListening)
                            BoxShadow(
                              color: Theme.of(context)
                                  .colorScheme
                                  .primary
                                  .withOpacity(0.5 * pulse),
                              blurRadius: 35 * pulse,
                              spreadRadius: 12 * pulse,
                            ),

                          BoxShadow(
                            color: Theme.of(context)
                                .colorScheme
                                .primary
                                .withOpacity(0.3),
                            blurRadius: 15,
                            spreadRadius: 2,
                          ),
                        ],

                        gradient: LinearGradient(
                          colors: [
                            Theme.of(context).colorScheme.primary,
                            Theme.of(context).colorScheme.secondary,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),

                      child: Icon(
                        _isListening
                            ? Icons.stop
                            : Icons.mic,
                        color: Colors.white,
                        size: 45,
                      ),
                    );
                  },
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.only(bottom: 15),
              child: Text(
                _isListening
                    ? "Tap to stop speaking"
                    : _isProcessing
                        ? "FlirtMate is thinking..."
                        : "Tap microphone to talk",

                style: TextStyle(
                  color: Colors.white.withOpacity(0.5),
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
