class Message {
  final String text;
  final bool isMe; // true if Merchant sent it, false if Customer sent it
  final String originalLanguage;

  // AI Integration Fields
  String? translatedText;
  bool isTranslated;

  Message({
    required this.text,
    required this.isMe,
    this.originalLanguage = 'en',
    this.translatedText,
    this.isTranslated = false,
  });
}