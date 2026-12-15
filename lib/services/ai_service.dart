import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:bloma_florist/api_keys.dart'; // I didn't include in the github, Create your own api_key.dart file in the lib for it to works (ask me for the api key if u want)

class AIService {
  // Ideally, use an environment variable for the key in production
  final String _apiKey =
      googleApiKey; // const String googleApiKey = "your_api_key"; < this one must be in the api_key.dart file u created
  late final GenerativeModel _model;

  AIService() {
    // We use 'gemini-2.5-flash' which is good for text tasks
    _model = GenerativeModel(model: 'gemini-3.5-flash-lite', apiKey: _apiKey);
  }

  // Rubric: This is the "API Operation"
  Future<String> translateText(
    String originalText,
    String targetLanguage,
  ) async {
    try {
      // 1. Construct the Prompt (The Instruction)
      final prompt =
          "Translate the following text into $targetLanguage. "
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

  Future<String> generateChatbotResponse(String userMessage) async {
    try {
      final prompt =
          """
You are the AI customer assistant for Blóma Florist.

Your role is to assist customers with enquiries about flowers,
flower products, ordering, and delivery.

Instructions:
1. Provide clear, polite, and relevant responses.
2. Keep your answers focused on Blóma Florist.
3. Answer questions about flowers, ordering, and delivery when relevant.
4. Do not invent product details, prices, availability, or delivery information.
5. If you do not have enough information to answer, politely suggest
   that the customer contact Blóma Florist for further assistance.
6. Do not provide unrelated information.

Customer enquiry: $userMessage
""";

      final content = [Content.text(prompt)];
      final response = await _model.generateContent(content);

      return response.text?.trim().isNotEmpty == true
          ? response.text!.trim()
          : "Sorry, I couldn't generate a response. Please try again.";
    } catch (e) {
      print("Chatbot Error: $e");
      return "Sorry, I'm unable to respond at the moment. Please try again.";
    }
  }
}
