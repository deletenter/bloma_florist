import 'package:flutter/material.dart';

class ChatModel {
  final String name;
  final ImageProvider icon;
  final String currentMessage;

  ChatModel({
    required this.name,
    required this.icon,
    required this.currentMessage,
  });
}
