import 'dart:convert';

import 'package:bloma_florist/customer/chat/chat_model.dart';
import 'package:bloma_florist/customer/chat/merchant_reply.dart';
import 'package:bloma_florist/customer/chat/personal_chat.dart';
import 'package:bloma_florist/customer/chat/merchant_reply2.dart';
import 'package:bloma_florist/customer/chat/personal_chat2.dart';
import 'package:bloma_florist/constants.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class individualChat extends StatefulWidget {
  final ChatModel chatModel;

  const individualChat({super.key, required this.chatModel});

  @override
  State<individualChat> createState() => _individualChatState();
}

class _individualChatState extends State<individualChat> {
  static const String _googleAiApiKey =
      "AIzaSyB0DDzOPt1m2N70-L4pZU_NwOLQSfXrP10";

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
              GestureDetector(
                onLongPress: () =>
                    _showTranslateOption("Hi, I want to order this bouquet."),
                child: const PersonalChat(),
              ),
              GestureDetector(
                onLongPress: () => _showTranslateOption(
                  "Sure, which bouquet are you interested in?",
                ),
                child: const MerchantReply(),
              ),
              GestureDetector(
                onLongPress: () => _showTranslateOption(
                  "Can it be delivered tomorrow morning?",
                ),
                child: const PersonalChat2(),
              ),
              GestureDetector(
                onLongPress: () => _showTranslateOption(
                  "Yes, delivery is available tomorrow.",
                ),
                child: const MerchantReply2(),
              ),
            ],
          ),
          _messageInput(),
        ],
      ),
    );
  }

  void _showTranslateOption(String originalText) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => SafeArea(
        child: ListTile(
          leading: const Icon(Icons.translate),
          title: const Text("Translate to Malay"),
          onTap: () async {
            Navigator.pop(context);
            _showLoading();

            try {
              final translated = await _translateWithGoogleAI(originalText);

              if (!mounted) return;

              Navigator.pop(context); // close loading
              _showTranslatedDialog(translated);
            } catch (e) {
              if (!mounted) return;
              Navigator.pop(context);
              _showError(e.toString());
            }
          },
        ),
      ),
    );
  }

  // ✅ FIXED: correct model + role + better error messages
  Future<String> _translateWithGoogleAI(String text) async {
    final uri = Uri.parse(
      "https://generativelanguage.googleapis.com/v1beta/models/"
      "gemini-2.0-flash:generateContent?key=$_googleAiApiKey",
    );

    final body = {
      "contents": [
        {
          "role": "user",
          "parts": [
            {
              "text":
                  "Translate the following text into Bahasa Melayu only. "
                  "Do not explain. Output translation only.\n\n$text",
            },
          ],
        },
      ],
    };

    final response = await http.post(
      uri,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(body),
    );

    if (response.statusCode != 200) {
      // Include response body to see the exact reason (model not enabled, key restricted, billing, etc.)
      throw Exception(
        "Translation failed (${response.statusCode}): ${response.body}",
      );
    }

    final data = jsonDecode(response.body);

    final candidates = data["candidates"];
    if (candidates == null || candidates.isEmpty) {
      throw Exception("No candidates returned: ${response.body}");
    }

    final parts = candidates[0]["content"]?["parts"];
    if (parts == null || parts.isEmpty) {
      throw Exception("No content parts returned: ${response.body}");
    }

    return (parts[0]["text"] ?? "").toString().trim();
  }

  void _showTranslatedDialog(String text) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Terjemahan"),
        content: Text(text.isEmpty ? "No output" : text),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Tutup"),
          ),
        ],
      ),
    );
  }

  void _showLoading() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
  }

  void _showError(String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Error"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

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
