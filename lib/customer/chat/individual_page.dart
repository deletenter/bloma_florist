import 'package:translator/translator.dart';
import 'package:bloma_florist/customer/chat/chat_model.dart';
import 'package:bloma_florist/customer/chat/merchant_reply.dart';
import 'package:bloma_florist/customer/chat/personal_chat.dart';
import 'package:bloma_florist/customer/chat/merchant_reply2.dart';
import 'package:bloma_florist/customer/chat/personal_chat2.dart';
import 'package:bloma_florist/constants.dart';
import 'package:flutter/material.dart';

class individualChat extends StatefulWidget {
  final ChatModel chatModel;

  const individualChat({super.key, required this.chatModel});

  @override
  State<individualChat> createState() => _individualChatState();
}

class _individualChatState extends State<individualChat> {
  final GoogleTranslator _translator = GoogleTranslator();

  // Store translation per messageId
  final Map<String, String> _translatedById = {};
  final Map<String, bool> _loadingById = {};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPrimaryLightColor,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            CircleAvatar(radius: 22, backgroundImage: widget.chatModel.icon),
            const SizedBox(width: 10),
            Text(
              widget.chatModel.name,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 100),
            children: [
              _messageWithTranslate(
                messageId: "m1",
                originalText: "Hi, I want to order this bouquet.",
                bubble: const PersonalChat(),
              ),
              _messageWithTranslate(
                messageId: "m2",
                originalText: "Sure, which bouquet are you interested in?",
                bubble: const MerchantReply(),
              ),
              _messageWithTranslate(
                messageId: "m3",
                originalText: "Can it be delivered tomorrow morning?",
                bubble: const PersonalChat2(),
              ),
              _messageWithTranslate(
                messageId: "m4",
                originalText: "Yes, delivery is available tomorrow.",
                bubble: const MerchantReply2(),
              ),
            ],
          ),
          _messageInput(),
        ],
      ),
    );
  }

  // =========================
  // Wrap bubble + translation underneath
  // =========================
  Widget _messageWithTranslate({
    required String messageId,
    required String originalText,
    required Widget bubble,
  }) {
    final isLoading = _loadingById[messageId] == true;
    final translated = _translatedById[messageId];

    return GestureDetector(
      onLongPress: () => _showTranslateOption(messageId, originalText),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          bubble,

          // show loading under message
          if (isLoading)
            const Padding(
              padding: EdgeInsets.only(left: 12, top: 6, bottom: 10),
              child: Row(
                children: [
                  SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 8),
                  Text("Translating...", style: TextStyle(fontSize: 12)),
                ],
              ),
            ),

          // show translation under message
          if (!isLoading && translated != null && translated.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 12, top: 6, bottom: 10),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.75),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  translated,
                  style: const TextStyle(
                    fontSize: 13,
                    fontStyle: FontStyle.italic,
                    color: Colors.black87,
                  ),
                ),
              ),
            ),

          if (!isLoading && (translated == null || translated.isEmpty))
            const SizedBox(height: 10),
        ],
      ),
    );
  }

  // =========================
  // Bottom sheet option
  // =========================
  void _showTranslateOption(String messageId, String originalText) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.translate),
              title: const Text("Translate to Malay"),
              onTap: () async {
                Navigator.pop(context);
                await _translateAndShow(messageId, originalText);
              },
            ),
            if (_translatedById.containsKey(messageId))
              ListTile(
                leading: const Icon(Icons.delete_outline),
                title: const Text("Remove translation"),
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _translatedById.remove(messageId));
                },
              ),
          ],
        ),
      ),
    );
  }

  // =========================
  // Translate and store under message
  // =========================
  Future<void> _translateAndShow(String messageId, String text) async {
    setState(() => _loadingById[messageId] = true);

    try {
      final result = await _translator.translate(text, from: 'auto', to: 'ms');

      if (!mounted) return;
      setState(() {
        _translatedById[messageId] = result.text.trim();
        _loadingById[messageId] = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loadingById[messageId] = false);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Translate failed: $e")));
    }
  }

  // =========================
  // Input bar (unchanged)
  // =========================
  Widget _messageInput() {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Card(
        margin: const EdgeInsets.all(8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        child: TextFormField(
          maxLines: 3,
          minLines: 1,
          decoration: InputDecoration(
            hintText: "Type a message...",
            border: InputBorder.none,
            prefixIcon: IconButton(
              icon: const Icon(Icons.add),
              onPressed: () {},
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
          ),
        ),
      ),
    );
  }
}
