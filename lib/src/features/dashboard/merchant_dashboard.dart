import 'package:bloma_florist/src/features/chats/chat_detail_screen.dart';
import 'package:flutter/material.dart';
// Adjust imports to match your project structure
import '../earnings/earnings_screen.dart';
import '../inventory/inventory_screen.dart';
import '../products/product_list_screen.dart';
import '../orders/order_list_screen.dart';
import '../portfolio/portfolio_screen.dart';
import '../chats/chat_list_screen.dart';
import '../profile/profile_screen.dart';

class MerchantDashboard extends StatefulWidget {
  const MerchantDashboard({super.key});

  @override
  State<MerchantDashboard> createState() => _MerchantDashboardState();
}

class _MerchantDashboardState extends State<MerchantDashboard> {
  // 1. Track the active tab
  int _currentIndex = 0;

  // 2. Define the pages for each tab
  // We use a getter method or late final if we need context,
  // but for simple logic, a switch in the build method is often cleaner for skeletons.

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      // 3. The Body changes based on the selected index
      body: SafeArea(
        child: _buildBody(),
      ),

      // 4. The Bottom Navigation Bar
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed, // Needed for 4+ items
        selectedItemColor: const Color(0xFF4A344D), // Your Purple Brand Color
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.storefront_outlined),
            activeIcon: Icon(Icons.storefront),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.photo_library_outlined),
            activeIcon: Icon(Icons.photo_library),
            label: 'Portfolio',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline),
            activeIcon: Icon(Icons.chat_bubble),
            label: 'Chat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'User',
          ),
        ],
      ),
    );
  }

  // Logic to switch screens
  Widget _buildBody() {
    switch (_currentIndex) {
      case 0:
        return _buildDashboardContent(); // Your existing Dashboard
      case 1:
        return const PortfolioScreen();
      case 2:
        return const ChatListScreen();
      case 3:
        return const ProfileScreen();
      default:
        return _buildDashboardContent();
    }
  }

  // --- YOUR EXISTING DASHBOARD CODE MOVED HERE ---
  Widget _buildDashboardContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSearchBar(),
          const SizedBox(height: 25),
          _buildBanner(),
          const SizedBox(height: 30),
          _buildCategoryRow(),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return TextField(
      decoration: InputDecoration(
        hintText: 'Search product',
        prefixIcon: const Icon(Icons.search),
        filled: true,
        fillColor: Colors.grey[100],
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none
        ),
      ),
    );
  }

  Widget _buildBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: const Color(0xFF4A344D),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Text(
        "Welcome back!",
        style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildCategoryRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildCategoryIcon(
            Icons.bolt,
            "Products",
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProductListScreen()))
        ),
        _buildCategoryIcon(
            Icons.inventory_2_outlined,
            "Inventory",
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const InventoryScreen()))
        ),
        _buildCategoryIcon(
            Icons.shopping_cart_outlined,
            "Orders",
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OrderListScreen()))
        ),
        _buildCategoryIcon(
            Icons.account_balance_wallet_outlined,
            "Earnings",
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EarningsScreen()))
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
                borderRadius: BorderRadius.circular(12)
            ),
            child: Icon(icon, color: Colors.orange[800]),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}