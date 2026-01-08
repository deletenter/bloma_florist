import 'package:flutter/material.dart';
import 'my_account_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
// Note: Removed dart:io, foundation, and image_helper imports as they are no longer needed.

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Hardcoded profile image path
  final String _profileImagePath = "assets/images/fleurslogo.png";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          "Profile",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          children: [
            // --- PROFILE PICTURE SECTION ---
            const SizedBox(height: 20),
            Center(
              child: Stack(
                children: [
                  // The Avatar Container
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
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        _profileImagePath,
                        width: 120,
                        height: 120,
                        fit: BoxFit.cover, // Ensures the logo fills the circle
                        errorBuilder: (context, error, stackTrace) {
                          // Fallback if the asset is missing
                          return const Icon(
                            Icons.person,
                            color: Colors.grey,
                            size: 50,
                          );
                        },
                      ),
                    ),
                  ),

                  // The Camera Icon (Visual only now)
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      height: 40,
                      width: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(width: 4, color: Colors.white),
                        color: const Color(0xFFF5F6F9),
                      ),
                      child: const Icon(
                        Icons.camera_alt_outlined,
                        color: Colors.grey,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // --- MENU ITEMS ---
            ProfileMenuButton(
              text: "My Account",
              icon: Icons.person_outline,
              press: () {
                // NAVIGATE TO THE CRUD SCREEN
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MyAccountScreen(),
                  ),
                );
              },
            ),
            ProfileMenuButton(
              text: "Notifications",
              icon: Icons.notifications_outlined,
              press: () {
                // TODO: Show 'Coming Soon'
              },
            ),
            ProfileMenuButton(
              text: "Settings",
              icon: Icons.settings_outlined,
              press: () {
                // TODO: Show 'Coming Soon'
              },
            ),
            ProfileMenuButton(
              text: "Help Center",
              icon: Icons.help_outline,
              press: () {
                // TODO: Show 'Coming Soon'
              },
            ),
            ProfileMenuButton(
              text: "Log Out",
              icon: Icons.logout,
              textColor: Colors.red,
              press: () {
                showLogoutDialog(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}

void showLogoutDialog(BuildContext context) {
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
            await FirebaseAuth.instance.signOut(); // ✅ for your AuthGate
          },
          child: const Text("Logout"),
        ),
      ],
    ),
  );
}

// --- HELPER WIDGET (Unchanged) ---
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
          foregroundColor: textColor ?? const Color(0xFF4A344D),
          padding: const EdgeInsets.all(20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          backgroundColor: const Color(0xFFF5F6F9),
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
                  fontWeight: FontWeight.w600,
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
