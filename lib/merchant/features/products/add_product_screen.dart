import 'dart:convert'; // Required for Base64
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'; // For kIsWeb
import 'package:firebase_auth/firebase_auth.dart'; // <--- 1. NEW IMPORT
import 'package:bloma_florist/merchant/features/image_helper.dart';
import 'package:bloma_florist/data/product_model.dart';
import 'package:bloma_florist/services/database_service.dart';

class AddProductScreen extends StatefulWidget {
  final Product? existingProduct;
  const AddProductScreen({super.key, this.existingProduct});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final DatabaseService _dbService = DatabaseService();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _descController = TextEditingController(); // <--- 2. NEW
  final TextEditingController _stockController = TextEditingController(); // <--- 2. NEW

  final ImageHelper _imageHelper = ImageHelper();

  final List<String> _categories = ['Bouquet', 'Gift Box', 'Single Flower', 'Custom'];
  String? _selectedCategory;
  String? _selectedImagePath;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.existingProduct != null) {
      _nameController.text = widget.existingProduct!.name;
      _priceController.text = widget.existingProduct!.price.toString();
      _descController.text = widget.existingProduct!.description; // Load desc
      _stockController.text = widget.existingProduct!.stock.toString(); // Load stock
      _selectedCategory = widget.existingProduct!.category;
      _selectedImagePath = widget.existingProduct!.imagePath;
    }
  }

  Future<void> _pickImage() async {
    final String? path = await _imageHelper.pickImageFromGallery();
    if (path != null) {
      setState(() => _selectedImagePath = path);
    }
  }

  Future<String?> _convertImageToBase64(String path) async {
    try {
      final bytes = await File(path).readAsBytes();
      String base64String = base64Encode(bytes);
      return 'data:image/jpeg;base64,$base64String';
    } catch (e) {
      debugPrint("Error converting image: $e");
      return null;
    }
  }

  Future<void> _handlePublish() async {
    // 1. Validation
    if (_nameController.text.isEmpty ||
        _priceController.text.isEmpty ||
        _stockController.text.isEmpty ||
        _selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill in all required fields")),
      );
      return;
    }

    // 2. Get Merchant ID
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() => _isLoading = true);

    try {
      // --- IMAGE LOGIC FIX STARTS HERE ---
      String finalImageString = widget.existingProduct?.imagePath ?? '';

      // Check if user selected a NEW image
      if (_selectedImagePath != null) {
        bool isUrl = _selectedImagePath!.startsWith('http');
        bool isBase64 = _selectedImagePath!.startsWith('data:');

        // Only convert if it is NOT a URL and NOT Base64 (meaning it's a local file)
        if (!isUrl && !isBase64) {
          final converted = await _convertImageToBase64(_selectedImagePath!);
          if (converted != null) {
            finalImageString = converted;
          }
        } else {
          // If it's already a URL or Base64, just keep it
          finalImageString = _selectedImagePath!;
        }
      }
      // --- IMAGE LOGIC FIX ENDS HERE ---

      final newProduct = Product(
        id: widget.existingProduct?.id ?? '',
        merchantId: user.uid,
        name: _nameController.text,
        price: double.tryParse(_priceController.text) ?? 0.0,
        category: _selectedCategory!,
        description: _descController.text,
        stock: int.tryParse(_stockController.text) ?? 0,
        imagePath: finalImageString,
      );

      if (widget.existingProduct == null) {
        await _dbService.addProduct(newProduct);
      } else {
        await _dbService.updateProduct(newProduct);
      }

      if (mounted) Navigator.pop(context);

    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Widget _buildDisplayImage() {
    if (_selectedImagePath == null || _selectedImagePath!.isEmpty) {
      return const Icon(Icons.add_a_photo, size: 40, color: Colors.grey);
    }

    // 1. Handle Base64 (Existing Image stored as text)
    if (_selectedImagePath!.startsWith('data:')) {
      return Image.memory(
        base64Decode(_selectedImagePath!.split(',').last),
        fit: BoxFit.cover,
        errorBuilder: (_,_,_) => const Icon(Icons.broken_image),
      );
    }

    // 2. Handle URL (Existing Image stored as link - THIS WAS MISSING)
    if (_selectedImagePath!.startsWith('http')) {
      return Image.network(
        _selectedImagePath!,
        fit: BoxFit.cover,
        errorBuilder: (_,_,_) => const Icon(Icons.broken_image),
      );
    }

    // 3. Handle Local File (New Image selected from Gallery)
    if (kIsWeb) {
      return Image.network(_selectedImagePath!, fit: BoxFit.cover);
    } else {
      return Image.file(
        File(_selectedImagePath!),
        fit: BoxFit.cover,
        errorBuilder: (_,_,_) => const Icon(Icons.broken_image),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isEditing = widget.existingProduct != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? "Edit Product" : "Add New Product"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // Image Picker
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: 150,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: _buildDisplayImage(),
                ),
              ),
            ),
            const SizedBox(height: 10),
            const Text("Tap to add photo", style: TextStyle(color: Colors.grey, fontSize: 12)),

            const SizedBox(height: 20),
            TextField(controller: _nameController, decoration: const InputDecoration(labelText: "Product Name")),

            const SizedBox(height: 15),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: "Select Category", border: OutlineInputBorder()),
              initialValue: _selectedCategory,
              items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (val) => setState(() => _selectedCategory = val),
            ),

            const SizedBox(height: 15),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _priceController,
                    decoration: const InputDecoration(labelText: "Price (RM)"),
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: TextField(
                    controller: _stockController,
                    decoration: const InputDecoration(labelText: "Stock Qty"),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),
            TextField(
              controller: _descController,
              decoration: const InputDecoration(
                labelText: "Description (Optional)",
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
              maxLines: 3,
            ),

            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _handlePublish,
                style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4A344D),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(isEditing ? "Update Changes" : "Publish Product",
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}