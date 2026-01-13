import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart'; // Add Google Fonts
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

  // Theme Constants
  final Color brandColor = const Color(0xFF4A344D);
  final Color bgColor = const Color(0xFFFDFBF7);

  @override
  void initState() {
    super.initState();
    _loadMockMessages();
  }

  void _loadMockMessages() {
    if (widget.customerName == "Bob") {
      _messages = [
        Message(text: "Helo, adakah kedai anda buka hari ini?", isMe: false),
        Message(text: "Ya, kami buka sehingga pukul 6 petang.", isMe: true),
        Message(text: "Bila order saya akan sampai?", isMe: false),
      ];
    }
    else if (widget.customerName == "David") {
      _messages = [
        Message(text: "Ni hao, wo xiang wen...", isMe: false),
        Message(text: "Hi David, how can I help?", isMe: true),
        Message(text: "Zhe ge hua duo shao qian?", isMe: false),
      ];
    }
    else if (widget.customerName == "Alice") {
      _messages = [
        Message(text: "Hola, ¡me encantan tus ramos! ¿Podrías ver más fotos?", isMe: false),
        Message(text: "Thank you! What flowers do you prefer?", isMe: true),
        Message(text: "El de girasol. ¿Puedes entregarlo mañana?", isMe: false),
        Message(text: "Sure thing!", isMe: true),
      ];
    }
    else if (widget.customerName == "Catherine") {
      _messages = [
        Message(text: "Hi, I just placed an order for the Rose Box.", isMe: false),
        Message(text: "Hello Catherine! Yes, we received it.", isMe: true),
        Message(text: "Is it out for delivery yet?", isMe: false),
        Message(text: "Yes, the rider just picked it up.", isMe: true),
        Message(text: "Thanks for the quick delivery!", isMe: false),
      ];
    }
    else {
      _messages = [
        Message(text: "Hi! Is this item available?", isMe: false),
      ];
    }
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
      backgroundColor: bgColor, // THEMED BACKGROUND
      appBar: AppBar(
        title: Text(widget.customerName,
            style: GoogleFonts.playfairDisplay(color: brandColor, fontWeight: FontWeight.bold)
        ),
        backgroundColor: bgColor,
        iconTheme: IconThemeData(color: brandColor),
        elevation: 0,
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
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
      color: Colors.white, // Input area remains white for contrast
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                style: GoogleFonts.lato(),
                decoration: InputDecoration(
                  hintText: "Type a message...",
                  hintStyle: GoogleFonts.lato(color: Colors.grey),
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
              backgroundColor: brandColor,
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
    const Color brandColor = Color(0xFF4A344D);

    return Align(
      alignment: widget.isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.all(15),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        decoration: BoxDecoration(
            color: widget.isMe ? brandColor : Colors.white, // Purple for me, White for them
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(20),
              topRight: const Radius.circular(20),
              bottomLeft: widget.isMe ? const Radius.circular(20) : const Radius.circular(5),
              bottomRight: widget.isMe ? const Radius.circular(5) : const Radius.circular(20),
            ),
            boxShadow: [
              if (!widget.isMe)
                BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 5, offset: const Offset(0, 2))
            ]
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.message,
              style: GoogleFonts.lato(
                color: widget.isMe ? Colors.white : const Color(0xFF4A344D),
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),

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
                    Text("Translated:",
                        style: GoogleFonts.lato(fontSize: 10, fontWeight: FontWeight.bold, color: widget.isMe ? Colors.white70 : Colors.grey)
                    ),
                    Text(
                      _translatedText!,
                      style: GoogleFonts.lato(fontStyle: FontStyle.italic, color: widget.isMe ? Colors.white : Colors.black87, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ],

            if (!widget.isMe && _translatedText == null && !_isTranslating) ...[
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _translate,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.g_translate, size: 14, color: Colors.blue[700]),
                    const SizedBox(width: 4),
                    Text("Translate to English", style: GoogleFonts.lato(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.blue[700])),
                  ],
                ),
              ),
            ],

            if (_isTranslating)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: SizedBox(width: 12, height: 12, child: CircularProgressIndicator(strokeWidth: 2)),
              ),
          ],
        ),
      ),
    );
  }
}