import 'package:flutter/material.dart';
import 'merchant_ai_chat_screen.dart';
import 'chat_detail_screen.dart'; // <--- 1. ADD THIS IMPORT

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  // This is the "Dummy Data" causing the repeated/fake names
  // Later, we will replace this with a Database Stream.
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
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
            "Messages",
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.black),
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
        backgroundColor: const Color(0xFF4A344D),
        icon: const Icon(Icons.auto_awesome, color: Colors.white),
        label: const Text("AI Assist", style: TextStyle(color: Colors.white)),
      ),

      body: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 10),
        itemCount: _chats.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final chat = _chats[index];
          return ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            leading: CircleAvatar(
              radius: 28,
              backgroundColor: Color(int.parse(chat['color']!)),
              child: Text(
                chat['initial']!,
                style: const TextStyle(
                    color: Color(0xFF4A344D),
                    fontSize: 20,
                    fontWeight: FontWeight.bold
                ),
              ),
            ),
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                    chat['name']!,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)
                ),
                Text(
                    chat['time']!,
                    style: TextStyle(fontSize: 12, color: Colors.grey[500])
                ),
              ],
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4.0),
              child: Text(
                chat['message']!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Colors.grey[600], fontSize: 14),
              ),
            ),
            // --- 2. THIS IS THE FIX ---
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ChatDetailScreen(
                    customerName: chat['name']!, // We pass "Alice", "Bob", etc.
                  ),
                ),
              );
            },
            // --------------------------
          );
        },
      ),
    );
  }
}