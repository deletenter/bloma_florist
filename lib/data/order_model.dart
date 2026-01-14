import 'package:cloud_firestore/cloud_firestore.dart';

enum OrderStatus { pending, preparing, delivered, cancelled }

class OrderModel {
  final String orderId;
  final String uid;            // <--- ADDED: To sync with user profile
  final String customerName;
  final String phone;
  final String address;
  final String paymentMethod;
  final List<String> items;
  final double totalAmount;
  final OrderStatus status;
  final DateTime createdAt;

  OrderModel({
    required this.orderId,
    required this.uid,         // <--- ADDED
    required this.customerName,
    required this.phone,
    required this.address,
    required this.paymentMethod,
    required this.items,
    required this.totalAmount,
    required this.status,
    required this.createdAt,
  });

  factory OrderModel.fromFirestore(Map<String, dynamic> data, String id) {
    // 1. Handle "items" list
    List<String> parsedItems = [];
    if (data['items'] is List) {
      parsedItems = (data['items'] as List).map((item) {
        if (item is Map) return (item['name'] ?? 'Unknown Item').toString();
        return item.toString();
      }).toList();
    }

    // 2. Parse Total
    double parsedTotal = 0.0;
    if (data['total'] != null) {
      parsedTotal = (data['total'] is num) ? (data['total'] as num).toDouble() : 0.0;
    } else if (data['totalAmount'] != null) {
      parsedTotal = (data['totalAmount'] is num) ? (data['totalAmount'] as num).toDouble() : 0.0;
    }

    // 3. Parse Status
    OrderStatus parsedStatus = OrderStatus.pending;
    if (data['status'] != null) {
      parsedStatus = OrderStatus.values.firstWhere(
            (e) => e.name == data['status'],
        orElse: () => OrderStatus.pending,
      );
    }

    // 4. Parse Date
    DateTime parsedDate = DateTime.now();
    if (data['createdAt'] != null && data['createdAt'] is Timestamp) {
      parsedDate = (data['createdAt'] as Timestamp).toDate();
    }

    return OrderModel(
      orderId: id,
      uid: data['uid'] ?? '',  // <--- ADDED: Maps the UID saved in Checkout
      // Updated to check 'username' first because CheckoutScreen saves it as 'username'
      customerName: data['username'] ?? data['customerName'] ?? 'Customer',
      phone: data['phone'] ?? 'No phone provided',
      address: data['address'] ?? 'No address provided',
      paymentMethod: data['paymentMethod'] ?? 'Online',
      items: parsedItems,
      totalAmount: parsedTotal,
      status: parsedStatus,
      createdAt: parsedDate,
    );
  }
}