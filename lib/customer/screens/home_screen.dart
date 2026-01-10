import 'package:bloma_florist/customer/home/discount_banner.dart';
import 'package:bloma_florist/customer/home/product/product_section.dart';
import 'package:flutter/material.dart';
import 'package:bloma_florist/customer/home/homeHeader.dart';
import 'package:bloma_florist/customer/home/categories.dart';
import 'package:bloma_florist/customer/stores/store_screen.dart';

class HomeScreen extends StatelessWidget {
  static String routeName = "/home";

  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: const [
              HomeHeader(),
              DiscountBanner(),
              Categories(),
              Stores(),
              ProductSection(),
            ],
          ),
        ),
      ),
    );
  }
}
