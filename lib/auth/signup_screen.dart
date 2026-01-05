import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../merchant/features/dashboard/merchant_dashboard.dart';
import '../customer/screens/init_screen.dart'; // Ensure this points to your Customer Init Screen

class SignupScreen extends StatefulWidget {
  static String routeName = "/sign_up"; // Route name for navigation

  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  // 1. Role Selection (Default is Customer)
  String _selectedRole = 'customer';

  // 2. Controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _shopNameController = TextEditingController(); // Only for Merchants

  // 3. Signup Logic
  Future<void> _handleSignup() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      // A. Create User in Firebase Auth
      UserCredential cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      // B. Prepare User Data
      Map<String, dynamic> userData = {
        'uid': cred.user!.uid,
        'email': _emailController.text.trim(),
        'name': _nameController.text.trim(),
        'role': _selectedRole, // IMPORTANT: Saving the role!
        'created_at': FieldValue.serverTimestamp(),
      };

      // Add Shop Name if Merchant
      if (_selectedRole == 'merchant') {
        userData['shop_name'] = _shopNameController.text.trim();
      }

      // C. Save to Firestore
      await FirebaseFirestore.instance
          .collection('users')
          .doc(cred.user!.uid)
          .set(userData);

      // D. Navigate to Dashboard
      if (mounted) {
        if (_selectedRole == 'merchant') {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const MerchantDashboard()),
                (route) => false,
          );
        } else {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const InitScreen()),
                (route) => false,
          );
        }
      }

    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message ?? "Signup failed")));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Create Account")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const Text("Join Bloma Florist", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),

              // --- ROLE TOGGLE ---
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedRole,
                    isExpanded: true,
                    items: const [
                      DropdownMenuItem(value: 'customer', child: Text("I want to BUY flowers (Customer)")),
                      DropdownMenuItem(value: 'merchant', child: Text("I want to SELL flowers (Merchant)")),
                    ],
                    onChanged: (val) => setState(() => _selectedRole = val!),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // --- TEXT FIELDS ---
              _buildTextField("Full Name", _nameController),
              _buildTextField("Email", _emailController, isEmail: true),
              _buildTextField("Password", _passwordController, isPassword: true),

              // Show Shop Name only if Merchant is selected
              if (_selectedRole == 'merchant')
                _buildTextField("Shop Name", _shopNameController),

              const SizedBox(height: 30),

              // --- BUTTON ---
              _isLoading
                  ? const CircularProgressIndicator()
                  : SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _handleSignup,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4A344D), // Your brand color
                    foregroundColor: Colors.white,
                  ),
                  child: const Text("Sign Up"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller,
      {bool isPassword = false, bool isEmail = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        obscureText: isPassword,
        keyboardType: isEmail ? TextInputType.emailAddress : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: (value) => value!.isEmpty ? "Required" : null,
      ),
    );
  }
}