import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // Required for syncing user data
import 'package:google_fonts/google_fonts.dart';
import 'package:bloma_florist/data/order_model.dart';
import 'package:bloma_florist/services/database_service.dart';
import 'package:intl/intl.dart';

class OrderListScreen extends StatefulWidget {
  const OrderListScreen({super.key});

  @override
  State<OrderListScreen> createState() => _OrderListScreenState();
}

class _OrderListScreenState extends State<OrderListScreen> {
  final DatabaseService _dbService = DatabaseService();
  final Color brandColor = const Color(0xFF4A344D);

  Color _getStatusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return Colors.blue.shade600;
      case OrderStatus.preparing:
        return Colors.orange.shade700;
      case OrderStatus.delivered:
        return Colors.green.shade700;
      case OrderStatus.cancelled:
        return Colors.red.shade700;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFBF7),
      appBar: AppBar(
        title: Text("Order Management",
            style: GoogleFonts.playfairDisplay(
                color: brandColor, fontWeight: FontWeight.bold, fontSize: 22)),
        backgroundColor: const Color(0xFFFDFBF7),
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: brandColor),
      ),
      body: StreamBuilder<List<OrderModel>>(
        stream: _dbService.getOrdersStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          final orders = snapshot.data ?? [];
          if (orders.isEmpty) {
            return Center(
                child: Text("No active orders found.",
                    style: GoogleFonts.lato()));
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 12),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              return _MerchantOrderCard(
                order: order,
                statusColor: _getStatusColor(order.status),
                onUpdate: (newStatus) =>
                    _dbService.updateOrderStatus(order.orderId, newStatus),
              );
            },
          );
        },
      ),
    );
  }
}

class _MerchantOrderCard extends StatelessWidget {
  final OrderModel order;
  final Color statusColor;
  final Function(OrderStatus) onUpdate;

  const _MerchantOrderCard({
    required this.order,
    required this.statusColor,
    required this.onUpdate,
  });

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('MMM dd, hh:mm a').format(order.createdAt);
    const Color brandColor = Color(0xFF4A344D);

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade100),
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: statusColor.withOpacity(0.1),
          child: Icon(Icons.local_shipping_outlined, color: statusColor),
        ),
        title: Text("Order #${order.orderId.substring(0, 5).toUpperCase()}",
            style: GoogleFonts.lato(
                fontWeight: FontWeight.bold, color: brandColor)),
        subtitle: Text(dateStr,
            style: GoogleFonts.lato(color: Colors.grey[600], fontSize: 12)),
        trailing: Text("\RM${order.totalAmount.toStringAsFixed(2)}",
            style: GoogleFonts.lato(
                fontWeight: FontWeight.bold, fontSize: 15, color: brandColor)),
        children: [
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionHeader("CUSTOMER DETAILS"),
                const SizedBox(height: 8),

                // --- UPDATED SECTION: Syncs with Users Collection ---
                StreamBuilder<DocumentSnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('users')
                      .doc(order.uid)
                      .snapshots(),
                  builder: (context, snapshot) {
                    String name = order.customerName; // Default to snapshot
                    String address = order.address;   // Default to snapshot
                    // Assuming OrderModel has an email field, otherwise fallback to empty string
                    // If OrderModel doesn't have email, we purely rely on the user doc fetch.
                    String email = "Loading email...";

                    if (snapshot.hasData && snapshot.data!.exists) {
                      final data = snapshot.data!.data() as Map<String, dynamic>;
                      // Sync with live data from 'users' collection
                      name = data['name'] ?? name;
                      address = data['address'] ?? address;
                      email = data['email'] ?? "No email provided";
                    } else {
                      // Fallback logic if user doc doesn't exist or is loading
                      // We try to use what was saved in the order
                      try {
                        // Attempt to access email if it exists in your OrderModel
                        // email = order.email;
                        email = "Email not available";
                      } catch(e) {
                        email = "Email not available";
                      }
                    }

                    return Column(
                      children: [
                        _buildDetailRow(Icons.person, name),
                        _buildDetailRow(Icons.email, email), // Displays synced email
                        _buildDetailRow(Icons.location_on, address),
                      ],
                    );
                  },
                ),
                // ----------------------------------------------------

                // Original Payment Method Row (Static)
                _buildDetailRow(Icons.credit_card,
                    "Paid via ${order.paymentMethod.toUpperCase()}"),

                const SizedBox(height: 20),

                _buildSectionHeader("ORDER ITEMS"),
                const SizedBox(height: 8),
                ...order.items.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      const Icon(Icons.circle,
                          size: 6, color: Color(0xFF4A344D)),
                      const SizedBox(width: 8),
                      // If 'item' is a complex map, ensure you are accessing the name correctly
                      // Assuming item is a String or .toString() works based on previous code
                      Text(item.toString(),
                          style: GoogleFonts.lato(
                              fontSize: 14, color: Colors.grey[800])),
                    ],
                  ),
                )),

                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _StatusLabel(status: order.status, color: statusColor),
                    _StatusActionMenu(onUpdate: onUpdate),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: GoogleFonts.lato(
        fontSize: 11,
        fontWeight: FontWeight.bold,
        color: Colors.grey,
        letterSpacing: 1.0,
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: Colors.grey[400]),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text,
                style: GoogleFonts.lato(
                    fontSize: 14, color: const Color(0xFF4A344D))),
          ),
        ],
      ),
    );
  }
}

class _StatusLabel extends StatelessWidget {
  final OrderStatus status;
  final Color color;
  const _StatusLabel({required this.status, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Text(
        status.name.toUpperCase(),
        style: GoogleFonts.lato(
            color: color, fontWeight: FontWeight.bold, fontSize: 11),
      ),
    );
  }
}

class _StatusActionMenu extends StatelessWidget {
  final Function(OrderStatus) onUpdate;
  const _StatusActionMenu({required this.onUpdate});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<OrderStatus>(
      padding: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF4A344D),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Update Status",
                style: GoogleFonts.lato(color: Colors.white, fontSize: 12)),
            const SizedBox(width: 4),
            const Icon(Icons.keyboard_arrow_down,
                color: Colors.white, size: 16),
          ],
        ),
      ),
      onSelected: onUpdate,
      itemBuilder: (context) => OrderStatus.values
          .map((s) => PopupMenuItem(
        value: s,
        child: Text("Mark as ${s.name}", style: GoogleFonts.lato()),
      ))
          .toList(),
    );
  }
}