import 'dart:io';
import 'package:flutter/material.dart';
import 'add_product_screen.dart';
import 'package:flutter/foundation.dart'; // Required for 'kIsWeb'
import 'package:bloma_florist/src/data/product_model.dart'; // Standardized relative path

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  // --- SEARCH & FILTER STATE ---
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";
  final List<String> _categories = ['All', 'Bouquet', 'Gift Box', 'Single Flower', 'Custom'];
  String _activeCategory = 'All';

  // --- MOCK DATA ---
  final List<Product> _allProducts = [
    Product(id: '1', name: "Elegant White", price: 20.20, category: "Bouquet"),
    Product(id: '2', name: "Pastel Charm", price: 15.50, category: "Gift Box"),
    Product(id: '3', name: "Sunflower", price: 10.00, category: "Single Flower"),
    Product(id: '4', name: "Sunny Delight", price: 42.00, category: "Bouquet"),
    Product(id: '5', name: "Lovergirl", price: 50.50, category: "Custom"),
    Product(id: '6', name: "Blush Harmony", price: 64.99, category: "Gift Box"),
  ];

  // --- COMBINED FILTER LOGIC (Category + Search) ---
  List<Product> get _filteredProducts {
    List<Product> list = _allProducts;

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

  // --- CRUD: DELETE WITH CONFIRMATION ---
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
              onPressed: () {
                Navigator.pop(context);
                _deleteProduct(product.id);
              },
              child: const Text("Delete", style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  void _deleteProduct(String id) {
    setState(() {
      _allProducts.removeWhere((product) => product.id == id);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Product deleted successfully")),
    );
  }

  // --- CRUD: UPDATE ---
  void _editProduct(Product product) async {
    final updatedProduct = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddProductScreen(existingProduct: product),
      ),
    );

    // If we got back a product, update the list
    if (updatedProduct != null && updatedProduct is Product) {
      setState(() {
        final index = _allProducts.indexWhere((p) => p.id == updatedProduct.id);
        if (index != -1) {
          _allProducts[index] = updatedProduct; // Update existing
        }
      });
    }
  }

  void _sortProducts(String criteria) {
    setState(() {
      if (criteria == 'price_low') {
        _allProducts.sort((a, b) => a.price.compareTo(b.price));
      } else if (criteria == 'price_high') {
        _allProducts.sort((a, b) => b.price.compareTo(a.price));
      } else if (criteria == 'name_az') {
        _allProducts.sort((a, b) => a.name.compareTo(b.name));
      } else if (criteria == 'name_za') {
        _allProducts.sort((a, b) => b.name.compareTo(a.name));
      }
    });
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
        title: const Text("Products", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list, color: Colors.grey),
            onSelected: _sortProducts,
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'name_az', child: Text('Name A-Z')),
              const PopupMenuItem(value: 'name_za', child: Text('Name Z-A')),
              const PopupMenuItem(value: 'price_low', child: Text('Price: Low to High')),
              const PopupMenuItem(value: 'price_high', child: Text('Price: High to Low')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // --- NEW: SEARCH BAR ---
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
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

          // Category Filter Buttons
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
                      setState(() {
                        _activeCategory = cat;
                      });
                    },
                  ),
                );
              },
            ),
          ),

          // Grid of Products
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: _filteredProducts.isEmpty
                  ? _buildEmptyState() // Handle no results
                  : GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 15,
                  mainAxisSpacing: 15,
                  childAspectRatio: 0.75,
                ),
                itemCount: _filteredProducts.length,
                itemBuilder: (context, index) {
                  final product = _filteredProducts[index];
                  return GestureDetector(
                    onTap: () => _editProduct(product),
                    child: _buildProductCard(product),
                  );
                },
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF4A344D),
        onPressed: () async {
          final newProduct = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddProductScreen()),
          );

          if (newProduct != null && newProduct is Product) {
            setState(() {
              _allProducts.add(newProduct); // Add new
            });
          }
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  // --- EMPTY STATE UI ---
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          const Text(
            "No products found",
            style: TextStyle(fontSize: 18, color: Colors.grey, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(Product product) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Stack(
            children: [
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(15),
                ),
                // FIX IS HERE: Check 'product.imagePath', not '_selectedImagePath'
                child: product.imagePath != null
                    ? ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: kIsWeb
                      ? Image.network(
                    product.imagePath!, // On Web, the path is a blob URL
                    fit: BoxFit.cover,
                    errorBuilder: (c, e, s) => const Icon(Icons.broken_image, size: 50, color: Colors.grey),
                  )
                      : Image.file(
                    File(product.imagePath!), // On Mobile, it's a File
                    fit: BoxFit.cover,
                    errorBuilder: (c, e, s) => const Icon(Icons.broken_image, size: 50, color: Colors.grey),
                  ),
                )
                    : const Center(child: Icon(Icons.image, size: 50, color: Colors.grey)),
              ),
              Positioned(
                top: 5,
                right: 5,
                child: GestureDetector(
                  onTap: () => _confirmDelete(context, product),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.white70,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
            product.category.toUpperCase(),
            style: TextStyle(color: Colors.grey[600], fontSize: 10, fontWeight: FontWeight.bold)
        ),
        Text(
          product.name,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        Text(
            "RM${product.price.toStringAsFixed(2)}",
            style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)
        ),
      ],
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}