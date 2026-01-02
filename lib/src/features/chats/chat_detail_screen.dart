import 'package:flutter/material.dart';
import 'package:bloma_florist/src/data/message_model.dart';

class ChatDetailScreen extends StatefulWidget {
  final String customerName;
  // We pass the name here so we know WHICH chat to load
  const ChatDetailScreen({super.key, required this.customerName});

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  final TextEditingController _controller = TextEditingController();
  List<Message> _messages = []; // Empty at first

  @override
  void initState() {
    super.initState();
    _loadMockMessages();
  }

  // LOGIC: Load different conversations based on the Customer Name
  void _loadMockMessages() {
    if (widget.customerName == "Bob") {
      // Bob speaks Malay (Matches your 'BM' tag)
      _messages = [
        Message(text: "Helo, adakah kedai anda buka hari ini?", isMe: false), // "Hello, is your shop open?"
        Message(text: "Ya, kami buka sehingga pukul 6 petang.", isMe: true),
        Message(text: "Bila order saya akan sampai?", isMe: false), // "When will my order arrive?"
      ];
    } else if (widget.customerName == "David") {
      // David speaks Chinese (Matches your 'CN' tag)
      _messages = [
        Message(text: "Ni hao, wo xiang wen...", isMe: false), // "Hello, I want to ask..."
        Message(text: "Hi David, how can I help?", isMe: true),
        Message(text: "Zhe ge hua duo shao qian?", isMe: false), // "How much is this flower?"
      ];
    } else {
      // Default (Alice, Catherine) speak English
      _messages = [
        Message(text: "Hi, I love your bouquets!", isMe: false),
        Message(text: "Thank you! Which one did you like?", isMe: true),
        Message(text: "The Sunflower one. Can you deliver by 5 PM?", isMe: false),
      ];
    }
  }

// SAFE MOCK AI (Use this if Google API fails)
  void _translateMessage(int index) async {
    final msg = _messages[index];

    // Toggle OFF
    if (msg.isTranslated) {
      setState(() => msg.isTranslated = false);
      return;
    }

    // Toggle ON with Smart Logic
    setState(() {
      // Simulate "Loading" time
      msg.isTranslated = true;

      // Malay (Bob)
      if (msg.text.contains("buka hari ini")) {
        msg.translatedText = "Hello, is your shop open today?";
      } else if (msg.text.contains("pukul 6")) {
        msg.translatedText = "Yes, we are open until 6 PM.";
      } else if (msg.text.contains("sampai")) {
        msg.translatedText = "When will my order arrive?";
      }
      // Chinese (David)
      else if (msg.text.contains("Ni hao")) {
        msg.translatedText = "Hello, I would like to ask...";
      } else if (msg.text.contains("duo shao qian")) {
        msg.translatedText = "How much is this flower?";
      }
      // Fallback
      else {
        msg.translatedText = "Translation unavailable.";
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
        backgroundColor: Colors.pink[50],
        iconTheme: const IconThemeData(color: Color(0xFF4A344D)),
        elevation: 1,
      ),
      body: Column(
        children: [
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
          _buildInputArea(),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(Message msg, int index) {
    // Show Translated Text OR Original Text
    final displayText = msg.isTranslated ? (msg.translatedText ?? "") : msg.text;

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
                // Add italics if it is a translation
                fontStyle: msg.isTranslated ? FontStyle.italic : FontStyle.normal,
              ),
            ),

            // TRANSLATE BUTTON (Only for received messages)
            if (!msg.isMe) ...[
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () => _translateMessage(index),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                          Icons.g_translate,
                          size: 14,
                          color: msg.isTranslated ? Colors.pink : Colors.grey[700]
                      ),
                      const SizedBox(width: 4),
                      Text(
                        // Dynamic Label based on state
                        msg.isTranslated ? "Show Original" : "Translate to English (AI)",
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: msg.isTranslated ? Colors.pink : Colors.grey[700],
                        ),
                      ),
                    ],
                  ),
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