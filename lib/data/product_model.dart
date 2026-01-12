class Product {
  final String id;
  final String merchantId; // <--- MANDATORY: Links product to seller
  final String name;
  final String category;
  final String description; // <--- NEW: Product details
  final double price;
  final String imagePath;
  int stock; // <--- NEW: Replaces isAvailable (0 = out of stock)

  Product({
    required this.id,
    required this.merchantId, // Add to constructor
    required this.name,
    required this.category,
    required this.description,
    required this.price,
    required this.imagePath,
    required this.stock,
  });

  // 1. Convert Firebase Document to Product Object
  factory Product.fromFirestore(Map<String, dynamic> data, String documentId) {
    return Product(
      id: documentId,
      // CRITICAL: Read merchantId. Default to 'unknown' to prevent crashes on old data.
      merchantId: data['merchantId'] ?? 'unknown',
      name: data['name'] ?? 'No Name',
      category: data['category'] ?? 'Uncategorized',
      description: data['description'] ?? '',
      price: (data['price'] ?? 0.0).toDouble(),
      imagePath: data['imageUrl'] ?? '',
      stock: (data['stock'] ?? 0).toInt(),
    );
  }

  // 2. Convert Product Object to Map for Firebase
  Map<String, dynamic> toFirestore() {
    return {
      'merchantId': merchantId, // <--- Save this so we know who owns it!
      'name': name,
      'category': category,
      'description': description,
      'price': price,
      'imageUrl': imagePath,
      'stock': stock,
    };
  }

  // Helper: Logic to check if product is purchasable
  bool get isAvailable => stock > 0;
}