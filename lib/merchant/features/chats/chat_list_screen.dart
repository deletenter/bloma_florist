import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart'; // Add Google Fonts
import 'merchant_ai_chat_screen.dart';
import 'chat_detail_screen.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  // Theme Constants
  final Color brandColor = const Color(0xFF4A344D);
  final Color bgColor = const Color(0xFFFDFBF7);

  final List<Map<String, String>> _chats = [
    {
      'name': 'Alice',
      'message': 'Hola, ¡me encantan tus ramos! ¿Podrías v...',
      'time': '10:30 AM',
      'color': '0xFFF8BBD0',
      'initial': 'A'
    },
    {
      'name': 'Bob',
      'message': 'Bila order saya akan sampai? Saya nak re...',
      'time': 'Yesterday',
      'color': '0xFFFFCDD2',
      'initial': 'B'
    },
    {
      'name': 'Catherine',
      'message': 'Thanks for the quick delivery!',
      'time': 'Mon',
      'color': '0xFFE1BEE7',
      'initial': 'C'
    },
    {
      'name': 'David',
      'message': 'Ni hao, wo xiang wen...',
      'time': 'Sun',
      'color': '0xFFFFCCBC',
      'initial': 'D'
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor, // THEMED BACKGROUND
      appBar: AppBar(
        title: Text(
            "Messages",
            style: GoogleFonts.playfairDisplay(color: brandColor, fontWeight: FontWeight.bold, fontSize: 22)
        ),
        backgroundColor: bgColor,
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: Icon(Icons.search, color: brandColor),
            onPressed: () {},
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AIChatScreen()),
          );
        },
        backgroundColor: brandColor,
        icon: const Icon(Icons.auto_awesome, color: Colors.white),
        label: Text("AI Assist", style: GoogleFonts.lato(color: Colors.white, fontWeight: FontWeight.bold)),
      ),

      body: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 10),
        itemCount: _chats.length,
        separatorBuilder: (context, index) => Divider(height: 1, color: Colors.grey.shade200),
        itemBuilder: (context, index) {
          final chat = _chats[index];
          return ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            leading: CircleAvatar(
              radius: 28,
              backgroundColor: Color(int.parse(chat['color']!)),
              child: Text(
                chat['initial']!,
                style: GoogleFonts.playfairDisplay(
                    color: brandColor,
                    fontSize: 22,
                    fontWeight: FontWeight.bold
                ),
              ),
            ),
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                    chat['name']!,
                    style: GoogleFonts.lato(fontWeight: FontWeight.bold, fontSize: 16, color: brandColor)
                ),
                Text(
                    chat['time']!,
                    style: GoogleFonts.lato(fontSize: 12, color: Colors.grey[500])
                ),
              ],
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4.0),
              child: Text(
                chat['message']!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.lato(color: Colors.grey[600], fontSize: 14),
              ),
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ChatDetailScreen(
                    customerName: chat['name']!,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}