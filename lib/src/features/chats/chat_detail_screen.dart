import 'package:flutter/material.dart';
import '/src/data/message_model.dart';

class ChatDetailScreen extends StatefulWidget {
  final String customerName;
  const ChatDetailScreen({super.key, required this.customerName});

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  final TextEditingController _controller = TextEditingController();

  // MOCK DATA: Simulating a conversation
  final List<Message> _messages = [
    Message(text: "Hi, I love your bouquets!", isMe: false, originalLanguage: 'en'),
    Message(text: "Thank you! Which one did you like?", isMe: true),
    Message(text: "The Sunflower one. Can you deliver by 5 PM?", isMe: false, originalLanguage: 'en'),
  ];

  // MOCK AI SERVICE: This simulates what the API would do
  void _translateMessage(int index) {
    setState(() {
      final msg = _messages[index];

      if (msg.isTranslated) {
        // Toggle back to original
        msg.isTranslated = false;
      } else {
        // Toggle to "Translated" (Simulating AI response)
        msg.translatedText = "Hai, saya suka gubahan bunga awak! Boleh hantar sebelum pukul 5?"; // Hardcoded for demo
        msg.isTranslated = true;
      }
    });
  }

  void _sendMessage() {
    if (_controller.text.isEmpty) return;
    setState(() {
      _messages.add(Message(text: _controller.text, isMe: true));
      _controller.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(widget.customerName, style: const TextStyle(color: Colors.black)),
        backgroundColor: Colors.pink[50], // Matching your theme
        iconTheme: const IconThemeData(color: Color(0xFF4A344D)),
        elevation: 1,
      ),
      body: Column(
        children: [
          // CHAT LIST
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                return _buildMessageBubble(msg, index);
              },
            ),
          ),

          // INPUT AREA
          _buildInputArea(),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(Message msg, int index) {
    // If translated, show translated text. Otherwise show original.
    final displayText = msg.isTranslated ? (msg.translatedText ?? msg.text) : msg.text;

    return Align(
      alignment: msg.isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.all(15),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        decoration: BoxDecoration(
          color: msg.isMe ? const Color(0xFF4A344D) : Colors.pink[50],
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              displayText,
              style: TextStyle(
                color: msg.isMe ? Colors.white : Colors.black87,
                fontSize: 15,
              ),
            ),

            // THE AI TRANSLATION BUTTON (Only for received messages)
            if (!msg.isMe) ...[
              const SizedBox(height: 5),
              GestureDetector(
                onTap: () => _translateMessage(index),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.g_translate,
                      size: 14,
                      color: msg.isTranslated ? Colors.pink : Colors.grey
                    ),
                    const SizedBox(width: 4),
                    Text(
                      msg.isTranslated ? "Show Original" : "Translate with AI",
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: msg.isTranslated ? Colors.pink : Colors.grey,
                      ),
                    ),
                  ],
                ),
              )
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: Colors.white,
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                decoration: InputDecoration(
                  hintText: "Type a message...",
                  filled: true,
                  fillColor: Colors.grey[100],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                ),
              ),
            ),
            const SizedBox(width: 10),
            CircleAvatar(
              backgroundColor: const Color(0xFF4A344D),
              child: IconButton(
                icon: const Icon(Icons.send, color: Colors.white, size: 20),
                onPressed: _sendMessage,
              ),
            ),
          ],
        ),
      ),
    );
  }
}