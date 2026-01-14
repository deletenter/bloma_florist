import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:bloma_florist/data/order_model.dart';
import 'package:bloma_florist/data/product_model.dart'; // Required for Low Stock
import 'package:bloma_florist/services/database_service.dart';
import '../earnings/earnings_screen.dart';
import '../products/product_list_screen.dart';
import '../orders/order_list_screen.dart';
import '../portfolio/portfolio_screen.dart';
import '../chats/chat_list_screen.dart';
import '../profile/profile_screen.dart';

class MerchantDashboard extends StatefulWidget {
  const MerchantDashboard({super.key});

  static const routeName = '/merchant-dashboard';

  @override
  State<MerchantDashboard> createState() => _MerchantDashboardState();
}

class _MerchantDashboardState extends State<MerchantDashboard> {
  int _currentIndex = 0;

  // Theme Constants
  final Color brandColor = const Color(0xFF4A344D);
  final Color bgColor = const Color(0xFFFDFBF7);

  final DatabaseService _dbService = DatabaseService();
  String _shopName = "";

  @override
  void initState() {
    super.initState();
    _fetchShopName();
  }

  Future<void> _fetchShopName() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      if (doc.exists && mounted) {
        final data = doc.data();
        setState(() {
          _shopName = data?['shop_name'] ?? data?['owner_name'] ?? "";
        });
      }
    } catch (e) {
      debugPrint("Error fetching shop name: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(child: _buildBody()),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: brandColor,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        selectedLabelStyle: GoogleFonts.lato(fontWeight: FontWeight.bold, fontSize: 12),
        unselectedLabelStyle: GoogleFonts.lato(fontSize: 12),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.storefront_outlined), activeIcon: Icon(Icons.storefront), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.photo_library_outlined), activeIcon: Icon(Icons.photo_library), label: 'Portfolio'),
          BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_outline), activeIcon: Icon(Icons.chat_bubble), label: 'Chat'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'User'),
        ],
      ),
    );
  }

  Widget _buildBody() {
    switch (_currentIndex) {
      case 0: return _buildDashboardContent();
      case 1: return const PortfolioScreen();
      case 2: return const ChatListScreen();
      case 3: return const ProfileScreen();
      default: return _buildDashboardContent();
    }
  }

  Widget _buildDashboardContent() {
    return StreamBuilder<List<OrderModel>>(
        stream: _dbService.getOrdersStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final orders = snapshot.data ?? [];

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildBanner(),
                const SizedBox(height: 20),

                // --- 1. NEW: Low Stock Alert Section ---
                _buildLowStockSection(),

                const SizedBox(height: 20),
                _buildCategoryRow(),
                const SizedBox(height: 30),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Sales Overview",
                        style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.bold, color: brandColor)
                    ),
                    Text("Last 7 Days", style: GoogleFonts.lato(fontSize: 12, color: Colors.grey[600])),
                  ],
                ),
                const SizedBox(height: 15),
                _buildSalesChart(orders),

                const SizedBox(height: 30),

                // --- 2. NEW: Recent Orders Preview ---
                Text("Recent Activity",
                    style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.bold, color: brandColor)
                ),
                const SizedBox(height: 15),
                _buildRecentOrdersList(orders),

                const SizedBox(height: 30),
                Text("Order Status",
                    style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.bold, color: brandColor)
                ),
                const SizedBox(height: 15),
                _buildPieChartSection(orders),

                const SizedBox(height: 80),
              ],
            ),
          );
        }
    );
  }

  // --- NEW WIDGET: Fetches Inventory and warns about low stock ---
  Widget _buildLowStockSection() {
    return StreamBuilder<List<Product>>(
      stream: _dbService.getInventoryStream(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox.shrink();

        final lowStockProducts = snapshot.data!.where((p) => p.stock < 2).toList();

        if (lowStockProducts.isEmpty) return const SizedBox.shrink();

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.red[50],
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.red.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.warning_amber_rounded, color: Colors.red[800], size: 20),
                  const SizedBox(width: 8),
                  Text("Low Stock Alert (${lowStockProducts.length})",
                      style: GoogleFonts.lato(color: Colors.red[800], fontWeight: FontWeight.bold)
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 40,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: lowStockProducts.length,
                  itemBuilder: (context, index) {
                    final product = lowStockProducts[index];
                    return Container(
                      margin: const EdgeInsets.only(right: 10),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        "${product.name} (${product.stock} left)",
                        style: GoogleFonts.lato(fontSize: 12, color: Colors.red[800]),
                      ),
                    );
                  },
                ),
              )
            ],
          ),
        );
      },
    );
  }

  // --- NEW WIDGET: Simplified list of last 3 orders ---
  Widget _buildRecentOrdersList(List<OrderModel> orders) {
    if (orders.isEmpty) {
      return Center(child: Text("No recent orders", style: GoogleFonts.lato(color: Colors.grey)));
    }

    final recentOrders = orders.take(3).toList(); // Only take top 3

    return Column(
      children: recentOrders.map((order) {
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 5, offset: const Offset(0, 2))],
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
            leading: CircleAvatar(
              backgroundColor: brandColor.withOpacity(0.1),
              child: Icon(Icons.shopping_bag_outlined, color: brandColor, size: 20),
            ),
            title: Text(order.customerName, style: GoogleFonts.lato(fontWeight: FontWeight.bold)),
            subtitle: Text("RM${order.totalAmount.toStringAsFixed(2)} • ${order.items.length} items",
                style: GoogleFonts.lato(fontSize: 12, color: Colors.grey)
            ),
            trailing: _buildStatusChip(order.status),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildStatusChip(OrderStatus status) {
    Color color;
    switch (status) {
      case OrderStatus.pending: color = Colors.blue; break;
      case OrderStatus.preparing: color = Colors.orange; break;
      case OrderStatus.delivered: color = Colors.green; break;
      case OrderStatus.cancelled: color = Colors.red; break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        status.name.toUpperCase(),
        style: GoogleFonts.lato(fontSize: 10, fontWeight: FontWeight.bold, color: color),
      ),
    );
  }

  Widget _buildBanner() {
    String greeting = _shopName.isNotEmpty ? "Welcome back, $_shopName!" : "Welcome back!";

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [brandColor, const Color(0xFF6D4C70)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: brandColor.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 5))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(greeting,
              style: GoogleFonts.playfairDisplay(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)
          ),
          const SizedBox(height: 5),
          Text("Here is your daily summary",
              style: GoogleFonts.lato(color: Colors.white.withOpacity(0.9), fontSize: 15)
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildCategoryIcon(
          Icons.inventory_2_outlined,
          "Products",
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProductListScreen())),
        ),
        _buildCategoryIcon(
          Icons.shopping_cart_outlined,
          "Orders",
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OrderListScreen())),
        ),
        _buildCategoryIcon(
          Icons.account_balance_wallet_outlined,
          "Earnings",
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EarningsScreen())),
        ),
      ],
    );
  }

  Widget _buildCategoryIcon(IconData icon, String label, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.orange.shade100),
              boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
            ),
            child: Icon(icon, color: Colors.orange[800]),
          ),
          const SizedBox(height: 8),
          Text(label, style: GoogleFonts.lato(fontSize: 12, fontWeight: FontWeight.w600, color: brandColor)),
        ],
      ),
    );
  }

  Widget _buildSalesChart(List<OrderModel> orders) {
    List<FlSpot> spots = [];
    DateTime now = DateTime.now();
    Map<int, double> salesMap = {0:0, 1:0, 2:0, 3:0, 4:0, 5:0, 6:0};

    for (var order in orders) {
      if (order.status != OrderStatus.cancelled) {
        final difference = now.difference(order.createdAt).inDays;
        if (difference >= 0 && difference <= 6) {
          salesMap[difference] = (salesMap[difference] ?? 0) + order.totalAmount;
        }
      }
    }

    for (int i = 6; i >= 0; i--) {
      spots.add(FlSpot((6-i).toDouble(), salesMap[i]!));
    }

    return Container(
      height: 220,
      padding: const EdgeInsets.fromLTRB(10, 20, 20, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 5))],
      ),
      child: LineChart(
        LineChartData(
          minY: 0,
          gridData: FlGridData(show: false),
          titlesData: FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: spots.isEmpty ? [const FlSpot(0,0)] : spots,
              isCurved: true,
              curveSmoothness: 0.15, // Reduces the intensity of the "dip"
              preventCurveOverShooting: true, // Specifically prevents the line from dipping below 0
              color: brandColor,
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: FlDotData(show: false),
              belowBarData: BarAreaData(show: true, color: brandColor.withOpacity(0.1)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPieChartSection(List<OrderModel> orders) {
    int pending = 0;
    int preparing = 0;
    int delivered = 0;
    int cancelled = 0;

    for (var order in orders) {
      switch (order.status) {
        case OrderStatus.pending: pending++; break;
        case OrderStatus.preparing: preparing++; break;
        case OrderStatus.delivered: delivered++; break;
        case OrderStatus.cancelled: cancelled++; break;
      }
    }

    if (orders.isEmpty) {
      pending = 1;
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 5))],
      ),
      child: Row(
        children: [
          SizedBox(
            height: 120, width: 120,
            child: PieChart(
              PieChartData(
                sectionsSpace: 0,
                centerSpaceRadius: 40,
                sections: [
                  if (delivered > 0) PieChartSectionData(color: Colors.green, value: delivered.toDouble(), showTitle: false, radius: 15),
                  if (preparing > 0) PieChartSectionData(color: Colors.orange, value: preparing.toDouble(), showTitle: false, radius: 15),
                  if (pending > 0) PieChartSectionData(color: Colors.blue, value: pending.toDouble(), showTitle: false, radius: 15),
                  if (cancelled > 0) PieChartSectionData(color: Colors.red, value: cancelled.toDouble(), showTitle: false, radius: 15),
                  if (orders.isEmpty) PieChartSectionData(color: Colors.grey[200], value: 1, showTitle: false, radius: 15),
                ],
              ),
            ),
          ),
          const SizedBox(width: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (delivered > 0) _buildLegendItem(Colors.green, "Delivered ($delivered)"),
              if (preparing > 0) _buildLegendItem(Colors.orange, "Preparing ($preparing)"),
              if (pending > 0) _buildLegendItem(Colors.blue, "Pending ($pending)"),
              if (cancelled > 0) _buildLegendItem(Colors.red, "Cancelled ($cancelled)"),
              if (orders.isEmpty) _buildLegendItem(Colors.grey, "No Orders Yet"),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildLegendItem(Color color, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          CircleAvatar(backgroundColor: color, radius: 4),
          const SizedBox(width: 8),
          Text(text, style: GoogleFonts.lato(fontSize: 12, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}