import 'package:flutter/material.dart';
import 'package:bloma_florist/src/data/product_model.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  // Mock Data
  final List<Product> _inventory = [
    Product(id: '1', name: "Elegant White", price: 20.20, category: "Bouquet"),
    Product(id: '2', name: "Pastel Charm", price: 15.50, category: "Gift Box"),
    Product(id: '3', name: "Sunflower", price: 10.00, category: "Single Flower"),
    Product(id: '4', name: "Sunny Delight", price: 42.00, category: "Bouquet"),
  ];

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
          Expanded(
            child: ListView.builder(
              itemCount: _inventory.length,
              itemBuilder: (context, index) {
                final item = _inventory[index];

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
                        )
                    ),
                    subtitle: Text(
                      item.isAvailable ? "Visible to Customers" : "Hidden from Shop",
                      style: TextStyle(color: item.isAvailable ? Colors.green : Colors.red, fontSize: 12),
                    ),
                    value: item.isAvailable,
                    activeThumbColor: const Color(0xFF4A344D),
                    onChanged: (bool value) {
                      setState(() {
                        item.isAvailable = value;
                      });
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}