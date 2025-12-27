import 'package:flutter/material.dart';
import 'src/features/dashboard/merchant_dashboard.dart'; // Import the dashboard file

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: MerchantDashboard(), // Starts the app on the Dashboard
    );
  }
}