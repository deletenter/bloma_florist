import 'package:flutter/material.dart';
import 'profile_header.dart';
import 'profile_image.dart';
import 'profile_setting.dart';

class ProfileScreen extends StatelessWidget {
  static String routeName = "/profile";

  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [profileHeader(), profileImage(), profileSetting()],
          ),
        ),
      ),
    );
  }
}
