import 'package:bloma_florist/customer/home/product/section_title.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:bloma_florist/customer/home/product/product_screen.dart';
import 'package:bloma_florist/customer/home/product/product_card.dart';
import 'package:bloma_florist/customer/home/product/product.dart'; // your Product model

class ProductSection extends StatelessWidget {
  static String routeName = "/product";
  const ProductSection({super.key});

  @override
  Widget build(BuildContext context) {
    final latestProductsQuery = FirebaseFirestore.instance
        .collection('products')
        .where('stock', isGreaterThan: 0)
        .orderBy('stock')
        .limit(5);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SectionTitle(
            title: "Latest Products",
            press: () {
              Navigator.pushNamed(context, ProductScreen.routeName);
            },
          ),
        ),
        const SizedBox(height: 10),

        StreamBuilder<QuerySnapshot>(
          stream: latestProductsQuery.snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Padding(
                padding: EdgeInsets.all(20.0),
                child: Text("Failed to load products."),
              );
            }

            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Padding(
                padding: EdgeInsets.all(20.0),
                child: Center(child: CircularProgressIndicator()),
              );
            }

            final docs = snapshot.data?.docs ?? [];
            if (docs.isEmpty) {
              return const Padding(
                padding: EdgeInsets.all(20.0),
                child: Text(
                  "No products yet.",
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              );
            }

            final products = docs.map((d) => Product.fromDoc(d)).toList();

            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                children: products.map((product) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 16.0),
                    child: SizedBox(
                      width: 170,
                      height: 260,
                      child: ProductCard(product: product),
                    ),
                  );
                }).toList(),
              ),
            );
          },
        ),
      ],
    );
  }
}
