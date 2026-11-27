import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/api_keys.dart';

class AIService {
  static const String baseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent';

  static Future<String> askGemini(String query) async {
    try {
      final url = Uri.parse('$baseUrl?key=${ApiKeys.GEMINI_API_KEY}');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "contents": [
            {
              "parts": [
                {"text": query}
              ]
            }
          ]
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['candidates']?[0]?['content']?['parts']?[0]?['text'] ??
            "Sorry, Gemini didn’t respond properly.";
      } else {
        return "Error ${response.statusCode}: ${response.body}";
      }
    } catch (e) {
      return "Error: $e";
    }
  }
}
