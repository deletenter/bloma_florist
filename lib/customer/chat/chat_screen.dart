import 'package:bloma_florist/customer/chat/chat_model.dart';
import 'package:flutter/material.dart';
import 'chatHeader.dart';
import 'chat_list.dart';

class ChatScreen extends StatelessWidget {
  static String routeName = "/home";

  ChatScreen({super.key});

  final List<ChatModel> chats = [
    ChatModel(
      name: "Adenaire",
      icon: AssetImage("assets/images/adenaire.jpeg"),
      currentMessage: "Thank you for your order",
    ),
    ChatModel(
      name: "Blossom",
      icon: AssetImage("assets/images/blossom.jpeg"),
      currentMessage: "Your flowers are being prepared",
    ),
    ChatModel(
      name: "Flower Station",
      icon: AssetImage("assets/images/flowerStation.jpeg"),
      currentMessage: "Which flowers would you prefer?",
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const ChatHeader(),
      body: ListView.builder(
        itemCount: chats.length,
        itemBuilder: (context, index) {
          return ChatList(chatModel: chats[index]);
        },
      ),
    );
  }
}
