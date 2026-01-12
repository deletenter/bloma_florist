import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart'; // <--- 1. NEW IMPORT
import 'package:bloma_florist/data/product_model.dart';
import 'package:bloma_florist/data/order_model.dart';

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Collection References
  CollectionReference get _productsRef => _db.collection('products');
  CollectionReference get _ordersRef => _db.collection('orders');

  // --- INVENTORY READ (Filtered) ---
  Stream<List<Product>> getInventoryStream() {
    // 1. Get Current Merchant
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return Stream.value([]); // Return empty if logged out

    // 2. Query ONLY their products
    return _productsRef
        .where('merchantId', isEqualTo: user.uid) // <--- THE PRIVACY FIX
        .snapshots()
        .map((snapshot) {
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

  // 3. Delete Product
  Future<void> deleteProduct(String productId) async {
    await _productsRef.doc(productId).delete();
  }

  // (Optional: You can delete updateProductAvailability if you use 'stock' now)

  // --- ORDER METHODS (Filtered) ---
  Stream<List<OrderModel>> getOrdersStream() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return Stream.value([]);

    return _ordersRef
        .where('merchantId', isEqualTo: user.uid) // <--- ALSO FIXED FOR ORDERS
        .orderBy('createdAt', descending: true)   // Ensure you have the Index for this!
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;

        // Safety check for OrderModel mapping
        return OrderModel(
          orderId: doc.id,
          customerName: data['customerName'] ?? 'Unknown',
          items: data['items'] is List ? List<String>.from(data['items']) : [],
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