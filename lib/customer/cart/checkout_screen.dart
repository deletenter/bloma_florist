import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_paypal_payment_checkout_v2/flutter_paypal_payment_checkout_v2.dart';
import 'package:bloma_florist/services/database_service.dart';
import 'package:dartz/dartz.dart' as dartz;
import 'package:flutter/widgets.dart' as fw;

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  static String routeName = "/CheckoutScreen";

  @override
  fw.State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends fw.State<CheckoutScreen> {
  final TextEditingController _addressCtrl = TextEditingController();
  bool _loadingAddress = true;

  @override
  void initState() {
    super.initState();
    _prefillAddressFromUser();
  }

  @override
  void dispose() {
    _addressCtrl.dispose();
    super.dispose();
  }

  Future<void> _prefillAddressFromUser() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      if (mounted) setState(() => _loadingAddress = false);
      return;
    }

    try {
      final snap = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      final data = snap.data() as Map<String, dynamic>?;
      final address = (data?['address'] ?? '').toString();

      // Only prefill if user doc has address and user hasn't typed anything yet
      if (_addressCtrl.text.trim().isEmpty && address.isNotEmpty) {
        _addressCtrl.text = address;
      }
    } catch (_) {
      // ignore - still allow user to type address manually
    }

    if (mounted) setState(() => _loadingAddress = false);
  }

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
        title: const Text(
          "Checkout",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: itemsQuery.snapshots(),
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

          // Calculate total
          double total = 0.0;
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
                // Address (prefilled from user DB, editable)
                _loadingAddress
                    ? const LinearProgressIndicator(minHeight: 2)
                    : const SizedBox.shrink(),
                const SizedBox(height: 10),

                TextField(
                  controller: _addressCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: "Delivery Address",
                    hintText:
                        "Full address (house/unit, street, postcode, city, state)",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),

                Expanded(
                  child: ListView(
                    children: docs.map((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      final name = (data['name'] ?? 'Unknown').toString();
                      final price = (data['price'] as num?)?.toDouble() ?? 0.0;
                      final qty = (data['quantity'] as num?)?.toInt() ?? 1;
                      final lineTotal = price * qty;

                      return ListTile(
                        title: Text(
                          name,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text("RM ${price.toStringAsFixed(2)} x $qty"),
                        trailing: Text("RM ${lineTotal.toStringAsFixed(2)}"),
                      );
                    }).toList(),
                  ),
                ),

                const Divider(),

                Row(
                  children: [
                    const Text(
                      "Total Amount",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      "RM ${total.toStringAsFixed(2)}",
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () => _startPayPalCheckout(
                      context: context,
                      uid: uid,
                      cartDocs: docs.cast<QueryDocumentSnapshot>(),
                      address: _addressCtrl.text.trim(), // latest user input
                    ),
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
    required String address,
  }) async {
    final parentContext = context;
    final db = FirebaseFirestore.instance;

    // Validate address
    if (address.isEmpty) {
      ScaffoldMessenger.of(parentContext).showSnackBar(
        const SnackBar(content: Text("Please enter your delivery address.")),
      );
      return;
    }

    // 1) Save/overwrite address in user database
    await db.collection('users').doc(uid).set({
      'address': address,
      'addressUpdatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    // 2) Fetch username + email from users/{uid}
    final userSnap = await db.collection('users').doc(uid).get();
    final userData = userSnap.data() as Map<String, dynamic>?;

    final username = (userData?['name'] ?? userData?['username'] ?? 'Unknown')
        .toString();
    final email = (userData?['email'] ?? '').toString();

    // 3) Create orders (pending) + clear cart
    late final List<String> orderIds;
    try {
      orderIds = await _createSplitOrdersAndClearCart(
        uid: uid,
        cartDocs: cartDocs,
        username: username,
        email: email,
        address: address,
      );
    } catch (e) {
      if (parentContext.mounted) {
        ScaffoldMessenger.of(
          parentContext,
        ).showSnackBar(SnackBar(content: Text("Error: $e")));
      }
      return;
    }

    // 4) Prepare PayPal
    const currency = 'MYR';
    final items = _buildPayPalItems(cartDocs: cartDocs, currency: currency);

    final itemTotal = items.fold<double>(
      0.0,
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
            value: itemTotal,
            itemTotal: itemTotal,
            taxTotal: 0.0,
          ),
          items: items,
        ),
      ],
    );

    if (!parentContext.mounted) return;

    await Navigator.of(parentContext).push(
      MaterialPageRoute(
        builder: (paypalContext) => PaypalCheckoutView(
          version: PayPalApiVersion.v2,
          sandboxMode: true,
          clientId:
              "AbY9qpCL87Xv-I1GCm16yW5wWo-mcrAorMSBgsEE5LLYSPsGdrjYM7dIxWrfHlZ59wR3gWjbsd9Tg0Fv",
          secretKey:
              "EDvnpHhrHZiB9_ssp2LQ2hyDWvh1M_XoJUB0anaWcbKyqMEEJFgmKM1hVYlLckGWTnIz7MYMZFOd4wCo",
          getAccessToken: null,
          approvalUrl: null,
          payPalOrder: orderRequest,

          onUserPayment: (success, payment) async {
            await _updateAllOrdersStatus(
              orderIds: orderIds,
              status: 'paid',
              extra: {'paypalPayment': payment},
            );

            final dbService = DatabaseService();
            for (final doc in cartDocs) {
              final data = doc.data() as Map<String, dynamic>;
              final productId = (data['productId'] ?? doc.id).toString();
              final qty = (data['quantity'] as num?)?.toInt() ?? 1;
              await dbService.decreaseStock(productId, qty);
            }

            if (paypalContext.mounted) Navigator.pop(paypalContext);

            if (parentContext.mounted) {
              ScaffoldMessenger.of(parentContext).showSnackBar(
                const SnackBar(content: Text("Payment Successful!")),
              );
              Navigator.pop(parentContext);
            }

            return dartz.Right<PayPalErrorModel, dynamic>(success?.data);
          },

          onCancel: () async {
            await _updateAllOrdersStatus(
              orderIds: orderIds,
              status: 'cancelled',
            );
            if (paypalContext.mounted) Navigator.pop(paypalContext);
          },

          onError: (error) async {
            await _updateAllOrdersStatus(
              orderIds: orderIds,
              status: 'failed',
              extra: {'error': error.message},
            );
            if (paypalContext.mounted) Navigator.pop(paypalContext);
          },
        ),
      ),
    );
  }

  static Future<List<String>> _createSplitOrdersAndClearCart({
    required String uid,
    required List<QueryDocumentSnapshot> cartDocs,
    required String username,
    required String email,
    required String address,
  }) async {
    final db = FirebaseFirestore.instance;
    final batch = db.batch();
    final List<String> createdIds = [];

    final Map<String, List<Map<String, dynamic>>> merchantGroups = {};

    for (final doc in cartDocs) {
      final data = doc.data() as Map<String, dynamic>;
      final merchantId = (data['merchantId'] ?? 'unknown_merchant').toString();

      final itemMap = <String, dynamic>{
        'productId': (data['productId'] ?? doc.id).toString(),
        'name': (data['name'] ?? 'Unknown').toString(),
        'price': (data['price'] as num?)?.toDouble() ?? 0.0,
        'quantity': (data['quantity'] as num?)?.toInt() ?? 1,
        'imageUrl': (data['imageUrl'] ?? '').toString(),
      };

      merchantGroups.putIfAbsent(merchantId, () => []);
      merchantGroups[merchantId]!.add(itemMap);
    }

    merchantGroups.forEach((merchantId, items) {
      final orderRef = db.collection('orders').doc();
      createdIds.add(orderRef.id);

      final double merchantTotal = items.fold<double>(0.0, (sum, item) {
        final price = (item['price'] as num?)?.toDouble() ?? 0.0;
        final qty = (item['quantity'] as num?)?.toInt() ?? 0;
        return sum + (price * qty);
      });

      batch.set(orderRef, {
        'orderId': orderRef.id,
        'uid': uid,
        'username': username,
        'email': email,
        'address': address,
        'merchantId': merchantId,
        'items': items,
        'totalAmount': merchantTotal,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
        'paymentMethod': 'paypal',
      });
    });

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

    for (final id in orderIds) {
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
