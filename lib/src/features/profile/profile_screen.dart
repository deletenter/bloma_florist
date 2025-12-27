import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Profile", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        // Removes the back button since this is a main tab
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          children: [
            // 1. PROFILE PICTURE SECTION
            const SizedBox(height: 20),
            Center(
              child: Stack(
                children: [
                  // The Avatar
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 4),
                      boxShadow: [
                        BoxShadow(
                          spreadRadius: 2,
                          blurRadius: 10,
                          color: Colors.black.withOpacity(0.1),
                        ),
                      ],
                      image: const DecorationImage(
                        fit: BoxFit.cover,
                        // Placeholder image - replace with real user image later
                        image: NetworkImage("https://i.pravatar.cc/300"),
                      ),
                    ),
                  ),
                  // The Camera Icon Button
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      height: 40,
                      width: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(width: 4, color: Colors.white),
                        color: const Color(0xFFF5F6F9), // Light grey background
                      ),
                      child: const Icon(Icons.camera_alt_outlined, color: Colors.grey, size: 20),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // 2. MENU ITEMS
            // We use a helper widget to keep code clean
            ProfileMenuButton(
              text: "My Account",
              icon: Icons.person_outline,
              press: () {},
            ),
            ProfileMenuButton(
              text: "Notifications",
              icon: Icons.notifications_outlined,
              press: () {},
            ),
            ProfileMenuButton(
              text: "Settings",
              icon: Icons.settings_outlined,
              press: () {},
            ),
            ProfileMenuButton(
              text: "Help Center",
              icon: Icons.help_outline,
              press: () {},
            ),
            ProfileMenuButton(
              text: "Log Out",
              icon: Icons.logout,
              press: () {
                // Add logout logic here later
              },
              textColor: Colors.red, // Optional: Make logout red
            ),
          ],
        ),
      ),
    );
  }
}

// --- HELPER WIDGET FOR THE MENU BUTTONS ---
class ProfileMenuButton extends StatelessWidget {
  const ProfileMenuButton({
    super.key,
    required this.text,
    required this.icon,
    required this.press,
    this.textColor,
  });

  final String text;
  final IconData icon;
  final VoidCallback press;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: TextButton(
        style: TextButton.styleFrom(
          foregroundColor: textColor ?? const Color(0xFF4A344D), // Brand color or Black
          padding: const EdgeInsets.all(20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          backgroundColor: const Color(0xFFF5F6F9), // The light grey background from your screenshot
        ),
        onPressed: press,
        child: Row(
          children: [
            Icon(icon, size: 22, color: textColor ?? const Color(0xFF4A344D)),
            const SizedBox(width: 20),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                    color: textColor ?? Colors.black87,
                    fontSize: 16,
                    fontWeight: FontWeight.w600
                ),
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}