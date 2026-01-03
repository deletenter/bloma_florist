import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:bloma_florist/src/data/product_model.dart';
import 'package:bloma_florist/src/data/order_model.dart';

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Collection References
  CollectionReference get _productsRef => _db.collection('products');
  CollectionReference get _ordersRef => _db.collection('orders');

  // --- INVENTORY READ (Stream) ---
  Stream<List<Product>> getInventoryStream() {
    return _productsRef.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return Product.fromFirestore(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
      }).toList();
    });
  }

  // --- INVENTORY ACTIONS ---

  // 1. Add Product
  Future<void> addProduct(Product product) async {
    await _productsRef.add(product.toFirestore());
  }

  // 2. Update Product (Full Edit)
  Future<void> updateProduct(Product product) async {
    await _productsRef.doc(product.id).update(product.toFirestore());
  }

  // 3. Toggle Availability (For Inventory Switch) <--- THIS WAS MISSING
  Future<void> updateProductAvailability(String id, bool isAvailable) async {
    await _productsRef.doc(id).update({
      'isAvailable': isAvailable,
    });
  }

  // 4. Delete Product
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