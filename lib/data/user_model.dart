import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  // Common Fields (Everyone has these)
  final String uid;
  final String email;
  final String role; // 'merchant' or 'customer'
  final String? name; // Can be Owner Name for merchant, Full Name for customer
  final String? phone;
  final String? profileImage;

  // Merchant-Only Fields (Nullable because Customers won't have them)
  final String? shopName;
  final String? address;

  UserModel({
    required this.uid,
    required this.email,
    required this.role,
    this.name,
    this.phone,
    this.profileImage,
    this.shopName,
    this.address,
  });

  // Factory: Converts Firestore Document -> Dart Object
  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    return UserModel(
      uid: doc.id,
      email: data['email'] ?? '',
      role: data['role'] ?? 'customer', // Default to customer for safety
      name: data['name'] ?? '', // This maps to "Owner Name" for merchants
      phone: data['phone'],
      profileImage: data['profile_image'],

      // Merchant specific mapping
      shopName: data['shop_name'],
      address: data['address'],
    );
  }

  // Method: Converts Dart Object -> Map (for saving to Firestore)
  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'role': role,
      'name': name,
      'phone': phone,
      'profile_image': profileImage,
      'shop_name': shopName,
      'address': address,
    };
  }

  // Helper to check if this user is a merchant
  bool get isMerchant => role == 'merchant';
}