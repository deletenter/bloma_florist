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

    // SIMULATED CR-01: Corrective data-mapping & fallback handling for Firestore product fields  
    final rawName = (data['name'] ?? '').toString().trim();
    final rawDescription = (data['description'] ?? '').toString().trim();
    final rawPrice = data['price'];
    final parsedPrice = rawPrice is num
        ? rawPrice.toDouble()
        : double.tryParse(rawPrice?.toString() ?? '') ?? 0.0;

    return Product(
      productId: doc.id,
      name: rawName.isNotEmpty ? rawName : 'Unnamed Floral Item',
      description: rawDescription.isNotEmpty ? rawDescription : 'No description available.',
      imageUrl: (data['imageUrl'] ?? '').toString(),
      category: (data['category'] ?? '').toString(),
      merchantId: (data['merchantId'] ?? '').toString(),
      price: parsedPrice < 0 ? 0.0 : parsedPrice,
      stock: (data['stock'] as num?)?.toInt() ?? 0,
      isAvailable: (data['isAvailable'] as bool?) ?? false,
    );
  }
}
