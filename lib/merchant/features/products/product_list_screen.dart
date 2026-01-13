import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:bloma_florist/data/product_model.dart';
import 'package:bloma_florist/services/database_service.dart';
import 'add_product_screen.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final DatabaseService _dbService = DatabaseService();
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";
  final List<String> _categories = ['All', 'Bouquet', 'Gift Box', 'Single Flower', 'Custom'];
  String _activeCategory = 'All';

  // Theme Colors
  final Color brandColor = const Color(0xFF4A344D);
  final Color bgColor = const Color(0xFFFDFBF7);

  List<Product> _applyFilters(List<Product> allProducts) {
    List<Product> list = allProducts;
    if (_activeCategory != 'All') {
      list = list.where((p) => p.category == _activeCategory).toList();
    }
    if (_searchQuery.isNotEmpty) {
      list = list.where((p) =>
          p.name.toLowerCase().contains(_searchQuery.toLowerCase())
      ).toList();
    }
    return list;
  }

  void _confirmDelete(BuildContext context, Product product) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Confirm Delete", style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold)),
          content: Text("Are you sure you want to delete '${product.name}'?", style: GoogleFonts.lato()),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                await _dbService.deleteProduct(product.id);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Product deleted")));
                }
              },
              child: const Text("Delete", style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  void _editProduct(Product product) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => AddProductScreen(existingProduct: product)));
  }

  Widget _buildImage(String path) {
    if (path.isEmpty) return const Center(child: Icon(Icons.image, size: 40, color: Colors.grey));
    if (path.startsWith('data:')) {
      try {
        String cleanBase64 = path.split(',').last;
        return Image.memory(base64Decode(cleanBase64), fit: BoxFit.cover, errorBuilder: (_,__,___) => const Icon(Icons.broken_image, color: Colors.grey));
      } catch (e) {
        return const Icon(Icons.broken_image, color: Colors.grey);
      }
    } else if (path.startsWith('http')) {
      return Image.network(path, fit: BoxFit.cover, errorBuilder: (_,__,___) => const Icon(Icons.broken_image, color: Colors.grey));
    } else {
      return kIsWeb ? Image.network(path, fit: BoxFit.cover) : Image.file(File(path), fit: BoxFit.cover);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor, // THEMED BACKGROUND
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: brandColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text("My Inventory", style: GoogleFonts.playfairDisplay(color: brandColor, fontWeight: FontWeight.bold, fontSize: 22)),
        centerTitle: true,
        backgroundColor: bgColor,
        elevation: 0,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: InputDecoration(
                hintText: "Search product...",
                hintStyle: GoogleFonts.lato(color: Colors.grey[400]),
                prefixIcon: Icon(Icons.search, color: brandColor),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide(color: Colors.grey.shade200),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide(color: Colors.grey.shade200),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
            ),
          ),

          SizedBox(
            height: 60,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                String cat = _categories[index];
                bool isSelected = _activeCategory == cat;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: ChoiceChip(
                    label: Text(cat),
                    selected: isSelected,
                    selectedColor: brandColor,
                    backgroundColor: Colors.white,
                    side: BorderSide(color: isSelected ? Colors.transparent : Colors.grey.shade300),
                    labelStyle: GoogleFonts.lato(
                      color: isSelected ? Colors.white : Colors.grey[600],
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    ),
                    onSelected: (bool selected) {
                      setState(() => _activeCategory = cat);
                    },
                  ),
                );
              },
            ),
          ),

          Expanded(
            child: StreamBuilder<List<Product>>(
              stream: _dbService.getInventoryStream(),
              builder: (context, snapshot) {
                if (snapshot.hasError) return const Center(child: Text("Error loading products"));
                if (snapshot.connectionState == ConnectionState.waiting) return Center(child: CircularProgressIndicator(color: brandColor));

                final allProducts = snapshot.data ?? [];
                final filteredProducts = _applyFilters(allProducts);

                if (filteredProducts.isEmpty) return _buildEmptyState();

                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 15,
                    mainAxisSpacing: 15,
                    childAspectRatio: 0.75,
                  ),
                  itemCount: filteredProducts.length,
                  itemBuilder: (context, index) {
                    final product = filteredProducts[index];
                    return _buildProductCard(product);
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: brandColor,
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => const AddProductScreen()));
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inventory_2_outlined, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text("No products found", style: GoogleFonts.lato(fontSize: 18, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildProductCard(Product product) {
    bool isOutOfStock = product.stock <= 0;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))],
      ),
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                // 1. The Image
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: _buildImage(product.imagePath),
                  ),
                ),

                // 2. Out of Stock Overlay
                if (isOutOfStock)
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text("SOLD OUT", style: GoogleFonts.lato(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),

                // 3. NEW: Explicit Edit Button (Top Left)
                Positioned(
                  top: 8,
                  left: 8,
                  child: GestureDetector(
                    onTap: () => _editProduct(product),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4)]
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.edit, size: 14, color: brandColor),
                          const SizedBox(width: 4),
                          Text("Edit", style: GoogleFonts.lato(fontSize: 11, fontWeight: FontWeight.bold, color: brandColor)),
                        ],
                      ),
                    ),
                  ),
                ),

                // 4. Delete Button (Top Right)
                Positioned(
                  top: 8,
                  right: 8,
                  child: GestureDetector(
                    onTap: () => _confirmDelete(context, product),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                      child: const Icon(Icons.delete_outline, color: Colors.red, size: 18),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Details
          Text(
              product.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.bold, fontSize: 14, color: brandColor)
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "RM${product.price.toStringAsFixed(2)}",
                style: GoogleFonts.lato(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 13),
              ),
              Text(
                "Qty: ${product.stock}",
                style: GoogleFonts.lato(
                  fontSize: 12,
                  color: isOutOfStock ? Colors.red : Colors.grey[600],
                  fontWeight: isOutOfStock ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}