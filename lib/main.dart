import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
// --- ADD THESE IMPORTS ---
import 'package:firebase_auth/firebase_auth.dart';       // Fixes 'User' and 'FirebaseAuth'
import 'package:cloud_firestore/cloud_firestore.dart';   // Fixes 'DocumentSnapshot'
// -------------------------

import 'firebase_options.dart';
import 'routes.dart';
import 'theme.dart';

// --- IMPORT YOUR SCREENS ---
import 'package:bloma_florist/customer/screens/init_screen.dart';
import 'package:bloma_florist/merchant/features/dashboard/merchant_dashboard.dart';
// CHECK THIS PATH: Make sure this points to where you saved login_screen.dart
import 'package:bloma_florist/auth/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Bloma Florist',
      theme: AppTheme.lightTheme(context),

      // The "Gatekeeper" Logic
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          // 1. User is NOT logged in -> Show Login Page
          if (!snapshot.hasData) {
            return const LoginScreen();
          }

          // 2. User IS logged in -> Check their Role in Firestore
          return FutureBuilder<DocumentSnapshot>(
            future: FirebaseFirestore.instance
                .collection('users')
                .doc(snapshot.data!.uid)
                .get(),
            builder: (context, userSnapshot) {
              // Waiting for Firestore data...
              if (userSnapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }

              // Data received, check role
              if (userSnapshot.hasData && userSnapshot.data!.exists) {
                // Safely get the role, default to 'customer' if missing
                String role = (userSnapshot.data!.data() as Map<String, dynamic>)['role'] ?? 'customer';

                if (role == 'merchant') {
                  return const MerchantDashboard();
                } else {
                  return const InitScreen();
                }
              }

              // Fallback (e.g., if user exists in Auth but has no Firestore doc)
              return const InitScreen();
            },
          );
        },
      ),

      routes: routes,
    );
  }
}