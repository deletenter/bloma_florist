import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_paypal_payment_checkout_v2/flutter_paypal_payment_checkout_v2.dart';
import 'package:dartz/dartz.dart';

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});

  static String routeName = "/CheckoutScreen";

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text(
            "Checkout",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
        ),
        body: const Center(child: Text("Please log in to continue.")),
      );
    }

    final uid = user.uid;

    final cartQuery = FirebaseFirestore.instance
        .collection('product cart')
        .where('uid', isEqualTo: uid);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Checkout",
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: cartQuery.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) {
            return const Center(child: Text("Your cart is empty."));
          }

          // Compute total (MYR)
          double total = 0;
          for (final d in docs) {
            final data = d.data() as Map<String, dynamic>;
            final price = ((data['price'] ?? 0) as num).toDouble();
            final qty = ((data['quantity'] ?? 1) as num).toInt();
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
                      final name = (data['name'] ?? '') as String;
                      final price = ((data['price'] ?? 0) as num).toDouble();
                      final qty = ((data['quantity'] ?? 1) as num).toInt();

                      return ListTile(
                        title: Text(
                          name,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text("RM ${price.toStringAsFixed(2)} × $qty"),
                        trailing: Text(
                          "RM ${(price * qty).toStringAsFixed(2)}",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const Divider(height: 24),
                Row(
                  children: [
                    const Text("Total", style: TextStyle(fontSize: 16)),
                    const Spacer(),
                    Text(
                      "RM ${total.toStringAsFixed(2)}",
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () async {
                      await _startPayPalCheckout(
                        context: context,
                        uid: uid,
                        cartDocs: docs.cast<QueryDocumentSnapshot>(),
                      );
                    },
                    child: const Text(
                      "Pay with PayPal",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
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
    // Step 1 + 3: Create pending order AND clear cart atomically
    late final String orderId;
    try {
      orderId = await _createPendingOrderAndClearCart(
        uid: uid,
        cartDocs: cartDocs,
      );
    } on FirebaseException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Firestore error: ${e.code}")));
      }
      return;
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error: $e")));
      }
      return;
    }

    // Step 2: Open PayPal
    const currency = 'MYR';
    final items = _buildPayPalItems(cartDocs: cartDocs, currency: currency);

    final itemTotal = items.fold<double>(
      0,
      (sum, it) => sum + (it.unitAmount * it.quantity),
    );

    final orderRequest = PayPalOrderRequestV2(
      intent: PayPalOrderIntentV2.capture,
      paymentSource: PayPalPaymentSourceV2(
        paymentMethodPreference:
            PayPalPaymentMethodPreferenceV2.immediatePaymentRequired,
        shippingPreference: PayPalShippingPreferenceV2.noShipping,
      ),
      purchaseUnits: [
        PayPalPurchaseUnitV2(
          amount: PayPalAmountV2(
            currency: currency,
            value: double.parse(itemTotal.toStringAsFixed(2)),
            itemTotal: double.parse(itemTotal.toStringAsFixed(2)),
            taxTotal: 0.0,
          ),
          items: items,
        ),
      ],
    );

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (paypalContext) => PaypalCheckoutView(
          version: PayPalApiVersion.v2,
          sandboxMode: true,

          // Leave these null if the package handles token internally.
          getAccessToken: null,
          approvalUrl: null,

          // NOTE: Do NOT hardcode these in production (use secure backend/env).
          clientId:
              "AbY9qpCL87Xv-I1GCm16yW5wWo-mcrAorMSBgsEE5LLYSPsGdrjYM7dIxWrfHlZ59wR3gWjbsd9Tg0Fv",
          secretKey:
              "EDvnpHhrHZiB9_ssp2LQ2hyDWvh1M_XoJUB0anaWcbKyqMEEJFgmKM1hVYlLckGWTnIz7MYMZFOd4wCo",

          payPalOrder: orderRequest,

          onUserPayment: (success, payment) async {
            await _updateOrderStatus(
              orderId: orderId,
              status: 'paid',
              extra: {
                // Store only what you need; this object can be large.
                'paypalPayment': payment,
              },
            );

            if (paypalContext.mounted) {
              ScaffoldMessenger.of(paypalContext).showSnackBar(
                const SnackBar(content: Text("Payment successful.")),
              );
              Navigator.pop(paypalContext); // close PayPal view
              Navigator.pop(paypalContext); // back from checkout
            }

            if (paypalContext.mounted) {
              ScaffoldMessenger.of(paypalContext).showSnackBar(
                const SnackBar(content: Text("Payment not completed.")),
              );
              Navigator.pop(paypalContext);
              Navigator.pop(paypalContext);
            }

            return const Right<PayPalErrorModel, dynamic>(null);
          },

          onCancel: () async {
            await _updateOrderStatus(orderId: orderId, status: 'cancelled');

            if (paypalContext.mounted) {
              ScaffoldMessenger.of(paypalContext).showSnackBar(
                const SnackBar(content: Text("Payment cancelled.")),
              );
              Navigator.pop(paypalContext);
            }
          },

          onError: (error) async {
            await _updateOrderStatus(
              orderId: orderId,
              status: 'failed',
              extra: {'errorMessage': error.message},
            );

            if (paypalContext.mounted) {
              ScaffoldMessenger.of(paypalContext).showSnackBar(
                SnackBar(content: Text("PayPal error: ${error.message}")),
              );
              Navigator.pop(paypalContext);
            }
          },
        ),
      ),
    );
  }

  // ---------- Firestore helpers ----------

  // Creates order with status "pending" AND clears cart in ONE batch commit (atomic).
  static Future<String> _createPendingOrderAndClearCart({
    required String uid,
    required List<QueryDocumentSnapshot> cartDocs,
  }) async {
    final db = FirebaseFirestore.instance;

    final items = cartDocs.map((d) {
      final data = d.data() as Map<String, dynamic>;
      return {
        'productid': data['productid'],
        'name': data['name'],
        'price': data['price'],
        'quantity': data['quantity'],
        'image': data['image'],
      };
    }).toList();

    final total = items.fold<num>(
      0,
      (sum, it) =>
          sum + ((it['price'] ?? 0) as num) * ((it['quantity'] ?? 1) as num),
    );

    final orderRef = db.collection('orders').doc();

    final batch = db.batch();

    // Create order
    batch.set(orderRef, {
      'uid': uid,
      'items': items,
      'total': total,
      'status': 'pending',
      'paymentMethod': 'paypal',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    // Clear cart immediately
    for (final d in cartDocs) {
      batch.delete(d.reference);
    }

    await batch.commit();
    return orderRef.id;
  }

  static Future<void> _updateOrderStatus({
    required String orderId,
    required String status,
    Map<String, dynamic>? extra,
  }) async {
    final db = FirebaseFirestore.instance;

    await db.collection('orders').doc(orderId).update({
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
      if (extra != null) ...extra,
    });
  }

  // ---------- PayPal items helper ----------

  static List<PaypalTransactionV2Item> _buildPayPalItems({
    required List<QueryDocumentSnapshot> cartDocs,
    required String currency,
  }) {
    return cartDocs.map((d) {
      final data = d.data() as Map<String, dynamic>;
      final name = (data['name'] ?? '') as String;
      final price = ((data['price'] ?? 0) as num).toDouble();
      final qty = ((data['quantity'] ?? 1) as num).toInt();
      final productid = (data['productid'] ?? '').toString();

      return PaypalTransactionV2Item(
        name: name,
        description: name,
        quantity: qty,
        unitAmount: price,
        currency: currency,
        category: PayPalItemCategoryV2.physicalGoods,
        sku: productid.isEmpty ? "" : productid,
      );
    }).toList();
  }
}
