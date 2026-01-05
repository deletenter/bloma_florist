import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:bloma_florist/auth/login_screen.dart';

Future<void> logout(BuildContext context) async {
  await FirebaseAuth.instance.signOut();

  // Clear all previous routes, go to LoginScreen
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => const LoginScreen()),
    (route) => false,
  );
}
