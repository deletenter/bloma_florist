import 'dart:io';

import 'package:bloma_florist/customer/chat/chat_model.dart';
import 'package:bloma_florist/customer/chat/merchant_reply.dart';
import 'package:bloma_florist/customer/chat/personal_chat.dart';
import 'package:bloma_florist/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class individualChat extends StatefulWidget {
  final ChatModel chatModel;

  const individualChat({super.key, required this.chatModel});

  @override
  State<individualChat> createState() => _individualChatState();
}

class _individualChatState extends State<individualChat> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          backgroundColor: kPrimaryLightColor,
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.pop(context),
            ),
            title: Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundImage: widget.chatModel.icon,
                ),
                const SizedBox(width: 10),
                Text(
                  widget.chatModel.name,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            actions: [
              PopupMenuButton<String>(
                onSelected: (value) {
                  print(value);
                },
                itemBuilder: (BuildContext context) {
                  return [
                    PopupMenuItem(
                      child: Text("View Portfolio"),
                      value: "View Portfolio",
                    ),
                    PopupMenuItem(child: Text("Search"), value: "Search"),
                    PopupMenuItem(
                      child: Text("Report this Merchant"),
                      value: "Report this merchant",
                    ),
                  ];
                },
              ),
            ],
          ),
          body: Container(
            height: MediaQuery.of(context).size.height,
            width: MediaQuery.of(context).size.width,
            child: Stack(
              children: [
                Container(
                  height: MediaQuery.of(context).size.height - 140,
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      PersonalChat(),
                      MerchantReply(),
                      PersonalChat(),
                      MerchantReply(),
                      PersonalChat(),
                      MerchantReply(),
                      PersonalChat(),
                      MerchantReply(),
                      PersonalChat(),
                      MerchantReply(),
                    ],
                  ),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: TextFormField(
                      keyboardType: TextInputType.multiline,
                      maxLines: 3,
                      minLines: 1,
                      decoration: InputDecoration(
                        hintText: "Type a message...",
                        prefixIcon: IconButton(
                          onPressed: () {
                            showModalBottomSheet(
                              backgroundColor: kPrimaryLightColor,
                              context: context,
                              builder: (builder) => attachmentSheet(),
                            );
                          },
                          icon: Icon(Icons.add),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget attachmentSheet() {
    return Container(
      height: 200,
      width: MediaQuery.of(context).size.width,
      child: Card(
        margin: EdgeInsets.all(18),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 12,
              child: SvgPicture.asset(
                "assets/icons/product.svg",
                height: 100,
                width: 100,
              ),
            ),
            SizedBox(height: 10),
            Text("Product", style: TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }
}
