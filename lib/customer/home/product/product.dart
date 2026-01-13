import 'package:cloud_firestore/cloud_firestore.dart';

class Product {
  final String productId;
  final String name;
  final String description;
  final String imageUrl;
  final String category;
  final String merchantId;
  final double price;
  final int stock;
  final bool isAvailable;

  Product({
    required this.productId,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.category,
    required this.merchantId,
    required this.price,
    required this.stock,
    required this.isAvailable,
  });

  factory Product.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};

    return Product(
      productId: doc.id,
      name: (data['name'] ?? '').toString(),
      description: (data['description'] ?? '').toString(),
      imageUrl: (data['imageUrl'] ?? '').toString(),
      category: (data['category'] ?? '').toString(),
      merchantId: (data['merchantId'] ?? '').toString(),
      price: (data['price'] as num?)?.toDouble() ?? 0.0,
      stock: (data['stock'] as num?)?.toInt() ?? 0,
      isAvailable: (data['isAvailable'] as bool?) ?? false,
    );
  }
}
