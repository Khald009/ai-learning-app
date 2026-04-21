import 'package:flutter_riverpod/flutter_riverpod.dart';

final aiServiceProvider = Provider<AIService>((ref) {
  return AIService();
});

class AIService {
  Future<List<String>> generateQuiz(String content) async {
    // Mock implementation — will be replaced with Gemini API call in quiz milestone
    await Future.delayed(const Duration(seconds: 1));
    return [
      "What is the main topic of the text?",
      "Can you summarize the key points?",
      "What are the implications of this learning?",
    ];
  }

  Future<String> extractKeySentences(String content) async {
    // Mock implementation
    await Future.delayed(const Duration(seconds: 1));
    return "This is a key sentence extracted by AI.";
  }
}
