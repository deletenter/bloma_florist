import 'package:flutter/material.dart';
import 'package:bloma_florist/data/message_model.dart';
import 'package:bloma_florist/services/ai_service.dart';

class ChatDetailScreen extends StatefulWidget {
  final String customerName;
  const ChatDetailScreen({super.key, required this.customerName});

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  final TextEditingController _controller = TextEditingController();
  List<Message> _messages = [];

  @override
  void initState() {
    super.initState();
    _loadMockMessages();
  }

// 1. Mock Data Loading
  void _loadMockMessages() {
    if (widget.customerName == "Bob") {
      // --- BOB (Malay Context) ---
      _messages = [
        Message(text: "Helo, adakah kedai anda buka hari ini?", isMe: false),
        Message(text: "Ya, kami buka sehingga pukul 6 petang.", isMe: true),
        Message(text: "Bila order saya akan sampai?", isMe: false),
      ];
    }
    else if (widget.customerName == "David") {
      // --- DAVID (Chinese Pinyin Context) ---
      _messages = [
        Message(text: "Ni hao, wo xiang wen...", isMe: false),
        Message(text: "Hi David, how can I help?", isMe: true),
        Message(text: "Zhe ge hua duo shao qian?", isMe: false),
      ];
    }
    else if (widget.customerName == "Alice") {
      // --- ALICE (Spanish Context) ---
      _messages = [
        Message(text: "Hola, ¡me encantan tus ramos! ¿Podrías ver más fotos?", isMe: false),
        Message(text: "Thank you! What flowers do you prefer?", isMe: true),
        Message(text: "El de girasol. ¿Puedes entregarlo mañana?", isMe: false),
        Message(text: "Sure thing!", isMe: true),
      ];
    }
    else if (widget.customerName == "Catherine") {
      // --- CATHERINE (English Delivery Context) ---
      _messages = [
        Message(text: "Hi, I just placed an order for the Rose Box.", isMe: false),
        Message(text: "Hello Catherine! Yes, we received it.", isMe: true),
        Message(text: "Is it out for delivery yet?", isMe: false),
        Message(text: "Yes, the rider just picked it up.", isMe: true),
        Message(text: "Thanks for the quick delivery!", isMe: false),
      ];
    }
    else {
      // --- DEFAULT / NEW USERS ---
      _messages = [
        Message(text: "Hi! Is this item available?", isMe: false),
      ];
    }
  }

  // 2. Send Message Logic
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
                // Use the dedicated Widget that handles Real AI translation
                return ChatBubble(
                  message: msg.text,
                  isMe: msg.isMe,
                );
              },
            ),
          ),
          _buildInputArea(),
        ],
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

// ---------------------------------------------------------------------------
// SEPARATE WIDGET: Handles AI Translation Logic internally
// ---------------------------------------------------------------------------

class ChatBubble extends StatefulWidget {
  final String message;
  final bool isMe;

  const ChatBubble({super.key, required this.message, required this.isMe});

  @override
  State<ChatBubble> createState() => _ChatBubbleState();
}

class _ChatBubbleState extends State<ChatBubble> {
  final AIService _aiService = AIService();
  String? _translatedText;
  bool _isTranslating = false;

  void _translate() async {
    setState(() => _isTranslating = true);

    // CALL REAL AI SERVICE
    String result = await _aiService.translateText(widget.message, "English");

    if (mounted) {
      setState(() {
        _translatedText = result;
        _isTranslating = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: widget.isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.all(15),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        decoration: BoxDecoration(
          color: widget.isMe ? const Color(0xFF4A344D) : Colors.pink[50],
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Original Message
            Text(
              widget.message,
              style: TextStyle(
                color: widget.isMe ? Colors.white : Colors.black87,
                fontSize: 15,
              ),
            ),

            // 2. Translation Result (Appears after AI finishes)
            if (_translatedText != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(widget.isMe ? 0.2 : 0.5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Translated:",
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: widget.isMe ? Colors.white70 : Colors.black54,
                      ),
                    ),
                    Text(
                      _translatedText!,
                      style: TextStyle(
                        fontStyle: FontStyle.italic,
                        color: widget.isMe ? Colors.white : Colors.black87,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // 3. Translate Button (Only for incoming messages)
            if (!widget.isMe && _translatedText == null && !_isTranslating) ...[
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _translate,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.g_translate, size: 14, color: Colors.blue[700]),
                    const SizedBox(width: 4),
                    Text(
                      "Translate to English",
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue[700],
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // 4. Loading Indicator
            if (_isTranslating)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: SizedBox(
                  width: 12, height: 12,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
          ],
        ),
      ),
    );
  }
}