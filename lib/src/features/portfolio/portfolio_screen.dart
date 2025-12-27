import 'package:flutter/material.dart';

class PortfolioScreen extends StatefulWidget {
  const PortfolioScreen({super.key});

  @override
  State<PortfolioScreen> createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends State<PortfolioScreen> {
  // Mock Data: List of "Image URLs" (using colors/icons to simulate images for the skeleton)
  final List<String> _portfolioImages = [
    "assets/bouquet1.jpg", // Placeholder strings
    "assets/bouquet2.jpg",
    "assets/bouquet3.jpg",
  ];

  // SIMULATE UPLOAD: Adds a dummy image to the list
  void _uploadImage() {
    setState(() {
      _portfolioImages.add("assets/new_upload.jpg");
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Image added to portfolio!")),
    );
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
          const Text(
            "My Showcase",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
              return Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: Colors.purple[50], // Placeholder color
                  image: const DecorationImage(
                    // In a real app, use NetworkImage(_portfolioImages[index])
                    image: NetworkImage("https://via.placeholder.com/150"),
                    fit: BoxFit.cover,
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