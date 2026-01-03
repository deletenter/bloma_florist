import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:bloma_florist/customer/cart/cart_screen.dart';
import 'package:bloma_florist/customer/home/search_field.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Expanded(child: SearchField()),
          const SizedBox(width: 10),
          IconButton(
            icon: SvgPicture.asset("assets/icons/cart.svg", height: 30),
            onPressed: () {
              Navigator.pushNamed(context, CartScreen.routeName);
            },
          ),
          const SizedBox(width: 10),
          IconButton(
            icon: SvgPicture.asset("assets/icons/bell.svg", height: 30),
            onPressed: () {},
          ),
        ],
      ),
    );
  }
}
