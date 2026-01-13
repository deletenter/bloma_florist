import 'package:bloma_florist/categories_screen/flowers_screen.dart';
import 'package:bloma_florist/categories_screen/bouquet_screen.dart';
import 'package:bloma_florist/categories_screen/gift_box_screen.dart';
import 'package:flutter/material.dart';

class Categories extends StatelessWidget {
  const Categories({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> categories = [
      {"icon": "assets/images/flower.png", "text": "Flowers"},
      {"icon": "assets/images/bouquet.png", "text": "Bouquet"},
      {"icon": "assets/images/combo.png", "text": "Gift Box"},
    ];

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Align(
            alignment: Alignment.topLeft,
            child: Text(
              "Categories",
              style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(
              categories.length,
              (index) => CategoryCard(
                icon: categories[index]["icon"],
                text: categories[index]["text"],
                press: () {
                  final label = categories[index]["text"];

                  if (label == "Flowers") {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const FlowersScreen()),
                    );
                  } else if (label == "Bouquet") {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const BouquetScreen()),
                    );
                  } else {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const GiftBoxScreen()),
                    );
                  }
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class CategoryCard extends StatelessWidget {
  const CategoryCard({
    super.key,
    required this.icon,
    required this.text,
    required this.press,
  });

  final String icon, text;
  final GestureTapCallback press;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: press,
      child: Column(
        children: [
          SizedBox(
            width: 60,
            height: 60,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.asset(icon, fit: BoxFit.contain),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 15),
          ),
        ],
      ),
    );
  }
}
