import 'package:flutter/material.dart';

class MerchantReply extends StatelessWidget {
  const MerchantReply({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width - 45,
        ),
        child: Card(
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
          margin: EdgeInsets.symmetric(horizontal: 15, vertical: 15),
          color: Colors.white,
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.only(
                  top: 10,
                  bottom: 30,
                  left: 10,
                  right: 10,
                ),
                child: Text(
                  "Hi, ya sure. What bouquet would you like to order?",
                  style: TextStyle(fontSize: 20, color: Colors.black),
                ),
              ),
              Positioned(
                bottom: 4,
                right: 10,
                child: Text("20:58", style: TextStyle(color: Colors.black)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
