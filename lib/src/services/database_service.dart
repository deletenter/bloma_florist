import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:bloma_florist/src/data/product_model.dart';
import 'package:bloma_florist/src/data/order_model.dart';

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Collection References
  CollectionReference get _productsRef => _db.collection('products');
  CollectionReference get _ordersRef => _db.collection('orders');

  // --- INVENTORY METHODS ---
  Stream<List<Product>> getInventoryStream() {
    return _productsRef.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        // FIX: Use fromFirestore, not fromMap
        return Product.fromFirestore(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
      }).toList();
    });
  }

  // Add Product
  Future<void> addProduct(Product product) async {
    await _productsRef.add(product.toFirestore());
  }

  // Update Product
  Future<void> updateProduct(Product product) async {
    await _productsRef.doc(product.id).update(product.toFirestore());
  }

  // Delete Product
  Future<void> deleteProduct(String productId) async {
    await _productsRef.doc(productId).delete();
  }

  // --- ORDER METHODS ---
  Stream<List<OrderModel>> getOrdersStream() {
    return _ordersRef.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return OrderModel(
          orderId: doc.id,
          customerName: data['customerName'] ?? 'Unknown',
          items: List<String>.from(data['items'] ?? []),
          totalAmount: (data['totalAmount'] ?? 0.0).toDouble(),
          status: OrderStatus.values.firstWhere(
                (e) => e.name == data['status'],
            orElse: () => OrderStatus.pending,
          ),
        );
      }).toList();
    });
  }
}