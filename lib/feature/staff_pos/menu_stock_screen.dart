import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'add_product_screen.dart';

class MenuStockScreen extends StatefulWidget {
  final int baristaLevel;

  const MenuStockScreen({super.key, this.baristaLevel = 3});

  @override
  State<MenuStockScreen> createState() => _MenuStockScreenState();
}

class _MenuStockScreenState extends State<MenuStockScreen> {
  static const _bgColor = Color(0xFFFFF8F1);
  static const _brown = Color(0xFF7D624E);
  static const _darkText = Color(0xFF1D1B17);
  static const _mutedText = Color(0xFF7C6C60);
  static const _green = Color(0xFF2E7D32);

  String _search = '';
  String _filter = 'all'; // 'all', 'out'

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance.collection('products').snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: _brown),
              );
            }

            final docs = snapshot.data?.docs ?? [];
            final outCount = docs
                .where((d) => (d.data()['isAvailable'] as bool? ?? true) == false)
                .length;

            final filtered = docs.where((d) {
              final data = d.data();
              final name = data['name']?.toString().toLowerCase() ?? '';
              final isAvail = data['isAvailable'] as bool? ?? true;
              final matchesSearch = _search.isEmpty || name.contains(_search);
              final matchesFilter = _filter == 'all' || !isAvail;
              return matchesSearch && matchesFilter;
            }).toList();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Menu & 86'd Stock",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: _darkText,
                        ),
                      ),
                      Text(
                        'Barista Station #1 • Synced in real-time with Firebase',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11.5,
                          color: _mutedText,
                        ),
                      ),
                    ],
                  ),
                ),

                // Search bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: TextField(
                      onChanged: (v) =>
                          setState(() => _search = v.trim().toLowerCase()),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        icon: const Icon(Icons.search, color: _mutedText),
                        hintText: 'Search drinks, pastries...',
                        hintStyle: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          color: _mutedText,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Filter Chips
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      _chip('all', 'All Items (${docs.length})'),
                      const SizedBox(width: 8),
                      _chip('out', "86'd / Out ($outCount)"),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final doc = filtered[index];
                      final data = doc.data();
                      final name = data['name']?.toString() ?? 'Item';
                      final category = data['category']?.toString() ?? '';
                      final price =
                          (data['price'] as num?)?.toDouble() ?? 0.0;
                      final image = data['image']?.toString() ?? '';
                      final isAvailable = data['isAvailable'] as bool? ?? true;

                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: image.isNotEmpty
                                  ? Image.network(
                                      image,
                                      width: 54,
                                      height: 54,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) => Container(
                                        width: 54,
                                        height: 54,
                                        color: const Color(0xFFF3EAE0),
                                        child: const Icon(Icons.coffee,
                                            color: _brown),
                                      ),
                                    )
                                  : Container(
                                      width: 54,
                                      height: 54,
                                      color: const Color(0xFFF3EAE0),
                                      child: const Icon(Icons.coffee,
                                          color: _brown),
                                    ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    name,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: _darkText,
                                    ),
                                  ),
                                  Text(
                                    '$category • \$${price.toStringAsFixed(2)}',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11.5,
                                      color: _mutedText,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    isAvailable ? '• In Stock' : "• 86'd / Out",
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: isAvailable
                                          ? _green
                                          : Colors.red.shade700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Switch(
                              value: isAvailable,
                              activeTrackColor: _green,
                              onChanged: (val) {
                                FirebaseFirestore.instance
                                    .collection('products')
                                    .doc(doc.id)
                                    .update({'isAvailable': val});
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                if (widget.baristaLevel >= 3)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    child: SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AddProductScreen(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.add, size: 18),
                        label: Text(
                          'Add New Product',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _brown,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _chip(String key, String label) {
    final active = _filter == key;
    return GestureDetector(
      onTap: () => setState(() => _filter = key),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: active ? _brown : Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: active ? Colors.white : _darkText,
          ),
        ),
      ),
    );
  }
}
