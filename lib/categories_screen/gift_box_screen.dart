import 'package:flutter/material.dart';
import 'package:bloma_florist/customer/home/product/product_card.dart';
import 'package:bloma_florist/customer/home/product/product.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class GiftBoxScreen extends StatelessWidget {
  static String routeName = "/GiftBox";
  const GiftBoxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final query = FirebaseFirestore.instance
        .collection('products')
        .where('category', isEqualTo: 'Gift Box');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gift Box'),
        titleTextStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 20,
          color: Colors.black,
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: query.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Failed to load products.'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) {
            return const Center(child: Text('No gift box available.'));
          }

          final products = docs.map((d) => Product.fromDoc(d)).toList();

          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 0.75,
            ),
            itemCount: products.length,
            itemBuilder: (context, index) {
              return ProductCard(product: products[index]);
            },
          );
        },
      ),
    );
  }
}
