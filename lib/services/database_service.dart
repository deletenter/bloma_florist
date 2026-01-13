import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:bloma_florist/data/product_model.dart';
import 'package:bloma_florist/data/order_model.dart';

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  // This variable is now correctly used by the functions below
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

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
        .where('merchantId', isEqualTo: user.uid)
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

  // --- ORDER ACTIONS ---
  Future<void> updateOrderStatus(String orderId, OrderStatus newStatus) async {
    await _ordersRef.doc(orderId).update({
      'status': newStatus.name, // Saves as string like "preparing"
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // --- ORDER METHODS (Filtered) ---
  Stream<List<OrderModel>> getOrdersStream() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return Stream.value([]);

    return _ordersRef
        .where('merchantId', isEqualTo: user.uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return OrderModel.fromFirestore(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    });
  }

  // --- STOCK MANAGEMENT (Moved INSIDE the class) ---
  Future<void> decreaseStock(String productId, int quantityBought) async {
    final docRef = _firestore.collection('products').doc(productId);

    try {
      await _firestore.runTransaction((transaction) async {
        DocumentSnapshot snapshot = await transaction.get(docRef);

        if (!snapshot.exists) {
          throw Exception("Product does not exist!");
        }

        int currentStock = snapshot.get('stock');
        int newStock = currentStock - quantityBought;

        if (newStock >= 0) {
          transaction.update(docRef, {'stock': newStock});
        }
      });
      print("Stock updated for $productId");
    } catch (e) {
      print("Failed to update stock: $e");
    }
  }
}