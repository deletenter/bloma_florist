import 'package:flutter/material.dart';
import 'package:bloma_florist/constants.dart';

class DiscountBanner extends StatelessWidget {
  const DiscountBanner({super.key});

  @override
  Widget build(BuildContext context) {
    // 1. Wrap the Container in a GestureDetector
    return GestureDetector(
      onTap: () {
        // 2. Navigate to Merchant Dashboard when tapped
        Navigator.pushNamed(context, '/merchant_dashboard');

        // Optional: Print to console so you know it worked
        print("Switching to Merchant Mode...");
      },
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.all(20),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: kPrimaryColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Text.rich(
          TextSpan(
            style: TextStyle(color: Colors.white),
            children: [
              TextSpan(text: "Valentine's offer for your loved ones\n"),
              TextSpan(
                text: "Discount up to 20%",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              // Optional hint for you (remove later)
              TextSpan(
                text: "\n(Tap for Merchant)",
                style: TextStyle(fontSize: 10, color: Colors.white70),
              ),
            ],
          ),
        ),
      ),
    );
  }
}