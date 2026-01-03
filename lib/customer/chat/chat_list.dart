import 'package:bloma_florist/customer/chat/chat_model.dart';
import 'package:bloma_florist/customer/chat/individual_page.dart';
import 'package:flutter/material.dart';

class ChatList extends StatelessWidget {
  final ChatModel chatModel;

  const ChatList({super.key, required this.chatModel});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => individualChat(chatModel: chatModel),
          ),
        );
      },
      child: Column(
        children: [
          ListTile(
            leading: CircleAvatar(radius: 25, backgroundImage: chatModel.icon),
            title: Text(
              chatModel.name,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            subtitle: Text(chatModel.currentMessage),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Divider(thickness: 1.5),
          ),
        ],
      ),
    );
  }
}
