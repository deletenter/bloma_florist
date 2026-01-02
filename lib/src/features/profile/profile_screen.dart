import 'dart:io'; // Needed for File (Mobile)
import 'package:flutter/foundation.dart'; // Needed for kIsWeb (Web check)
import 'package:flutter/material.dart';
import 'package:bloma_florist/src/features/image_helper.dart'; // Make sure this path matches your project

// 1. CHANGE TO STATEFUL WIDGET
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // 2. STATE VARIABLES
  final ImageHelper _imageHelper = ImageHelper();
  String? _profileImagePath; // Holds the path to the selected image

  // 3. FUNCTION TO PICK IMAGE
  Future<void> _pickImage() async {
    final String? path = await _imageHelper.pickImageFromGallery();

    if (path != null) {
      setState(() {
        _profileImagePath = path;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Profile", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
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
                          color: Colors.black.withValues(alpha: 0.1),                        ),
                      ],
                    ),
                    // 4. THE WEB-SAFE IMAGE LOGIC
                    child: ClipOval(
                      child: _getProfileImage(),
                    ),
                  ),

                  // The Camera Icon Button
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: _pickImage, // <--- CONNECT THE FUNCTION HERE
                      child: Container(
                        height: 40,
                        width: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(width: 4, color: Colors.white),
                          color: const Color(0xFFF5F6F9),
                        ),
                        child: const Icon(Icons.camera_alt_outlined, color: Colors.grey, size: 20),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // 2. MENU ITEMS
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
                // Logout logic
              },
              textColor: Colors.red,
            ),
          ],
        ),
      ),
    );
  }

  // 5. HELPER METHOD TO DECIDE WHICH IMAGE WIDGET TO SHOW
  Widget _getProfileImage() {
    // 1. Define common properties to avoid repeating code
    const double size = 120;
    const BoxFit fit = BoxFit.cover; // Zooms in to fill the circle, cropping edges if needed

    // 2. Placeholder if no image is selected
    if (_profileImagePath == null) {
      return Image.network(
        "https://i.pravatar.cc/300",
        width: size,
        height: size,
        fit: fit,
      );
    }

    // 3. Handle Web vs Mobile
    if (kIsWeb) {
      return Image.network(
        _profileImagePath!,
        width: size,
        height: size,
        fit: fit,
        // Optional: Aligns image to top-center (good for headshots)
        alignment: Alignment.topCenter,
        errorBuilder: (c, e, s) => const Icon(Icons.error, color: Colors.grey),
      );
    } else {
      return Image.file(
        File(_profileImagePath!),
        width: size,
        height: size,
        fit: fit,
        alignment: Alignment.topCenter,
        errorBuilder: (c, e, s) => const Icon(Icons.error, color: Colors.grey),
      );
    }
  }
}

// --- HELPER WIDGET FOR THE MENU BUTTONS (unchanged) ---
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
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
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