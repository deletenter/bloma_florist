import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DeliveryScreen extends StatefulWidget {
  const DeliveryScreen({super.key});

  @override
  State<DeliveryScreen> createState() => _DeliveryScreenState();
}

class _DeliveryScreenState extends State<DeliveryScreen> {
  User? get _user => FirebaseAuth.instance.currentUser;

  @override
  Widget build(BuildContext context) {
    final user = _user;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("My Orders")),
        body: const Center(child: Text("Please log in to view your orders.")),
      );
    }

    final uid = user.uid;

    final ordersQuery = FirebaseFirestore.instance
        .collection('orders')
        .where('uid', isEqualTo: uid);

    return Scaffold(
      appBar: AppBar(title: const Text("My Orders", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),), centerTitle: true,),
      body: StreamBuilder<QuerySnapshot>(
        stream: ordersQuery.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) {
            return const Center(child: Text("No orders found."));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: docs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;

              final status = (data['status'] ?? 'unknown').toString();
              final total = (data['total'] ?? 0);
              final items = (data['items'] as List?) ?? const [];

              // createdAt can be null if serverTimestamp not yet resolved
              final ts = data['createdAt'];
              DateTime? createdAt;
              if (ts is Timestamp) createdAt = ts.toDate();

              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Order #${doc.id}",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text("Status: $status"),
                      Text("Total: RM $total"),
                      if (createdAt != null)
                        Text(
                          "Date: ${createdAt.day}/${createdAt.month}/${createdAt.year} "
                          "${createdAt.hour.toString().padLeft(2, '0')}:${createdAt.minute.toString().padLeft(2, '0')}",
                        ),
                      const Divider(height: 18),

                      // Show items (name + qty)
                      ...items.take(5).map((it) {
                        final item = (it as Map).cast<String, dynamic>();
                        final name = (item['name'] ?? '').toString();
                        final qty = (item['quantity'] ?? 1).toString();
                        final price = (item['price'] ?? 0).toString();
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text("• $name × $qty (RM $price)"),
                        );
                      }),

                      if (items.length > 5)
                        Text("+ ${items.length - 5} more item(s)"),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
