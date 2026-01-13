import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_paypal_payment_checkout_v2/flutter_paypal_payment_checkout_v2.dart';
import 'package:bloma_florist/services/database_service.dart'; // <--- 1. IMPORT THIS

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});

  static String routeName = "/CheckoutScreen";

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Checkout")),
        body: const Center(child: Text("Please log in to continue.")),
      );
    }

    final uid = user.uid;
    final itemsQuery = FirebaseFirestore.instance
        .collection('carts')
        .doc(uid)
        .collection('items');

    return Scaffold(
      appBar: AppBar(
        title: const Text("Checkout", style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: itemsQuery.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text("Error: ${snapshot.error}"));
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) return const Center(child: Text("Your cart is empty."));

          // Calculate Total
          double total = 0;
          for (final d in docs) {
            final data = d.data() as Map<String, dynamic>;
            final price = (data['price'] as num?)?.toDouble() ?? 0.0;
            final qty = (data['quantity'] as num?)?.toInt() ?? 1;
            total += price * qty;
          }

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    children: docs.map((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      return ListTile(
                        title: Text(data['name'] ?? 'Unknown', style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text("RM ${(data['price'] ?? 0).toString()} x ${data['quantity'] ?? 1}"),
                        trailing: Text("RM ${((data['price'] ?? 0) * (data['quantity'] ?? 1)).toStringAsFixed(2)}"),
                      );
                    }).toList(),
                  ),
                ),
                const Divider(),
                Row(
                  children: [
                    const Text("Total Amount", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const Spacer(),
                    Text("RM ${total.toStringAsFixed(2)}", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green)),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () => _startPayPalCheckout(context: context, uid: uid, cartDocs: docs),
                    child: const Text("Pay with PayPal"),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  static Future<void> _startPayPalCheckout({
    required BuildContext context,
    required String uid,
    required List<QueryDocumentSnapshot> cartDocs,
  }) async {
    // 1. Split Orders First
    late final List<String> orderIds;
    try {
      orderIds = await _createSplitOrdersAndClearCart(uid: uid, cartDocs: cartDocs);
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
      return;
    }

    // 2. Prepare PayPal Data
    const currency = 'MYR';
    final items = _buildPayPalItems(cartDocs: cartDocs, currency: currency);

    // Calculate total as a double
    final itemTotal = items.fold<double>(0, (sum, it) => sum + (it.unitAmount * it.quantity));

    final orderRequest = PayPalOrderRequestV2(
      intent: PayPalOrderIntentV2.capture,
      paymentSource: PayPalPaymentSourceV2(
        paymentMethodPreference: PayPalPaymentMethodPreferenceV2.immediatePaymentRequired,
        shippingPreference: PayPalShippingPreferenceV2.noShipping,
      ),
      purchaseUnits: [
        PayPalPurchaseUnitV2(
          amount: PayPalAmountV2(
            currency: currency,
            value: itemTotal,
            itemTotal: itemTotal,
            taxTotal: 0.0,
          ),
          items: items,
        ),
      ],
    );

    // 3. Open PayPal
    if (!context.mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (paypalContext) => PaypalCheckoutView(
          version: PayPalApiVersion.v2,
          sandboxMode: true,
          clientId: "AbY9qpCL87Xv-I1GCm16yW5wWo-mcrAorMSBgsEE5LLYSPsGdrjYM7dIxWrfHlZ59wR3gWjbsd9Tg0Fv",
          secretKey: "EDvnpHhrHZiB9_ssp2LQ2hyDWvh1M_XoJUB0anaWcbKyqMEEJFgmKM1hVYlLckGWTnIz7MYMZFOd4wCo",

          getAccessToken: null,
          approvalUrl: null,

          payPalOrder: orderRequest,

          onUserPayment: (success, payment) async {
            // A. Update Order Status to PAID
            await _updateAllOrdersStatus(orderIds: orderIds, status: 'paid', extra: {'paypalPayment': payment});

            // --- 2. NEW LOGIC: Decrease Stock ---
            final dbService = DatabaseService();
            for (var doc in cartDocs) {
              final data = doc.data() as Map<String, dynamic>;
              // Use productId if available, otherwise fallback to doc.id
              String productId = (data['productId'] ?? doc.id).toString();
              int qty = (data['quantity'] as num?)?.toInt() ?? 1;

              // Call the function in DatabaseService
              await dbService.decreaseStock(productId, qty);
            }
            // ------------------------------------

            if (paypalContext.mounted) {
              Navigator.pop(paypalContext); // Close PayPal
              Navigator.pop(paypalContext); // Close Checkout
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Payment Successful!")));
            }
            return const Right(null);
          },
          onCancel: () async {
            await _updateAllOrdersStatus(orderIds: orderIds, status: 'cancelled');
            if (paypalContext.mounted) Navigator.pop(paypalContext);
          },
          onError: (error) async {
            await _updateAllOrdersStatus(orderIds: orderIds, status: 'failed', extra: {'error': error.message});
            if (paypalContext.mounted) Navigator.pop(paypalContext);
          },
        ),
      ),
    );
  }

  // --- Logic: Split items by merchant ---
  static Future<List<String>> _createSplitOrdersAndClearCart({
    required String uid,
    required List<QueryDocumentSnapshot> cartDocs,
  }) async {
    final db = FirebaseFirestore.instance;
    final batch = db.batch();
    List<String> createdIds = [];

    // Group Items by Merchant ID
    Map<String, List<Map<String, dynamic>>> merchantGroups = {};

    for (var doc in cartDocs) {
      final data = doc.data() as Map<String, dynamic>;
      final merchantId = (data['merchantId'] ?? 'unknown_merchant').toString();

      final itemMap = {
        'productId': (data['productId'] ?? doc.id).toString(),
        'name': (data['name'] ?? 'Unknown').toString(),
        'price': (data['price'] as num?)?.toDouble() ?? 0.0,
        'quantity': (data['quantity'] as num?)?.toInt() ?? 1,
        'imageUrl': (data['imageUrl'] ?? '').toString(),
      };

      if (!merchantGroups.containsKey(merchantId)) {
        merchantGroups[merchantId] = [];
      }
      merchantGroups[merchantId]!.add(itemMap);
    }

    // Create One Order Document Per Merchant
    merchantGroups.forEach((merchantId, items) {
      final orderRef = db.collection('orders').doc();
      createdIds.add(orderRef.id);

      double merchantTotal = items.fold(0, (sum, item) => sum + (item['price'] * item['quantity']));

      batch.set(orderRef, {
        'orderId': orderRef.id,
        'uid': uid,
        'merchantId': merchantId,
        'customerName': "My Customer",
        'items': items,
        'totalAmount': merchantTotal,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
        'paymentMethod': 'paypal',
      });
    });

    // Delete Cart Items
    for (final doc in cartDocs) {
      batch.delete(doc.reference);
    }

    await batch.commit();

    return createdIds;
  }

  static Future<void> _updateAllOrdersStatus({
    required List<String> orderIds,
    required String status,
    Map<String, dynamic>? extra,
  }) async {
    final db = FirebaseFirestore.instance;
    final batch = db.batch();

    for (String id in orderIds) {
      final ref = db.collection('orders').doc(id);
      batch.update(ref, {
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
        if (extra != null) ...extra,
      });
    }

    await batch.commit();
  }

  static List<PaypalTransactionV2Item> _buildPayPalItems({
    required List<QueryDocumentSnapshot> cartDocs,
    required String currency,
  }) {
    return cartDocs.map((d) {
      final data = d.data() as Map<String, dynamic>;
      final name = (data['name'] ?? 'Item').toString();

      return PaypalTransactionV2Item(
        name: name,
        quantity: (data['quantity'] as num?)?.toInt() ?? 1,
        unitAmount: (data['price'] as num?)?.toDouble() ?? 0.0,
        currency: currency,
        sku: d.id,
        description: name,
        category: PayPalItemCategoryV2.physicalGoods,
      );
    }).toList();
  }
}