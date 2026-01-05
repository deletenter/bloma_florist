import 'package:flutter/widgets.dart';

import 'package:bloma_florist/auth/login_screen.dart';
import 'package:bloma_florist/customer/screens/home_screen.dart';
import 'package:bloma_florist/customer/home/product/product_screen.dart';
import 'package:bloma_florist/customer/cart/cart_screen.dart';
import 'package:bloma_florist/customer/profile/profile_screen.dart';

import 'package:bloma_florist/merchant/features/dashboard/merchant_dashboard.dart';

final Map<String, WidgetBuilder> routes = {
  // Auth
  LoginScreen.routeName: (context) => const LoginScreen(),

  // Customer
  HomeScreen.routeName: (context) => const HomeScreen(),
  ProductScreen.routeName: (context) => const ProductScreen(),
  CartScreen.routeName: (context) => const CartScreen(),
  ProfileScreen.routeName: (context) => const ProfileScreen(),

  // Merchant
  MerchantDashboard.routeName: (context) => const MerchantDashboard(),
};
