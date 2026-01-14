import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PersonalDetailsPage extends StatefulWidget {
  const PersonalDetailsPage({super.key});

  @override
  State<PersonalDetailsPage> createState() => _PersonalDetailsPageState();
}

class _PersonalDetailsPageState extends State<PersonalDetailsPage> {
  User? get _user => FirebaseAuth.instance.currentUser;

  final TextEditingController _addressCtrl = TextEditingController();
  bool _isEditingAddress = false;
  bool _isSaving = false;

  @override
  void dispose() {
    _addressCtrl.dispose();
    super.dispose();
  }

  String _formatDateTime(dynamic value) {
    if (value == null) return "N/A";
    if (value is Timestamp) return _formatFromDateTime(value.toDate());
    if (value is DateTime) return _formatFromDateTime(value);
    return value.toString();
  }

  String _formatFromDateTime(DateTime dt) {
    final day = dt.day.toString().padLeft(2, '0');
    final month = dt.month.toString().padLeft(2, '0');
    final year = dt.year.toString();
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return "$day/$month/$year $hour:$minute";
  }

  Widget _infoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            blurRadius: 10,
            offset: Offset(0, 3),
            color: Color.fromARGB(20, 0, 0, 0),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.black54,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _addressCard({
    required String currentAddress,
    required Future<void> Function(String newAddress) onSave,
  }) {
    if (!_isEditingAddress) {
      _addressCtrl.text = currentAddress; // can be empty string
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            blurRadius: 10,
            offset: Offset(0, 3),
            color: Color.fromARGB(20, 0, 0, 0),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.location_on_outlined, size: 22),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  "Address",
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.black54,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              TextButton(
                onPressed: _isSaving
                    ? null
                    : () {
                        setState(() {
                          _isEditingAddress = !_isEditingAddress;
                        });
                      },
                child: Text(_isEditingAddress ? "Cancel" : "Edit"),
              ),
            ],
          ),
          const SizedBox(height: 8),

          TextField(
            controller: _addressCtrl,
            enabled: _isEditingAddress && !_isSaving,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText:
                  "Enter your address (house/unit, street, postcode, city, state)",
              border: OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 10),

          if (_isEditingAddress)
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(
                onPressed: _isSaving
                    ? null
                    : () async {
                        final newAddress = _addressCtrl.text.trim();

                        setState(() => _isSaving = true);

                        try {
                          await onSave(newAddress);
                          if (!mounted) return;

                          setState(() {
                            _isSaving = false;
                            _isEditingAddress = false;
                          });

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Address updated.")),
                          );
                        } catch (e) {
                          if (!mounted) return;
                          setState(() => _isSaving = false);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text("Failed to update: $e")),
                          );
                        }
                      },
                child: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text("Submit Change"),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = _user;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Personal Details")),
        body: const Center(child: Text("Please log in to view your details.")),
      );
    }

    final uid = user.uid;

    final customerDetailsQuery = FirebaseFirestore.instance
        .collection('users')
        .where('uid', isEqualTo: uid)
        .limit(1);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Personal Details",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: customerDetailsQuery.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) {
            return const Center(child: Text("No personal details found."));
          }

          final doc = docs.first;
          final data = doc.data() as Map<String, dynamic>;

          final name = (data['name'] ?? 'N/A').toString();
          final email = (data['email'] ?? user.email ?? 'N/A').toString();
          final createdAt = _formatDateTime(data['created_at']);

          final address = (data['address'] ?? '').toString();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Header card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF6B4E71), Color(0xFF8E6C91)],
                    ),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: Colors.white.withOpacity(0.25),
                        child: const Icon(
                          Icons.person,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              email,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                _infoRow(
                  icon: Icons.badge_outlined,
                  label: "User ID",
                  value: (data['uid'] ?? uid).toString(),
                ),
                _infoRow(
                  icon: Icons.email_outlined,
                  label: "Email",
                  value: email,
                ),
                _infoRow(
                  icon: Icons.calendar_month_outlined,
                  label: "Account Created At",
                  value: createdAt,
                ),

                // Address: show existing, allow change + submit
                _addressCard(
                  currentAddress: address,
                  onSave: (newAddress) async {
                    await doc.reference.set({
                      'address': newAddress,
                      'addressUpdatedAt': FieldValue.serverTimestamp(),
                    }, SetOptions(merge: true));
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
