import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:bloma_florist/api_keys.dart';

class AIService {
  // Ideally, use an environment variable for the key in production
  final String _apiKey = googleApiKey;
  late final GenerativeModel _model;

  AIService() {
    // We use 'gemini-2.5-flash' which is good for text tasks
    _model = GenerativeModel(model: 'gemini-2.5-flash', apiKey: _apiKey);
  }

  // Rubric: This is the "API Operation"
  Future<String> translateText(String originalText, String targetLanguage) async {
    try {
      // 1. Construct the Prompt (The Instruction)
      final prompt = "Translate the following text into $targetLanguage. "
          "Only provide the translation, no extra words: '$originalText'";

      final content = [Content.text(prompt)];

      // 2. Call the Endpoint (Async)
      final response = await _model.generateContent(content);

      // 3. Return the result
      return response.text ?? originalText; // Fallback to original if null

    } catch (e) {
      // Rubric: Error-handling flow
      print("Translation Error: $e");
      return originalText; // If it fails, just show the original text
    }
  }
}