import 'package:flutter/material.dart';

class DeliveryScreen extends StatelessWidget {
  static String routeName = "/delivery";

  const DeliveryScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
            ],
          ),
        ),
      ),
    );
  }
}