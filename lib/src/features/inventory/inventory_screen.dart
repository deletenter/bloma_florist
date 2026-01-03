import 'package:flutter/material.dart';
import 'package:bloma_florist/src/data/product_model.dart';
import 'package:bloma_florist/src/services/database_service.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  // 1. Initialize the Database Service
  final DatabaseService _dbService = DatabaseService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Shop Availability", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF4A344D)),
      ),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              "Turn off products that are currently out of stock or out of season.",
              style: TextStyle(color: Colors.grey, fontSize: 13),
            ),
          ),

          // 2. Use StreamBuilder instead of a simple List
          Expanded(
            child: StreamBuilder<List<Product>>(
              stream: _dbService.getInventoryStream(),
              builder: (context, snapshot) {
                // Handle Loading State
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Color(0xFF4A344D)));
                }

                // Handle Error State
                if (snapshot.hasError) {
                  return Center(child: Text("Error: ${snapshot.error}"));
                }

                // Get Data
                final inventory = snapshot.data ?? [];

                if (inventory.isEmpty) {
                  return const Center(child: Text("No products found in inventory."));
                }

                return ListView.builder(
                  itemCount: inventory.length,
                  itemBuilder: (context, index) {
                    final item = inventory[index];

                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: SwitchListTile(
                        secondary: Icon(
                            Icons.local_florist,
                            color: item.isAvailable ? const Color(0xFF4A344D) : Colors.grey
                        ),
                        title: Text(
                            item.name,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              decoration: item.isAvailable ? null : TextDecoration.lineThrough,
                              color: item.isAvailable ? Colors.black : Colors.grey,
                            )
                        ),
                        subtitle: Text(
                          item.isAvailable ? "Visible to Customers" : "Hidden from Shop",
                          style: TextStyle(color: item.isAvailable ? Colors.green : Colors.red, fontSize: 12),
                        ),
                        value: item.isAvailable,
                        activeThumbColor: const Color(0xFF4A344D),
                        onChanged: (bool value) async {
                          // 3. Update Firebase directly when switched
                          // We don't need setState here because the StreamBuilder
                          // will automatically refresh the UI when Firebase updates.
                          await _dbService.updateProductAvailability(item.id, value);
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}