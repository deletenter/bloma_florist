import 'dart:io'; // Needed for File
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:bloma_florist/src/features/image_helper.dart';
import 'package:bloma_florist/src/data/product_model.dart';

class AddProductScreen extends StatefulWidget {
  final Product? existingProduct;
  const AddProductScreen({super.key, this.existingProduct});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final ImageHelper _imageHelper = ImageHelper(); // Initialize Helper

  final List<String> _categories = ['Bouquet', 'Gift Box', 'Single Flower', 'Custom'];
  String? _selectedCategory;
  String? _selectedImagePath; // Store the path here

  @override
  void initState() {
    super.initState();
    if (widget.existingProduct != null) {
      _nameController.text = widget.existingProduct!.name;
      _priceController.text = widget.existingProduct!.price.toString();
      _selectedCategory = widget.existingProduct!.category;
      _selectedImagePath = widget.existingProduct!.imagePath; // Load existing image
    }
  }

  // 1. Function to Pick Image
  Future<void> _pickImage() async {
    final String? path = await _imageHelper.pickImageFromGallery();
    if (path != null) {
      setState(() {
        _selectedImagePath = path;
      });
    }
  }

  // 2. The CRUD Function
  void _handlePublish() {
    if (_nameController.text.isEmpty || _priceController.text.isEmpty || _selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill in all fields")),
      );
      return;
    }

    final newProduct = Product(
      id: widget.existingProduct?.id ?? DateTime.now().toString(), // Keep ID if editing
      name: _nameController.text,
      price: double.parse(_priceController.text),
      category: _selectedCategory!,
      imagePath: _selectedImagePath, // Save the image path
    );

    // 3. Return the Data to the Previous Screen
    Navigator.pop(context, newProduct);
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
            // IMAGE PICKER UI
            GestureDetector(
              onTap: _pickImage, // Click to pick
              child: Container(
                height: 150,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: _selectedImagePath == null
                    ? const Icon(Icons.add_a_photo, size: 40, color: Colors.grey)
                    : ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  // Determine if it's a File (Phone) or Network (if you had backend)
                  // For now, we assume local file path
                  child: kIsWeb
                      ? Image.network(
                    _selectedImagePath!, // On Web, the path is a blob URL
                    fit: BoxFit.cover,
                    errorBuilder: (c, e, s) => const Icon(Icons.broken_image, size: 40),
                  )
                      : Image.file(
                    File(_selectedImagePath!), // On Mobile, it's a real file
                    fit: BoxFit.cover,
                    errorBuilder: (c, e, s) => const Icon(Icons.broken_image, size: 40),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            const Text("Tap to add photo", style: TextStyle(color: Colors.grey, fontSize: 12)),

            const SizedBox(height: 20),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: "Product Name"),
            ),
            const SizedBox(height: 15),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: "Select Category", border: OutlineInputBorder()),
              initialValue: _selectedCategory,
              items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (val) => setState(() => _selectedCategory = val),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _priceController,
              decoration: const InputDecoration(labelText: "Price (RM)"),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _handlePublish,
                style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4A344D),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
                ),
                child: Text(isEditing ? "Update Changes" : "Publish Product",
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}