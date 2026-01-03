import 'package:flutter/material.dart';
import 'package:bloma_florist/src/data/order_model.dart'; // Ensure this path matches your project structure

class EarningsScreen extends StatelessWidget {
  // FIX 1: Removed 'const' from the constructor so it allows dynamic data
  EarningsScreen({super.key});

  // FIX 2: Removed 'const' from the list definition
  // This prevents the "non-constant value" error and allows you to edit the data easily
  final List<OrderModel> _mockOrders = [
    OrderModel(orderId: "101", customerName: "Alice", items: ["Elegant White"], totalAmount: 50.00, status: OrderStatus.delivered),
    OrderModel(orderId: "102", customerName: "Bob", items: ["Pastel Charm"], totalAmount: 35.50, status: OrderStatus.delivered),
    OrderModel(orderId: "103", customerName: "Charlie", items: ["Sunflower"], totalAmount: 20.00, status: OrderStatus.delivered),
    OrderModel(orderId: "104", customerName: "Diana", items: ["Custom Bouquet"], totalAmount: 120.00, status: OrderStatus.preparing),
    OrderModel(orderId: "105", customerName: "Edward", items: ["Single Rose"], totalAmount: 15.00, status: OrderStatus.cancelled),
  ];

  @override
  Widget build(BuildContext context) {
    // 2. LOGIC: Filter only Delivered orders for financial metrics
    final deliveredOrders = _mockOrders.where((o) => o.status == OrderStatus.delivered).toList();

    // 3. MATH: Calculate Revenue and Average Sales
    double totalRevenue = deliveredOrders.fold(0, (sum, order) => sum + order.totalAmount);
    int completedOrdersCount = deliveredOrders.length;
    double avgValue = completedOrdersCount > 0 ? totalRevenue / completedOrdersCount : 0.0;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Earnings Summary", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF4A344D)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatCard(
                "Total Revenue",
                "RM${totalRevenue.toStringAsFixed(2)}",
                Icons.payments_outlined,
                Colors.green
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                      "Orders",
                      "$completedOrdersCount",
                      Icons.shopping_bag_outlined,
                      Colors.blue
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: _buildStatCard(
                      "Avg. Sale",
                      "RM${avgValue.toStringAsFixed(2)}",
                      Icons.analytics_outlined,
                      Colors.orange
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),
            const Text(
                "Recent Delivered Transactions",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)
            ),
            const SizedBox(height: 10),
            Expanded(
              child: deliveredOrders.isEmpty
                  ? const Center(child: Text("No delivered orders yet."))
                  : ListView.builder(
                itemCount: deliveredOrders.length,
                itemBuilder: (context, index) {
                  // Show latest orders first
                  final order = deliveredOrders[deliveredOrders.length - 1 - index];
                  return ListTile(
                    leading: const CircleAvatar(
                        backgroundColor: Color(0xFFF3E5F5),
                        child: Icon(Icons.receipt_long, color: Color(0xFF4A344D))
                    ),
                    title: Text("Order #${order.orderId}"),
                    subtitle: Text(order.customerName),
                    trailing: Text(
                        "+ RM ${order.totalAmount.toStringAsFixed(2)}",
                        style: TextStyle(color: Colors.green[700], fontWeight: FontWeight.bold)
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 10),
          Text(title, style: TextStyle(color: Colors.grey[700], fontSize: 14)),
          Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}