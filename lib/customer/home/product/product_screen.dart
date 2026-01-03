import 'package:flutter/material.dart';
import 'package:bloma_florist/customer/home/product/product_list.dart';
import 'package:bloma_florist/customer/home/product/product_card.dart';

class ProductScreen extends StatelessWidget {
  static String routeName = "/productScreen";
  const ProductScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Products',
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
        child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 0.75, // optional: helps layout
          ),
          itemCount: ProductList.products.length,
          itemBuilder: (context, index) {
            final product = ProductList.products[index];
            return ProductCard(product: product);
          },
        ),
      ),
    );
  }
}
