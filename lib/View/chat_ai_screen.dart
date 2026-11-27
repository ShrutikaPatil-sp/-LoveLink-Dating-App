import 'package:flutter/material.dart';
import 'package:loginpagefordatingapp/Widgets/animated_typing.dart';
import 'package:loginpagefordatingapp/Widgets/chat_bubble.dart';
import '../services/ai_service.dart';

class ChatAIScreen extends StatefulWidget {
  const ChatAIScreen({super.key});

  @override
  State<ChatAIScreen> createState() => _ChatAIScreenState();
}

class _ChatAIScreenState extends State<ChatAIScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, dynamic>> _messages = [];
  bool _isTyping = false;

  void _sendMessage() async {
    final userMsg = _controller.text.trim();
    if (userMsg.isEmpty) return;

    setState(() {
      _messages.add({"text": userMsg, "isUser": true});
      _controller.clear();
      _isTyping = true;
    });

    final aiResponse = await AIService.askGemini(userMsg);

    setState(() {
      _isTyping = false;
      _messages.add({"text": aiResponse, "isUser": false});
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Dating Assistant 💕'),
        backgroundColor: Colors.pinkAccent,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: _messages.length,
              itemBuilder: (ctx, i) => ChatBubble(
                text: _messages[i]['text'],
                isUser: _messages[i]['isUser'],
              ),
            ),
          ),
          if (_isTyping) const AnimatedTyping(),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Type a message...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _sendMessage,
                  icon: const Icon(Icons.send, color: Colors.pinkAccent),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}
