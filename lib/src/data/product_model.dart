class Product {
  final String id;
  final String name;
  final String category;
  final double price;
  final String? imagePath;
  bool isAvailable; // Not final, so we can toggle it locally if needed

  Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    this.imagePath,
    this.isAvailable = true,
  });

  // --- For The Firebase ---

  // 1. Convert Firebase Document to a Product Object
  factory Product.fromFirestore(Map<String, dynamic> data, String documentId) {
    return Product(
      id: documentId,
      name: data['name'] ?? 'No Name',
      category: data['category'] ?? 'Uncategorized',
      price: (data['price'] ?? 0.0).toDouble(),
      imagePath: data['imageUrl'] ?? '',
      // --- THE FIX IS HERE ---
      // We must read the value from Firebase. If it's missing, default to true.
      isAvailable: data['isAvailable'] ?? true,
    );
  }

  // 2. Convert Product Object back to a Map to save to Firebase
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'category': category,
      'price': price,
      'imageUrl': imagePath,
      'isAvailable': isAvailable, // Ensure we save this too
    };
  }
}