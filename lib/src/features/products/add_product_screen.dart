import 'dart:convert'; // Required for Base64
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'; // For kIsWeb
import 'package:bloma_florist/src/features/image_helper.dart';
import 'package:bloma_florist/src/data/product_model.dart';
import 'package:bloma_florist/src/services/database_service.dart';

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

  // --- HELPER: Convert Image to Text (Base64) ---
  Future<String?> _convertImageToBase64(String path) async {
    try {
      final bytes = await File(path).readAsBytes();
      String base64String = base64Encode(bytes);
      // Header is required for the image to display correctly later
      return 'data:image/jpeg;base64,$base64String';
    } catch (e) {
      print("Error converting image: $e");
      return null;
    }
  }

  Future<void> _handlePublish() async {
    if (_nameController.text.isEmpty || _priceController.text.isEmpty || _selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill in all fields")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // 1. Determine Image String
      String? finalImageString = widget.existingProduct?.imagePath;

      // If user picked a NEW image (local file), convert it to Base64
      if (_selectedImagePath != null && !_selectedImagePath!.startsWith('data:')) {
        finalImageString = await _convertImageToBase64(_selectedImagePath!);
      }

      final newProduct = Product(
        id: widget.existingProduct?.id ?? '',
        name: _nameController.text,
        price: double.tryParse(_priceController.text) ?? 0.0,
        category: _selectedCategory!,
        imagePath: finalImageString, // Save the huge text string
      );

      // 2. Save to Database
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

  // --- SAFE IMAGE DISPLAY ---
  Widget _buildDisplayImage() {
    if (_selectedImagePath == null) {
      return const Icon(Icons.add_a_photo, size: 40, color: Colors.grey);
    }
    if (_selectedImagePath!.startsWith('data:')) {
      // It is Base64 (Existing Product)
      return Image.memory(
        base64Decode(_selectedImagePath!.split(',').last),
        fit: BoxFit.cover,
        errorBuilder: (_,__,___) => const Icon(Icons.broken_image),
      );
    }
    // It is Local File (New Selection)
    if (kIsWeb) {
      return Image.network(_selectedImagePath!, fit: BoxFit.cover);
    } else {
      return Image.file(File(_selectedImagePath!), fit: BoxFit.cover);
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
              value: _selectedCategory,
              items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (val) => setState(() => _selectedCategory = val),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _priceController,
              decoration: const InputDecoration(labelText: "Price (RM)"),
              keyboardType: TextInputType.numberWithOptions(decimal: true),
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