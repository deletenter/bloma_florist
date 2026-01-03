import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

//import '../../components/no_account_text.dart';
//import '../../components/social_card.dart';
import 'package:bloma_florist/customer/screens/sign_in_form.dart';

class SignInScreen extends StatelessWidget {
  static String routeName = "/sign_in";

  const SignInScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Sign In"),
      ),
      body: SafeArea(
        child: SizedBox(
          width: double.infinity,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 16),
                  const Text(
                    "Welcome Back",
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text(
                    "Sign in with your email and password  \nor continue with social media",
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  const SignForm(),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SvgPicture.asset(
                        "assets/icons/google.svg",
                        height: 30,
                      ),
                      const SizedBox(width: 16),
                      SvgPicture.asset(
                        "assets/icons/facebook.svg",
                        height: 30,
                      ),
                      const SizedBox(width: 16),
                      SvgPicture.asset(
                        "assets/icons/x.svg",
                        height: 30,
                      ),
                    ],
                  ),
                  //const SizedBox(height: 20),
                  //const NoAccountText(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}