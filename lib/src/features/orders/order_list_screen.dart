import 'package:flutter/material.dart';
import '/src/data/order_model.dart'; // IMPORTANT: Adjust this path to your model file

class OrderListScreen extends StatefulWidget {
  const OrderListScreen({super.key});

  @override
  State<OrderListScreen> createState() => _OrderListScreenState();
}

class _OrderListScreenState extends State<OrderListScreen> {
  // Mock Data
  final List<OrderModel> _orders = [
    OrderModel(orderId: "101", customerName: "Alice", items: ["Elegant White"], totalAmount: 20.20),
    OrderModel(orderId: "102", customerName: "Bob", items: ["Pastel Charm", "Sunflower"], totalAmount: 25.50),
  ];

  // Helper to get status colors
  Color _getStatusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.preparing: return Colors.orange;
      case OrderStatus.delivered: return Colors.green;
      case OrderStatus.cancelled: return Colors.red;
      default: return Colors.blue;
    }
  }

  void _updateStatus(OrderModel order, OrderStatus newStatus) {
    setState(() {
      order.status = newStatus;
    });
    // Peer's Firebase logic will go here
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Order Management", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF4A344D)),
      ),
      body: ListView.builder(
        itemCount: _orders.length,
        itemBuilder: (context, index) {
          final order = _orders[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: ListTile(
              contentPadding: const EdgeInsets.all(12),
              title: Text("Order #${order.orderId}", style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Customer: ${order.customerName}"),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getStatusColor(order.status).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      order.status.name.toUpperCase(),
                      style: TextStyle(color: _getStatusColor(order.status), fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ),
                ],
              ),
              trailing: PopupMenuButton<OrderStatus>(
                icon: const Icon(Icons.more_vert, color: Color(0xFF4A344D)),
                onSelected: (status) => _updateStatus(order, status),
                itemBuilder: (context) => [
                  const PopupMenuItem(value: OrderStatus.preparing, child: Text("Set to Preparing")),
                  const PopupMenuItem(value: OrderStatus.delivered, child: Text("Set to Delivered")),
                  const PopupMenuItem(value: OrderStatus.cancelled, child: Text("Set to Cancelled")),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}