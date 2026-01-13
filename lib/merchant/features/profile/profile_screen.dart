import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:bloma_florist/merchant/features/image_helper.dart';

// --- IMPORT LOGIN SCREEN FOR NAVIGATION ---
import 'package:bloma_florist/auth/login_screen.dart';
import 'my_account_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Theme Constants
  final Color brandColor = const Color(0xFF4A344D);
  final Color bgColor = const Color(0xFFFDFBF7);

  final String _defaultImage = "assets/images/fleurslogo.png";
  String? _profileImageBase64;
  final ImageHelper _imageHelper = ImageHelper();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadProfileImage();
  }

  Future<void> _loadProfileImage() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      if (doc.exists && mounted) {
        setState(() {
          _profileImageBase64 = doc.data()?['profile_image'];
        });
      }
    } catch (e) {
      debugPrint("Error loading profile image: $e");
    }
  }

  Future<void> _pickAndSaveImage() async {
    final String? path = await _imageHelper.pickImageFromGallery();
    if (path == null) return;

    setState(() => _isLoading = true);

    try {
      final bytes = await File(path).readAsBytes();
      String base64String = 'data:image/jpeg;base64,${base64Encode(bytes)}';

      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'profile_image': base64String,
        }, SetOptions(merge: true));
      }

      if (mounted) {
        setState(() {
          _profileImageBase64 = base64String;
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Profile picture updated!", style: GoogleFonts.lato()), backgroundColor: brandColor),
        );
      }
    } catch (e) {
      debugPrint("Error saving image: $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  ImageProvider _getProfileImage() {
    if (_profileImageBase64 != null && _profileImageBase64!.isNotEmpty) {
      try {
        String cleanBase64 = _profileImageBase64!.split(',').last;
        return MemoryImage(base64Decode(cleanBase64));
      } catch (e) {
        return AssetImage(_defaultImage);
      }
    }
    return AssetImage(_defaultImage);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text(
          "Profile",
          style: GoogleFonts.playfairDisplay(color: brandColor, fontWeight: FontWeight.bold, fontSize: 22),
        ),
        centerTitle: true,
        backgroundColor: bgColor,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          children: [
            const SizedBox(height: 20),
            Center(
              child: Stack(
                children: [
                  Container(
                    width: 130,
                    height: 130,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 5),
                      boxShadow: [
                        BoxShadow(
                          spreadRadius: 2,
                          blurRadius: 10,
                          color: brandColor.withOpacity(0.15),
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: _isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : Image(
                        image: _getProfileImage(),
                        width: 130,
                        height: 130,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Image.asset(_defaultImage, fit: BoxFit.cover);
                        },
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: _pickAndSaveImage,
                      child: Container(
                        height: 42,
                        width: 42,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(width: 4, color: Colors.white),
                          color: brandColor,
                        ),
                        child: const Icon(Icons.camera_alt_outlined, color: Colors.white, size: 20),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),
            Text("Tap camera to update", style: GoogleFonts.lato(color: Colors.grey, fontSize: 12)),
            const SizedBox(height: 30),

            ProfileMenuButton(
              text: "My Account",
              icon: Icons.person_outline,
              press: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const MyAccountScreen()),
                );
              },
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

// --- UPDATED LOGOUT LOGIC ---
void showLogoutDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: Text("Logout", style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold)),
      content: Text("Are you sure you want to logout?", style: GoogleFonts.lato()),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
        ),
        TextButton(
          onPressed: () async {
            // 1. Close the dialog
            Navigator.pop(context);

            // 2. Sign out from Firebase
            await FirebaseAuth.instance.signOut();

            // 3. FORCE NAVIGATION to Login Screen
            // This line fixes the delay!
            if (context.mounted) {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false,
              );
            }
          },
          child: const Text("Logout", style: TextStyle(color: Colors.red)),
        ),
      ],
    ),
  );
}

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
    const Color brandColor = Color(0xFF4A344D);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: TextButton(
        style: TextButton.styleFrom(
          foregroundColor: textColor ?? brandColor,
          padding: const EdgeInsets.all(20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          backgroundColor: Colors.white,
          elevation: 0,
          side: BorderSide(color: Colors.grey.shade100),
        ),
        onPressed: press,
        child: Row(
          children: [
            Icon(icon, size: 22, color: textColor ?? brandColor),
            const SizedBox(width: 20),
            Expanded(
              child: Text(
                text,
                style: GoogleFonts.lato(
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