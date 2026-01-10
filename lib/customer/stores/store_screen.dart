import 'package:bloma_florist/customer/home/product/section_title.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class Stores extends StatelessWidget {
  static String routeName = "/Stores";

  const Stores({super.key});

  @override
  Widget build(BuildContext context) {
    final merchantsQuery = FirebaseFirestore.instance
        .collection('users')
        .where('role', isEqualTo: 'merchant');

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SectionTitle(title: "Partnered Stores", press: () {}),
          ),
          SizedBox(
            height: 280,
            child: StreamBuilder<QuerySnapshot>(
              stream: merchantsQuery.snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text("Error: ${snapshot.error}"));
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final merchantDocs = snapshot.data?.docs ?? [];

                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  child: Row(
                    children: [
                      const _StoreCardAsset(
                        image: "assets/images/adenaire.jpeg",
                        name: "Adenaire",
                        distance: "12.5km",
                      ),
                      const _StoreCardAsset(
                        image: "assets/images/amira.jpeg",
                        name: "Amira",
                        distance: "10.3km",
                      ),
                      const _StoreCardAsset(
                        image: "assets/images/flowerShop.jpeg",
                        name: "Flower Shop",
                        distance: "5km",
                      ),
                      const _StoreCardAsset(
                        image: "assets/images/flowerStation.jpeg",
                        name: "Flower Station",
                        distance: "5km",
                      ),

                      ...merchantDocs.map((doc) {
                        final data = doc.data() as Map<String, dynamic>;

                        final displayName =
                            (data['storeName'] ?? data['name'] ?? "Merchant")
                                .toString();

                        final imageUrl = (data['imageUrl'] ?? "").toString();
                        final distance = (data['distance'] ?? "-").toString();

                        return _StoreCardNetwork(
                          name: displayName,
                          distance: distance,
                          imageUrl: imageUrl,
                          onTap: () {
                            // TODO: open merchant details page
                          },
                        );
                      }),
                    ],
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

class _StoreCardAsset extends StatelessWidget {
  final String image;
  final String name;
  final String distance;

  const _StoreCardAsset({
    required this.image,
    required this.name,
    required this.distance,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      margin: const EdgeInsets.only(right: 16),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey, width: 2),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              image,
              height: 150,
              width: 150,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 8),
          Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(distance),
        ],
      ),
    );
  }
}

class _StoreCardNetwork extends StatelessWidget {
  final String name;
  final String distance;
  final String imageUrl;
  final VoidCallback? onTap;

  const _StoreCardNetwork({
    required this.name,
    required this.distance,
    required this.imageUrl,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 220,
        margin: const EdgeInsets.only(right: 16),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey, width: 2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                height: 150,
                width: 150,
                child: imageUrl.isNotEmpty
                    ? Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _fallbackImage(),
                      )
                    : _fallbackImage(),
              ),
            ),
            const SizedBox(height: 8),
            Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(distance),
          ],
        ),
      ),
    );
  }

  Widget _fallbackImage() {
    return Container(
      color: Colors.grey.shade200,
      child: const Center(
        child: Icon(Icons.storefront, size: 50, color: Colors.grey),
      ),
    );
  }
}
