import 'package:bloma_florist/customer/home/product/product.dart';
import 'package:flutter/material.dart';
import 'package:bloma_florist/customer/home/product/product_card.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProductScreen extends StatelessWidget {
  static String routeName = "/productScreen";
  const ProductScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final productsQuery = FirebaseFirestore.instance
        .collection('products')
        .orderBy('name');
    
    // SIMULATED CR-01: Consumes validated Product model mapping from Firestore
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'All Products',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(10),
        child: StreamBuilder<QuerySnapshot>(
          stream: productsQuery.snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Text("Error fetching products");
            }
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const CircularProgressIndicator();
            }
            final products = snapshot.data!.docs.map((d) => Product.fromDoc(d)).toList();
            
            return GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.75, 
          ),
          itemCount: products.length,
          itemBuilder: (context, index) {
            final product = products[index];
            return ProductCard(product: product);
          },
        );
          },
        ),
      ),
    );
  }
}
