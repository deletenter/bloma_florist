import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PortfolioScreen extends StatefulWidget {
  const PortfolioScreen({super.key});

  @override
  State<PortfolioScreen> createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends State<PortfolioScreen> {
  String _selectedFilter = "All Projects";

  // 1. YOUR STATIC ASSET DATA
  // Note: 'images' now contains just the filenames, not full URLs.
  final List<Map<String, dynamic>> _portfolioSections = [
    {
      "category": "Wedding",
      "description": "Crafting timeless bouquets that celebrate your love story.",
      "images": [
        "assets/images/wedding1.jpg", // Make sure these names match your files!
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

  // A "Fake" function to simulate adding a photo for the demo
  void _simulateAddPhoto() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Demo Mode: Photo added temporarily!")),
    );
    setState(() {
      // Just duplicating an existing asset to show the UI updates
      (_portfolioSections[0]['images'] as List).add("assets/images/wedding1.jpg");
    });
  }

  @override
  Widget build(BuildContext context) {
    // Collect unique categories for the filter bubbles
    final List<String> filters = ["All Projects", ..._portfolioSections.map((e) => e['category'] as String).toSet()];

    return Scaffold(
      backgroundColor: const Color(0xFFFDFBF7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFDFBF7),
        elevation: 0,
        centerTitle: true,
        title: Text(
          "Florist Portfolio",
          style: GoogleFonts.playfairDisplay(
            color: const Color(0xFF4A344D),
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _simulateAddPhoto,
        backgroundColor: const Color(0xFF4A344D),
        icon: const Icon(Icons.add_a_photo, color: Colors.white),
        label: const Text("Add Photo", style: TextStyle(color: Colors.white)),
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

                // Filtering Logic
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
          style: TextStyle(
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
                return Container(
                  width: 160,
                  margin: const EdgeInsets.only(right: 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    color: Colors.grey[200],
                    image: DecorationImage(
                      // HERE IS THE CHANGE: AssetImage instead of NetworkImage
                      image: AssetImage(images[index]),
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