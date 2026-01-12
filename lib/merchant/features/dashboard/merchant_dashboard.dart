import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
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
  final Color brandColor = const Color(0xFF4A344D);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(child: _buildBody()),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: brandColor,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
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

  // --- DASHBOARD CONTENT ---
  Widget _buildDashboardContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildBanner(),
          const SizedBox(height: 30),

          // --- UPDATED NAVIGATION ROW ---
          _buildCategoryRow(),

          const SizedBox(height: 30),
          // ... (Rest of your charts code remains exactly the same) ...
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Sales Overview", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Text("Last 7 Days", style: TextStyle(fontSize: 12, color: Colors.grey[500])),
            ],
          ),
          const SizedBox(height: 15),
          _buildSalesChart(),
          const SizedBox(height: 30),
          const Text("Order Status", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 15),
          _buildPieChartSection(),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: brandColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Welcome back!", style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 5),
          Text("Here is your daily summary", style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 14)),
        ],
      ),
    );
  }

  // --- THIS IS THE FIX ---
  Widget _buildCategoryRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround, // Changed to spaceAround for better look with 3 items
      children: [
        // 1. PRODUCTS (Merged Inventory)
        _buildCategoryIcon(
          Icons.inventory_2_outlined, // Changed icon to "Box" to represent Inventory better
          "Products", // Renamed label to "Inventory" so it feels familiar
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ProductListScreen()),
          ),
        ),

        // 2. ORDERS
        _buildCategoryIcon(
          Icons.shopping_cart_outlined,
          "Orders",
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const OrderListScreen()),
          ),
        ),

        // 3. EARNINGS
        _buildCategoryIcon(
          Icons.account_balance_wallet_outlined,
          "Earnings",
          onTap: () => Navigator.push(
            context,
            // Ensure EarningsScreen is imported and valid
            MaterialPageRoute(builder: (_) => EarningsScreen()),
          ),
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
              color: Colors.orange[50],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.orange[800]),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  // ... (Include your existing Chart Widgets: _buildSalesChart, _buildPieChartSection, etc.) ...
  Widget _buildSalesChart() {
    return Container(
      height: 220,
      padding: const EdgeInsets.fromLTRB(10, 20, 20, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 5))],
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: LineChart(
        LineChartData(
          gridData: FlGridData(show: false),
          titlesData: FlTitlesData(show: false), // Simplified for brevity, put your full chart code back here
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: const [FlSpot(0, 3), FlSpot(1, 1.5), FlSpot(2, 4), FlSpot(3, 2.5), FlSpot(4, 5), FlSpot(5, 3.5), FlSpot(6, 6)],
              isCurved: true,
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

  Widget _buildPieChartSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 5))],
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          SizedBox(
            height: 120, width: 120,
            child: PieChart(
              PieChartData(
                sectionsSpace: 0, centerSpaceRadius: 40,
                sections: [
                  PieChartSectionData(color: brandColor, value: 40, showTitle: false, radius: 15),
                  PieChartSectionData(color: Colors.orange, value: 35, showTitle: false, radius: 15),
                  PieChartSectionData(color: Colors.grey[200], value: 25, showTitle: false, radius: 15),
                ],
              ),
            ),
          ),
          // ... Legend items ...
        ],
      ),
    );
  }
}