import 'package:flutter/widgets.dart';
import 'package:bloma_florist/customer/home/product/product_screen.dart';

//import 'screens/cart/cart_screen.dart';
//import 'screens/complete_profile/complete_profile_screen.dart';
//import 'screens/details/details_screen.dart';
//import 'screens/forgot_password/forgot_password_screen.dart';
import 'package:bloma_florist/customer/screens/home_screen.dart';
import 'package:bloma_florist/customer/screens/init_screen.dart';
import 'package:bloma_florist/customer/cart/cart_screen.dart';
//import 'screens/otp/otp_screen.dart';
//import 'screens/profile/profile_screen.dart';
//import 'screens/sign_up/sign_up_screen.dart';
import 'package:bloma_florist/merchant/features/dashboard/merchant_dashboard.dart';

// We use name route
// All our routes will be available here
final Map<String, WidgetBuilder> routes = {
  //InitScreen.routeName: (context) => const InitScreen(),
  //SplashScreen.routeName: (context) => const SplashScreen(),
  //SignInScreen.routeName: (context) => const SignInScreen(),
  //ForgotPasswordScreen.routeName: (context) => const ForgotPasswordScreen(),
  //LoginSuccessScreen.routeName: (context) => const LoginSuccessScreen(),
  //SignUpScreen.routeName: (context) => const SignUpScreen(),
  //CompleteProfileScreen.routeName: (context) => const CompleteProfileScreen(),
  //OtpScreen.routeName: (context) => const OtpScreen(),
  HomeScreen.routeName: (context) => const HomeScreen(),
  ProductScreen.routeName: (context) => const ProductScreen(),
  //DetailsScreen.routeName: (context) => const DetailsScreen(),
  CartScreen.routeName: (context) => const CartScreen(),
  //ProfileScreen.routeName: (context) => const ProfileScreen(),

  //ADD Merchant Dashboard here//
  '/merchant_dashboard': (context) => const MerchantDashboard(),
};
