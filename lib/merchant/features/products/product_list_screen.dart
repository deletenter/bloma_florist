import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'; // Required for 'kIsWeb'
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

  // --- SEARCH & FILTER STATE ---
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";
  final List<String> _categories = ['All', 'Bouquet', 'Gift Box', 'Single Flower', 'Custom'];
  String _activeCategory = 'All';

  // --- FILTER LOGIC ---
  List<Product> _applyFilters(List<Product> allProducts) {
    List<Product> list = allProducts;

    // 1. Filter by Category
    if (_activeCategory != 'All') {
      list = list.where((p) => p.category == _activeCategory).toList();
    }

    // 2. Filter by Search Query
    if (_searchQuery.isNotEmpty) {
      list = list.where((p) =>
          p.name.toLowerCase().contains(_searchQuery.toLowerCase())
      ).toList();
    }
    return list;
  }

  // --- CRUD: DELETE ---
  void _confirmDelete(BuildContext context, Product product) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Confirm Delete"),
          content: Text("Are you sure you want to delete '${product.name}'?"),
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
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Product deleted")),
                  );
                }
              },
              child: const Text("Delete", style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  // --- NAVIGATION ---
  void _editProduct(Product product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddProductScreen(existingProduct: product),
      ),
    );
  }

  // --- HELPER: ROBUST IMAGE LOADER ---
  Widget _buildImage(String path) {
    if (path.isEmpty) {
      return const Center(child: Icon(Icons.image, size: 40, color: Colors.grey));
    }
    if (path.startsWith('data:')) {
      // 1. Base64 (Stored in Firestore)
      try {
        String cleanBase64 = path.split(',').last;
        return Image.memory(
          base64Decode(cleanBase64),
          fit: BoxFit.cover,
          errorBuilder: (_,__,___) => const Icon(Icons.broken_image, color: Colors.grey),
        );
      } catch (e) {
        return const Icon(Icons.broken_image, color: Colors.grey);
      }
    } else if (path.startsWith('http')) {
      // 2. Network URL (Firebase Storage)
      return Image.network(
        path,
        fit: BoxFit.cover,
        errorBuilder: (_,__,___) => const Icon(Icons.broken_image, color: Colors.grey),
      );
    } else {
      // 3. Local File (Testing)
      return kIsWeb
          ? Image.network(path, fit: BoxFit.cover)
          : Image.file(File(path), fit: BoxFit.cover);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF4A344D)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("My Inventory", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          // --- SEARCH BAR ---
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: InputDecoration(
                hintText: "Search product...",
                prefixIcon: const Icon(Icons.search, color: Color(0xFF4A344D)),
                filled: true,
                fillColor: Colors.grey[100],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
            ),
          ),

          // --- CATEGORY TABS ---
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
                    selectedColor: const Color(0xFF4A344D),
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                    onSelected: (bool selected) {
                      setState(() => _activeCategory = cat);
                    },
                  ),
                );
              },
            ),
          ),

          // --- STREAM BUILDER ---
          Expanded(
            child: StreamBuilder<List<Product>>(
              stream: _dbService.getInventoryStream(), // Must filter by merchantId in Service!
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text("Error loading products"));
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Color(0xFF4A344D)));
                }

                final allProducts = snapshot.data ?? [];
                final filteredProducts = _applyFilters(allProducts);

                if (filteredProducts.isEmpty) {
                  return _buildEmptyState();
                }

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
                    return GestureDetector(
                      onTap: () => _editProduct(product),
                      child: _buildProductCard(product),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF4A344D),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddProductScreen()),
          );
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  // --- WIDGETS ---
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inventory_2_outlined, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          const Text("No products found", style: TextStyle(fontSize: 18, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildProductCard(Product product) {
    bool isOutOfStock = product.stock <= 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Stack(
            children: [
              // 1. Product Image
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(15),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: _buildImage(product.imagePath),
                ),
              ),

              // 2. Sold Out Overlay
              if (isOutOfStock)
                Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Center(
                    child: Text(
                      "SOLD OUT",
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),

              // 3. Delete Button
              Positioned(
                top: 5,
                right: 5,
                child: GestureDetector(
                  onTap: () => _confirmDelete(context, product),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(color: Colors.white70, shape: BoxShape.circle),
                    child: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // Product Name
        Text(
            product.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.bold)
        ),

        // Price and Stock
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "RM${product.price.toStringAsFixed(2)}",
              style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold),
            ),
            Text(
              "Qty: ${product.stock}",
              style: TextStyle(
                fontSize: 12,
                color: isOutOfStock ? Colors.red : Colors.grey[600],
                fontWeight: isOutOfStock ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ],
    );
  }
}