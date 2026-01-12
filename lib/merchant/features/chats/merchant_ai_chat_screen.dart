import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class AIChatScreen extends StatefulWidget {
  const AIChatScreen({super.key});

  @override
  State<AIChatScreen> createState() => _AIChatScreenState();
}

class _AIChatScreenState extends State<AIChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, String>> _messages = [];
  bool _isTyping = false;

  // WARNING: In a real production app, never store API keys here.
  // For a student project, this is acceptable.
  static const String _apiKey = "AIzaSyAppuAz8jH8p3O5J3C-1vS5cwjRr9MtIFg";

  Future<String> _sendToGemini(String userMessage) async {
    // 1. Define the Rules (System Prompt)
    const String systemInstruction =
        "You are a helpful assistant for a florist merchant. "
        "Keep your answers short, direct, and professional. "
        "Do not use fluff or excessive polite filler. "
        "Focus on marketing, sales, and inventory advice.";

    // 2. Combine Rules + User Question
    final String fullPrompt = "$systemInstruction\n\nUser Question: $userMessage";

    final url = Uri.parse(
      "https://generativelanguage.googleapis.com/v1beta/models/"
          "gemini-2.5-flash:generateContent?key=$_apiKey",
    );

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "contents": [
            {
              "parts": [{"text": fullPrompt}], // <--- Send the combined prompt
            },
          ],
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return (data["candidates"][0]["content"]["parts"][0]["text"] ?? "")
            .toString()
            .trim();
      } else {
        return "Error: AI is busy (Status ${response.statusCode}). Try again in a moment.";
      }
    } catch (e) {
      return "Error: Check internet connection.";
    }
  }

  Future<void> _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add({"sender": "user", "text": text});
      _isTyping = true;
    });

    _controller.clear();
    _scrollToBottom();

    // Call the API
    final reply = await _sendToGemini(text);

    if (!mounted) return;

    setState(() {
      _isTyping = false;
      _messages.add({"sender": "bot", "text": reply});
    });

    _scrollToBottom();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 250), () {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  // --- UI WIDGETS ---
  Widget _typingIndicator() {
    return Padding(
      padding: const EdgeInsets.only(left: 16, bottom: 8),
      child: Row(
        children: const [
          CircleAvatar(
            backgroundColor: Colors.grey,
            radius: 12,
            child: Icon(Icons.auto_awesome, size: 14, color: Colors.white),
          ),
          SizedBox(width: 10),
          Text("AI is typing", style: TextStyle(color: Colors.grey, fontSize: 12)),
          SizedBox(width: 4),
          AnimatedDots(),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // Match your clean look
      appBar: AppBar(
        title: Row(
          children: const [
            Icon(Icons.auto_awesome, color: Colors.white, size: 20),
            SizedBox(width: 10),
            Text("Merchant Assistant", style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        backgroundColor: const Color(0xFF4A344D), // Your Brand Color
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length + (_isTyping ? 1 : 0),
              itemBuilder: (context, index) {
                // Show typing indicator at the bottom
                if (_isTyping && index == _messages.length) {
                  return _typingIndicator();
                }

                final msg = _messages[index];
                final isUser = msg["sender"] == "user";

                return Align(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    constraints: const BoxConstraints(maxWidth: 280),
                    decoration: BoxDecoration(
                      // YOUR BRANDING: Purple for User, Grey for Bot
                      color: isUser ? const Color(0xFF4A344D) : Colors.grey[200],
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(16),
                        topRight: const Radius.circular(16),
                        bottomLeft: isUser ? const Radius.circular(16) : Radius.zero,
                        bottomRight: isUser ? Radius.zero : const Radius.circular(16),
                      ),
                    ),
                    child: Text(
                      msg["text"] ?? "",
                      style: TextStyle(
                        color: isUser ? Colors.white : Colors.black87,
                        fontSize: 15,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // Input Area
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, -5))
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    onSubmitted: (_) => _sendMessage(),
                    decoration: InputDecoration(
                      hintText: "Ask for marketing tips...",
                      filled: true,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                CircleAvatar(
                  backgroundColor: const Color(0xFF4A344D), // Brand Color
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.white, size: 20),
                    onPressed: _sendMessage,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// --- KEEPING HER ANIMATION LOGIC (IT'S GOOD) ---
class AnimatedDots extends StatefulWidget {
  const AnimatedDots({super.key});

  @override
  State<AnimatedDots> createState() => _AnimatedDotsState();
}

class _AnimatedDotsState extends State<AnimatedDots> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<int> _dotAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: const Duration(milliseconds: 1000), vsync: this)..repeat();
    _dotAnimation = IntTween(begin: 0, end: 3).animate(_controller);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _dotAnimation,
      builder: (context, child) {
        return Text("." * _dotAnimation.value, style: const TextStyle(fontSize: 18, color: Colors.grey));
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}