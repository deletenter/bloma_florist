import 'package:bloma_florist/constants.dart';
import 'package:bloma_florist/customer/profile/logoutPage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'notificationsPage.dart';
import 'profile_details.dart';
import 'languagePage.dart';
import 'paymentPage.dart';

class profileSetting extends StatelessWidget {
  const profileSetting({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PersonalDetailsPage()),
              );
            },
            child: _settingCard(
              icon: "assets/icons/personal.svg",
              title: "Personal Details",
            ),
          ),

          const SizedBox(height: 16),

          // 🔹 Language
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const LanguagePage()),
              );
            },
            child: _settingCard(
              icon: "assets/icons/language.svg",
              title: "Language",
            ),
          ),

          const SizedBox(height: 16),

          // 🔹 Notification
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NotificationPage()),
              );
            },
            child: _settingCard(
              icon: "assets/icons/notification.svg",
              title: "Notification",
            ),
          ),

          const SizedBox(height: 16),

          // 🔹 Payments
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PaymentsPage()),
              );
            },
            child: _settingCard(
              icon: "assets/icons/payments.svg",
              title: "Payments",
            ),
          ),

          const SizedBox(height: 16),

          // 🔹 Logout
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () {
              _showLogoutDialog(context);
            },
            child: _settingCard(
              icon: "assets/icons/logout.svg",
              title: "Logout",
            ),
          ),
        ],
      ),
    );
  }

  // 🔧 Reusable Card UI (no navigation here)
  Widget _settingCard({required String icon, required String title}) {
    return Card(
      elevation: 5,
      color: Colors.white70,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: SizedBox(
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              SvgPicture.asset(icon, width: 40, height: 40),
              const SizedBox(width: 20),
              Text(
                title,
                style: TextStyle(
                  fontSize: 22,
                  color: kPrimaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              const Icon(Icons.arrow_forward_ios, size: 20, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  // 🔔 Logout confirmation dialog
  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Logout"),
        content: const Text("Are you sure you want to logout?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await logout(context);
            },
            child: const Text("Logout"),
          ),
        ],
      ),
    );
  }
}
