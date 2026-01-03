import 'package:flutter/material.dart';
import 'src/features/dashboard/merchant_dashboard.dart'; // Import the dashboard file
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:bloma_florist/customer/screens/init_screen.dart';
import 'routes.dart';
import 'theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Bloma Florist',

      // 2. USE HER THEME & NAVIGATION
      // This makes your app look and navigate like hers
      theme: AppTheme.lightTheme(context),
      initialRoute: InitScreen.routeName,
      routes: routes,

      // NOTE: We removed 'home: MerchantDashboard()' because 'initialRoute'
      // is now deciding which screen opens first.
    );
  }
}