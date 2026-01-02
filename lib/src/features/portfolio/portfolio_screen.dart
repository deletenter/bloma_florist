import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:bloma_florist/src/features/image_helper.dart';
import 'dart:io';

class PortfolioScreen extends StatefulWidget {
  const PortfolioScreen({super.key});

  @override
  State<PortfolioScreen> createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends State<PortfolioScreen> {
  // Mock Data: List of "Image URLs" (using colors/icons to simulate images for the skeleton)
  final List<XFile> _portfolioImages = [];
  final ImageHelper _imageHelper = ImageHelper();

  Future<void> _uploadImage() async {
    final String? path = await _imageHelper.pickImageFromGallery();

    // 1. Check if the user is still on this screen
    if (!mounted) return;

    // 2. Now it is safe to use 'context'
    if (path != null) {
      setState(() {
        _portfolioImages.add(XFile(path));
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Image added to portfolio!")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      // Floating Action Button to "Add" a new photo
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _uploadImage,
        backgroundColor: const Color(0xFF4A344D),
        icon: const Icon(Icons.add_a_photo),
        label: const Text("Add Photo"),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProfileHeader(),
            const Divider(thickness: 1, height: 30),
            _buildPortfolioGrid(),
          ],
        ),
      ),
    );
  }

  // SECTION 1: The Merchant's "Profile Image"
  Widget _buildProfileHeader() {
    return Center(
      child: Column(
        children: [
          const SizedBox(height: 20),
          // Stack allows us to put the "Edit" camera icon on top of the avatar
          Stack(
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.grey[200],
                  border: Border.all(color: const Color(0xFF4A344D), width: 3),
                  image: const DecorationImage(
                    // Use a placeholder network image or asset here
                    image: NetworkImage("https://via.placeholder.com/150"),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Color(0xFF4A344D),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          const Text(
            "Bloma Flower Shop",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const Text(
            "Kuching, Sarawak",
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  // SECTION 2: The Gallery Grid
  Widget _buildPortfolioGrid() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "My Showcase (Images: ${_portfolioImages.length})", // <--- Add this counter
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          // GridView.builder is perfect for galleries
          GridView.builder(
            shrinkWrap: true, // Vital when inside a ScrollView
            physics: const NeverScrollableScrollPhysics(), // Disables inner scrolling
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3, // 3 images across
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1, // Square images
            ),
            itemCount: _portfolioImages.length,
            itemBuilder: (context, index) {
              final XFile image = _portfolioImages[index];

              return Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: Colors.grey[200],
                ),
                child: ClipRRect( // Use ClipRRect to ensure corners are rounded
                  borderRadius: BorderRadius.circular(10),
                  child: kIsWeb
                      ? Image.network(
                    image.path, // On Web, the path is a 'blob:' URL
                    fit: BoxFit.cover,
                    errorBuilder: (c, e, s) => const Icon(Icons.error, color: Colors.red),
                  )
                      : Image.file(
                    File(image.path), // On Mobile, we convert to File
                    fit: BoxFit.cover,
                    errorBuilder: (c, e, s) => const Icon(Icons.error, color: Colors.red),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}