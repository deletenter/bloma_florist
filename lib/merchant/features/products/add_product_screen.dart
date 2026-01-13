import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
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
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _stockController = TextEditingController();

  final ImageHelper _imageHelper = ImageHelper();

  final List<String> _categories = ['Bouquet', 'Gift Box', 'Single Flower', 'Custom'];
  String? _selectedCategory;
  String? _selectedImagePath;
  bool _isLoading = false;

  // Theme Constants
  final Color brandColor = const Color(0xFF4A344D);
  final Color bgColor = const Color(0xFFFDFBF7);

  @override
  void initState() {
    super.initState();
    if (widget.existingProduct != null) {
      _nameController.text = widget.existingProduct!.name;
      _priceController.text = widget.existingProduct!.price.toString();
      _descController.text = widget.existingProduct!.description;
      _stockController.text = widget.existingProduct!.stock.toString();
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
    if (_nameController.text.isEmpty ||
        _priceController.text.isEmpty ||
        _stockController.text.isEmpty ||
        _selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Please fill in all required fields", style: GoogleFonts.lato()),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() => _isLoading = true);

    try {
      String finalImageString = widget.existingProduct?.imagePath ?? '';

      if (_selectedImagePath != null) {
        bool isUrl = _selectedImagePath!.startsWith('http');
        bool isBase64 = _selectedImagePath!.startsWith('data:');

        if (!isUrl && !isBase64) {
          final converted = await _convertImageToBase64(_selectedImagePath!);
          if (converted != null) {
            finalImageString = converted;
          }
        } else {
          finalImageString = _selectedImagePath!;
        }
      }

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
      return Center(
        child: Text("Tap to upload image",
            style: GoogleFonts.lato(color: Colors.grey[400], fontSize: 14)
        ),
      );
    }

    ImageProvider imageProvider;
    if (_selectedImagePath!.startsWith('data:')) {
      imageProvider = MemoryImage(base64Decode(_selectedImagePath!.split(',').last));
    } else if (_selectedImagePath!.startsWith('http')) {
      imageProvider = NetworkImage(_selectedImagePath!);
    } else if (kIsWeb) {
      imageProvider = NetworkImage(_selectedImagePath!);
    } else {
      imageProvider = FileImage(File(_selectedImagePath!));
    }

    return Image(image: imageProvider, fit: BoxFit.cover, errorBuilder: (_,__,___) => const Icon(Icons.broken_image));
  }

  @override
  Widget build(BuildContext context) {
    bool isEditing = widget.existingProduct != null;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text(
          isEditing ? "Edit Product" : "New Product",
          style: GoogleFonts.playfairDisplay(color: brandColor, fontWeight: FontWeight.bold, fontSize: 22),
        ),
        centerTitle: true,
        backgroundColor: bgColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.close, color: brandColor),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- CLEAN IMAGE PICKER ---
            Center(
              child: GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    // Shadow only, NO BorderSide
                    boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4))],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: _buildDisplayImage(),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 40),

            // --- MINIMAL FORM FIELDS ---
            _buildMinimalField(controller: _nameController, label: "Product Name"),
            const SizedBox(height: 20),

            // --- CLEAN DROPDOWN (Fixed Border Issue) ---
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4))],
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButtonFormField<String>(
                  // FIX: Explicitly disable ALL border states
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                  hint: Text("Category", style: GoogleFonts.lato(color: Colors.grey[400])),
                  value: _selectedCategory,
                  items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c, style: GoogleFonts.lato()))).toList(),
                  onChanged: (val) => setState(() => _selectedCategory = val),
                  icon: Icon(Icons.keyboard_arrow_down, color: Colors.grey[400]),
                ),
              ),
            ),

            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: _buildMinimalField(controller: _priceController, label: "Price", isNumber: true),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: _buildMinimalField(controller: _stockController, label: "Stock", isNumber: true),
                ),
              ],
            ),

            const SizedBox(height: 20),

            _buildMinimalField(controller: _descController, label: "Description", maxLines: 4),

            const SizedBox(height: 50),

            // --- CLEAN BUTTON ---
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _handlePublish,
                style: ElevatedButton.styleFrom(
                  backgroundColor: brandColor,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                  isEditing ? "Save Changes" : "Publish",
                  style: GoogleFonts.lato(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMinimalField({
    required TextEditingController controller,
    required String label,
    bool isNumber = false,
    int maxLines = 1,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        // Shadow only, no BorderSide
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: isNumber ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
        style: GoogleFonts.lato(fontSize: 16, color: Colors.black87),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.lato(color: Colors.grey[400]),
          alignLabelWithHint: true,
          // FIX: Explicitly disable ALL border states
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
    );
  }
}