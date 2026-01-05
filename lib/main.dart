import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'firebase_options.dart';
import 'routes.dart';
import 'theme.dart';

// Screens
import 'package:bloma_florist/customer/screens/init_screen.dart';
import 'package:bloma_florist/merchant/features/dashboard/merchant_dashboard.dart';
import 'package:bloma_florist/auth/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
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
      routes: routes,

      // ✅ AuthGate at root. Logout works by ONLY calling FirebaseAuth.signOut().
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          // 1) Loading state
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          // 2) Not logged in
          final user = snapshot.data;
          if (user == null) {
            return const LoginScreen();
          }

          // 3) Logged in -> check role in Firestore
          return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            future: FirebaseFirestore.instance
                .collection('users')
                .doc(user.uid)
                .get(),
            builder: (context, userSnapshot) {
              if (userSnapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }

              // If user doc exists, route based on role
              if (userSnapshot.hasData && userSnapshot.data!.exists) {
                final data = userSnapshot.data!.data() ?? {};
                final role = (data['role'] as String?) ?? 'customer';

                if (role == 'merchant') {
                  return const MerchantDashboard();
                } else {
                  return const InitScreen();
                }
              }

              // Fallback: Auth user exists but Firestore doc missing
              return const InitScreen();
            },
          );
        },
      ),
    );
  }
}
