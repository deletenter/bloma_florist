import 'package:flutter/material.dart';
import '/src/data/product_model.dart'; // Adjusted path to standard relative import

class AddProductScreen extends StatefulWidget {
  // If this is null, we are ADDING. If it has data, we are EDITING.
  final Product? existingProduct;

  const AddProductScreen({super.key, this.existingProduct});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();

  final List<String> _categories = ['Bouquet', 'Gift Box', 'Single Flower', 'Custom'];
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    // 1. Logic for Update: Pre-fill controllers if we are editing an existing product
    if (widget.existingProduct != null) {
      _nameController.text = widget.existingProduct!.name;
      _priceController.text = widget.existingProduct!.price.toString();
      _selectedCategory = widget.existingProduct!.category;
    }
  }

  // 2. The CRUD Function (Handles both Create and Update logic)
  void _handlePublish() {
    if (_nameController.text.isEmpty || _priceController.text.isEmpty || _selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill in all fields")),
      );
      return;
    }

    if (widget.existingProduct == null) {
      // Logic for CREATE (C in CRUD)
      final newProduct = Product(
        id: DateTime.now().toString(),
        name: _nameController.text,
        price: double.parse(_priceController.text),
        category: _selectedCategory!,
      );
      print("Creating: ${newProduct.name}");
    } else {
      // Logic for UPDATE (U in CRUD)
      print("Updating ID: ${widget.existingProduct!.id}");
      // Your peers will use Firebase: collection.doc(id).update(...)
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    // 3. UI logic: Change text based on whether we are adding or editing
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
            // Image Box
            Container(
              height: 150,
              width: double.infinity,
              decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(15)
              ),
              child: const Icon(Icons.add_a_photo, size: 40, color: Colors.grey),
            ),
            const SizedBox(height: 20),

            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: "Product Name"),
            ),
            const SizedBox(height: 15),

            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                  labelText: "Select Category",
                  border: OutlineInputBorder()
              ),
              value: _selectedCategory,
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
                child: Text(
                    isEditing ? "Update Changes" : "Publish Product",
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    // Clean up controllers when the screen is closed
    _nameController.dispose();
    _priceController.dispose();
    super.dispose();
  }
}