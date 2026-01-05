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

          // Compute total
          double total = 0;
          for (final d in docs) {
            final data = d.data() as Map<String, dynamic>;
            final price = (data['price'] ?? 0 as num).toDouble();
            final qty = (data['quantity'] ?? 1 as num).toInt();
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
                      final price = (data['price'] ?? 0 as num).toDouble();
                      final qty = (data['quantity'] ?? 1 as num).toInt();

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
                      "USD ${total.toStringAsFixed(2)}",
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
                      await _payWithPayPal(
                        context: context,
                        uid: uid,
                        cartDocs: docs,
                        totalAmount: total,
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

  static Future<void> _payWithPayPal({
    required BuildContext context,
    required String uid,
    required List<QueryDocumentSnapshot> cartDocs,
    required double totalAmount,
  }) async {
    // Choose currency:
    // If your PayPal setup supports MYR, use 'MYR'. Otherwise use 'USD' for sandbox.
    const currency = 'MYR';

    // Build items for PayPal (minimal required fields)
    final items = cartDocs.map((d) {
      final data = d.data() as Map<String, dynamic>;
      final name = (data['name'] ?? '') as String;
      final price = (data['price'] ?? 0 as num).toDouble();
      final qty = (data['quantity'] ?? 1 as num).toInt();
      final productid = (data['productid'] ?? '') as String;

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

    // Item total should match sum(items)
    final itemTotal = items.fold<double>(
      0,
      (sum, it) => sum + (it.unitAmount * it.quantity),
    );

    final order = PayPalOrderRequestV2(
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
        builder: (context) => PaypalCheckoutView(
          version: PayPalApiVersion.v2,
          sandboxMode: true,
          getAccessToken: null,
          approvalUrl: null,
          clientId:
              "AbY9qpCL87Xv-I1GCm16yW5wWo-mcrAorMSBgsEE5LLYSPsGdrjYM7dIxWrfHlZ59wR3gWjbsd9Tg0Fv",
          secretKey:
              "EDvnpHhrHZiB9_ssp2LQ2hyDWvh1M_XoJUB0anaWcbKyqMEEJFgmKM1hVYlLckGWTnIz7MYMZFOd4wCo",
          payPalOrder: order,
          onUserPayment: (success, payment) async {
            // Payment approved + captured (success contains capture data)
            await _createOrderAndClearCart(uid: uid, cartDocs: cartDocs);

            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Payment successful. Order placed."),
                ),
              );
              Navigator.pop(context); // close PayPal view
              Navigator.pop(context); // back from checkout
            }
            return const Right<PayPalErrorModel, dynamic>(null);
          },
          onError: (error) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("PayPal error: ${error.message}")),
              );
              Navigator.pop(context);
            }
          },
          onCancel: () {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Payment cancelled.")),
              );
              Navigator.pop(context);
            }
          },
        ),
      ),
    );
  }

  static Future<void> _createOrderAndClearCart({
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

    await db.collection('orders').add({
      'uid': uid,
      'items': items,
      'status': 'paid',
      'createdAt': FieldValue.serverTimestamp(),
    });

    final batch = db.batch();
    for (final d in cartDocs) {
      batch.delete(db.collection('product cart').doc(d.id));
    }
    await batch.commit();
  }
}
