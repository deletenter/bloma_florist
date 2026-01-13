import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart'; // Add Google Fonts
import 'package:bloma_florist/data/order_model.dart';
import 'package:bloma_florist/services/database_service.dart';

class EarningsScreen extends StatelessWidget {
  const EarningsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final DatabaseService dbService = DatabaseService();
    const Color brandColor = Color(0xFF4A344D);

    return Scaffold(
      backgroundColor: const Color(0xFFFDFBF7), // THEMED BACKGROUND
      appBar: AppBar(
        title: Text("Earnings Summary",
            style: GoogleFonts.playfairDisplay(color: brandColor, fontWeight: FontWeight.bold, fontSize: 22)
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFFFDFBF7),
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF4A344D)),
      ),
      body: StreamBuilder<List<OrderModel>>(
        stream: dbService.getOrdersStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          final orders = snapshot.data ?? [];
          final deliveredOrders = orders.where((o) => o.status == OrderStatus.delivered).toList();

          double totalRevenue = deliveredOrders.fold(0.0, (sum, order) => sum + order.totalAmount);
          int completedOrdersCount = deliveredOrders.length;
          double avgValue = completedOrdersCount > 0 ? totalRevenue / completedOrdersCount : 0.0;

          return Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildStatCard(
                  "Total Revenue",
                  "RM${totalRevenue.toStringAsFixed(2)}",
                  Icons.payments_outlined,
                  Colors.green,
                ),
                const SizedBox(height: 15),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        "Orders",
                        "$completedOrdersCount",
                        Icons.shopping_bag_outlined,
                        Colors.blue,
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: _buildStatCard(
                        "Avg. Sale",
                        "RM${avgValue.toStringAsFixed(2)}",
                        Icons.analytics_outlined,
                        Colors.orange,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                Text(
                  "Recent Delivered Transactions",
                  style: GoogleFonts.playfairDisplay(fontSize: 18, fontWeight: FontWeight.bold, color: brandColor),
                ),
                const SizedBox(height: 15),
                Expanded(
                  child: deliveredOrders.isEmpty
                      ? Center(child: Text("No earnings yet. Keep going!", style: GoogleFonts.lato(color: Colors.grey)))
                      : ListView.builder(
                    itemCount: deliveredOrders.length,
                    itemBuilder: (context, index) {
                      final order = deliveredOrders[deliveredOrders.length - 1 - index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: Colors.grey.shade100),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          leading: const CircleAvatar(
                            backgroundColor: Color(0xFFF3E5F5),
                            child: Icon(Icons.receipt_long, color: Color(0xFF4A344D)),
                          ),
                          title: Text("Order #${order.orderId.substring(0, 5).toUpperCase()}",
                              style: GoogleFonts.lato(fontWeight: FontWeight.bold, color: brandColor)
                          ),
                          subtitle: Text(order.customerName, style: GoogleFonts.lato()),
                          trailing: Text(
                            "+ RM ${order.totalAmount.toStringAsFixed(2)}",
                            style: GoogleFonts.lato(
                              color: Colors.green[700],
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
        boxShadow: [BoxShadow(color: color.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 15),
          Text(title, style: GoogleFonts.lato(color: Colors.grey[700], fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 5),
          Text(value, style: GoogleFonts.playfairDisplay(fontSize: 22, fontWeight: FontWeight.bold, color: const Color(0xFF4A344D))),
        ],
      ),
    );
  }
}