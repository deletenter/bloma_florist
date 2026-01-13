import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart'; // <--- NEW IMPORT
import 'package:cloud_firestore/cloud_firestore.dart'; // <--- NEW IMPORT
import 'package:bloma_florist/merchant/features/image_helper.dart';

class PortfolioScreen extends StatefulWidget {
  const PortfolioScreen({super.key});

  @override
  State<PortfolioScreen> createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends State<PortfolioScreen> {
  String _selectedFilter = "All Projects";
  final ImageHelper _imageHelper = ImageHelper();

  // --- 1. NEW: Variable to store shop name ---
  String _shopName = "";

  // 2. DATA STRUCTURE
  final List<Map<String, dynamic>> _portfolioSections = [
    {
      "category": "Wedding",
      "description": "Crafting timeless bouquets that celebrate your love story.",
      "images": [
        "assets/images/wedding1.jpg",
        "assets/images/wedding2.jpg",
        "assets/images/wedding3.jpg",
        "assets/images/wedding4.jpg",
      ]
    },
    {
      "category": "Birthday",
      "description": "Brighten their day with blooms that speak from the heart.",
      "images": [
        "assets/images/birthday1.jpg",
      ]
    },
    {
      "category": "Corporate",
      "description": "Elegant arrangements that elevate your professional space.",
      "images": [
        "assets/images/office1.jpg",
        "assets/images/office2.jpg",
      ]
    },
  ];

  @override
  void initState() {
    super.initState();
    // --- 3. NEW: Fetch the name when screen loads ---
    _fetchShopName();
  }

  // --- 4. NEW: Logic to get name from Firestore ---
  Future<void> _fetchShopName() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      if (doc.exists && mounted) {
        final data = doc.data();
        setState(() {
          // Priority: Shop Name -> Owner Name -> Empty
          _shopName = data?['shop_name'] ?? data?['owner_name'] ?? "";
        });
      }
    } catch (e) {
      debugPrint("Error fetching shop name: $e");
    }
  }

  Future<void> _pickAndAddPhoto() async {
    final String? path = await _imageHelper.pickImageFromGallery();
    if (path == null) return;

    if (!mounted) return;
    String? chosenCategory = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text("Select Category", style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        children: _portfolioSections.map((section) {
          return SimpleDialogOption(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
            onPressed: () => Navigator.pop(ctx, section['category']),
            child: Text(section['category'], style: GoogleFonts.lato(fontSize: 16)),
          );
        }).toList(),
      ),
    );

    if (chosenCategory != null) {
      setState(() {
        final section = _portfolioSections.firstWhere((s) => s['category'] == chosenCategory);
        (section['images'] as List).insert(0, path);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Photo added to $chosenCategory!", style: GoogleFonts.lato()),
          backgroundColor: const Color(0xFF4A344D),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<String> filters = ["All Projects", ..._portfolioSections.map((e) => e['category'] as String).toSet()];

    // --- 5. UPDATED: Dynamic Title ---
    String titleText = _shopName.isNotEmpty ? "$_shopName Portfolio" : "My Portfolio";

    return Scaffold(
      backgroundColor: const Color(0xFFFDFBF7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFDFBF7),
        elevation: 0,
        centerTitle: true,
        title: Text(
          titleText, // <--- Using the dynamic variable here
          style: GoogleFonts.playfairDisplay(
            color: const Color(0xFF4A344D),
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _pickAndAddPhoto,
        backgroundColor: const Color(0xFF4A344D),
        icon: const Icon(Icons.add_a_photo, color: Colors.white),
        label: Text("Add Photo", style: GoogleFonts.lato(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 10),

            // FILTER BUBBLES
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: filters.map((filter) => _buildFilterChip(filter)).toList(),
              ),
            ),

            const SizedBox(height: 20),

            // PORTFOLIO LIST
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _portfolioSections.length,
              itemBuilder: (context, index) {
                final section = _portfolioSections[index];

                if (_selectedFilter != "All Projects" && section['category'] != _selectedFilter) {
                  return const SizedBox.shrink();
                }

                return _buildPortfolioSection(section);
              },
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    bool isSelected = _selectedFilter == label;
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = label),
      child: Container(
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF4A344D) : Colors.transparent,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: isSelected ? Colors.transparent : Colors.grey[300]!),
        ),
        child: Text(
          label,
          style: GoogleFonts.lato(
            color: isSelected ? Colors.white : Colors.grey[600],
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildPortfolioSection(Map<String, dynamic> section) {
    List<String> images = section['images'] as List<String>;

    return Padding(
      padding: const EdgeInsets.only(bottom: 30, left: 20, right: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            section['description'],
            style: GoogleFonts.lato(fontSize: 15, height: 1.5, color: const Color(0xFF555555)),
          ),
          const SizedBox(height: 15),
          SizedBox(
            height: 180,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: images.length,
              itemBuilder: (context, index) {
                final String imagePath = images[index];

                ImageProvider imgProvider;
                if (imagePath.startsWith('assets/')) {
                  imgProvider = AssetImage(imagePath);
                } else {
                  imgProvider = FileImage(File(imagePath));
                }

                return Container(
                  width: 160,
                  margin: const EdgeInsets.only(right: 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    color: Colors.grey[200],
                    image: DecorationImage(
                      image: imgProvider,
                      fit: BoxFit.cover,
                    ),
                    boxShadow: [
                      BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 5)),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}