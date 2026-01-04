import 'package:flutter/material.dart';
import 'chat_detail_screen.dart';

class ChatListScreen extends StatelessWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // 1. Simple Mock Data
    final List<Map<String, String>> chats = [
      {
        "name": "Alice",
        "message": "Hola, ¡me encantan tus ramos! ¿Podrías ver más fotos de referencia de ramos para hombre?",
        "time": "10:30 AM",
      },
      {
        "name": "Bob",
        "message": "Bila order saya akan sampai? Saya nak request tukar warna lain boleh?", // Malay text
        "time": "Yesterday",
      },
      {
        "name": "Catherine",
        "message": "Thanks for the quick delivery!",
        "time": "Mon",
      },
      {
        "name": "David",
        "message": "Ni hao, wo xiang wen...", // Chinese text
        "time": "Sun",
      },
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Messages", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF4A344D)), // Brand color
      ),
      body: ListView.builder(
        itemCount: chats.length,
        itemBuilder: (context, index) {
          final chat = chats[index];

          return Column(
            children: [
              ListTile(
                // A. Avatar (First letter of name)
                leading: CircleAvatar(
                  backgroundColor: Colors.pink[50],
                  child: Text(
                    chat['name']![0], // Gets the first letter (e.g., "A")
                    style: const TextStyle(color: Color(0xFF4A344D)),
                  ),
                ),

                // B. Name
                title: Text(
                    chat['name']!,
                    style: const TextStyle(fontWeight: FontWeight.bold)
                ),

                // C. Message Preview
                subtitle: Text(
                    chat['message']!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis
                ),

                // D. Navigation Logic
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ChatDetailScreen(
                          customerName: chat['name']! // Pass the name to the next screen
                      ),
                    ),
                  );
                },

                // E. Time (Optional)
                trailing: Text(
                    chat['time']!,
                    style: const TextStyle(color: Colors.grey, fontSize: 12)
                ),
              ),
              const Divider(height: 1), // Adds a thin line between chats
            ],
          );
        },
      ),
    );
  }
}