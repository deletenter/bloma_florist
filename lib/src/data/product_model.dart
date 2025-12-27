class Product {
  final String id;
  final String name;
  final String category;
  final double price;
  final String imageUrl;
  bool isAvailable;

  Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    this.imageUrl = '',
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
      imageUrl: data['imageUrl'] ?? '',
    );
  }

  // 2. Convert Product Object back to a Map to save to Firebase
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'category': category,
      'price': price,
      'imageUrl': imageUrl,
    };
  }
}