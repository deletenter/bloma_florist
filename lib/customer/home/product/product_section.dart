import 'package:bloma_florist/customer/home/product/product_list.dart';
import 'package:bloma_florist/customer/home/product/section_title.dart';
import 'package:flutter/material.dart';
import 'package:bloma_florist/customer/home/product/product_screen.dart';
import 'package:bloma_florist/customer/home/product/product_card.dart';

class ProductSection extends StatelessWidget {
  static String routeName = "/product";

  const ProductSection({super.key});

  @override
  Widget build(BuildContext context) {
    final favouriteFlowers = ProductList.products
        .where((product) => product.isFavorite)
        .toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SectionTitle(
            title: "All time Favorites",
            press: () {
              Navigator.pushNamed(context, ProductScreen.routeName);
            },
          ),
        ),

        const SizedBox(height: 10),

        if (favouriteFlowers.isEmpty)
          const Padding(
            padding: EdgeInsets.all(20.0),
            child: Text(
              "No favorite products yet.",
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          )
        else
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              children: favouriteFlowers.map((product) {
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
          ),
      ],
    );
  }
}
