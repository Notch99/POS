import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/localization/locale_cubit.dart';
import '../../core/supabase/supabase_config.dart';
import '../cart_screen/cubits/cart_cubit.dart';
import '../orders_screen/cubits/orders_cubit.dart';

class StaffNewOrderScreen extends StatefulWidget {
  const StaffNewOrderScreen({super.key});

  @override
  State<StaffNewOrderScreen> createState() => _StaffNewOrderScreenState();
}

class _StaffNewOrderScreenState extends State<StaffNewOrderScreen> {
  static const _bgColor = Color(0xFFFFF8F1);
  static const _brown = Color(0xFF7D624E);
  static const _darkText = Color(0xFF1D1B17);
  static const _mutedText = Color(0xFF7C6C60);
  static const _green = Color(0xFF2E7D32);

  final List<CartItem> _posItems = [];
  final TextEditingController _customerCtrl = TextEditingController();
  String _paymentMethod = 'Cash at Counter';
  String _selectedCategory = 'All';
  bool _submitting = false;
  String _idempotencyKey = OrdersCubit.generateIdempotencyKey();

  double get _subtotal =>
      _posItems.fold(0, (total, item) => total + item.totalPrice);
  double get _tax =>
      _posItems.fold(0, (total, item) => total + item.totalTax);
  double get _total => _subtotal + _tax;
  int get _totalCount => _posItems.fold(0, (total, item) => total + item.quantity);

  @override
  void dispose() {
    _customerCtrl.dispose();
    super.dispose();
  }

  void _addProduct(String docId, Map<String, dynamic> data, AppStrings s) {
    final name = data['name']?.toString() ?? 'Item';
    final category = data['category']?.toString() ?? '';
    final image = data['image']?.toString() ?? '';
    final price = (data['price'] as num?)?.toDouble() ?? 0.0;
    final cost = (data['cost'] as num?)?.toDouble();
    final taxRate = (data['taxRate'] as num?)?.toDouble() ?? 0.0;
    final autoTrack = data['autoTrackInventory'] as bool? ?? true;
    final int? stock = autoTrack ? (data['stock'] as num?)?.toInt() : null;

    final currentInCart = _posItems
        .where((i) => i.productId == docId || i.name == name)
        .fold<int>(0, (total, i) => total + i.quantity);

    if (stock != null && currentInCart >= stock) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(s.maxStockReachedMsg(stock)),
          backgroundColor: Colors.orange.shade800,
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    setState(() {
      final idx =
          _posItems.indexWhere((i) => i.productId == docId || i.name == name);
      if (idx != -1) {
        _posItems[idx].quantity++;
      } else {
        _posItems.add(
          CartItem(
            productId: docId,
            name: name,
            category: category,
            image: image,
            unitPrice: price,
            unitCost: cost,
            taxRate: taxRate,
            quantity: 1,
            size: 'Regular',
            customSummary: 'POS Counter Order',
          ),
        );
      }
    });
  }

  Future<void> _submitOrder(AppStrings s) async {
    if (_posItems.isEmpty || _submitting) return;
    setState(() => _submitting = true);
    try {
      await context.read<OrdersCubit>().placeOrder(
            items: _posItems,
            total: _total,
            paymentMethod: _paymentMethod,
            customerName: _customerCtrl.text.trim().isEmpty
                ? 'Walk-in Guest'
                : _customerCtrl.text.trim(),
            isCustomerOrder: false,
            idempotencyKey: _idempotencyKey,
          );
      _idempotencyKey = OrdersCubit.generateIdempotencyKey();
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(s.posOrderSentToast),
          backgroundColor: _green,
        ),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: _bgColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: _darkText),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          s.posRegisterNewOrder,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: _darkText,
          ),
        ),
      ),
      body: Column(
        children: [
          // Customer Name & Payment Method bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 42,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TextField(
                      controller: _customerCtrl,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        color: _darkText,
                      ),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        icon: const Icon(Icons.person_outline, size: 17),
                        hintText: s.walkInGuestDefault,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text(
                    s.cashShort,
                    style: const TextStyle(fontSize: 11.5),
                  ),
                  selected: _paymentMethod == 'Cash at Counter',
                  selectedColor: _brown,
                  labelStyle: TextStyle(
                    color: _paymentMethod == 'Cash at Counter'
                        ? Colors.white
                        : _darkText,
                  ),
                  onSelected: (_) =>
                      setState(() => _paymentMethod = 'Cash at Counter'),
                ),
                const SizedBox(width: 6),
                ChoiceChip(
                  label: Text(
                    s.cardShort,
                    style: const TextStyle(fontSize: 11.5),
                  ),
                  selected: _paymentMethod == 'Credit / Debit Card',
                  selectedColor: _brown,
                  labelStyle: TextStyle(
                    color: _paymentMethod == 'Credit / Debit Card'
                        ? Colors.white
                        : _darkText,
                  ),
                  onSelected: (_) =>
                      setState(() => _paymentMethod = 'Credit / Debit Card'),
                ),
              ],
            ),
          ),

          // Category Chips
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: ['All', 'Coffee', 'Hot Drinks', 'Cold Drinks', 'Pastries']
                  .map((cat) {
                final active = _selectedCategory == cat;
                return Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedCategory = cat),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: active ? _brown : Colors.white,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Center(
                        child: Text(
                          s.translateCategory(cat),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: active ? Colors.white : _darkText,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 12),

          // Live Products Grid from Supabase
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: SupabaseConfig.client
                  .from('products')
                  .stream(primaryKey: ['id']),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(color: _brown),
                  );
                }
                final docs = (snapshot.data ?? []).where((data) {
                  final avail = data['isAvailable'] as bool? ?? true;
                  final cat = data['category']?.toString() ?? '';
                  return avail &&
                      (_selectedCategory == 'All' || cat == _selectedCategory);
                }).toList();

                return GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 0.95,
                  ),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data = docs[index];
                    final docId = data['id']?.toString() ?? '';
                    final name = data['name']?.toString() ?? 'Item';
                    final price = (data['price'] as num?)?.toDouble() ?? 0.0;
                    final img = data['image']?.toString() ?? '';
                    final int? stock =
                        (data['autoTrackInventory'] as bool? ?? true)
                            ? (data['stock'] as num?)?.toInt()
                            : null;
                    final int lowAlert =
                        (data['lowStockAlert'] as num?)?.toInt() ?? 8;
                    final inCartQty = _posItems
                        .where((i) => i.productId == docId || i.name == name)
                        .fold(0, (total, i) => total + i.quantity);

                    return GestureDetector(
                      onTap: () => _addProduct(docId, data, s),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: inCartQty > 0
                              ? Border.all(color: _brown, width: 1.5)
                              : null,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: img.isNotEmpty
                                        ? Image.network(
                                            img,
                                            width: double.infinity,
                                            height: double.infinity,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, _, _) =>
                                                const Center(
                                              child: Icon(Icons.coffee,
                                                  color: _brown),
                                            ),
                                          )
                                        : const Center(
                                            child: Icon(Icons.coffee,
                                                color: _brown),
                                          ),
                                  ),
                                  if (inCartQty > 0)
                                    PositionedDirectional(
                                      top: 6,
                                      end: 6,
                                      child: CircleAvatar(
                                        radius: 12,
                                        backgroundColor: _brown,
                                        child: Text(
                                          '$inCartQty',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                  if (stock != null && stock <= lowAlert)
                                    PositionedDirectional(
                                      bottom: 6,
                                      start: 6,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.orange.shade900
                                              .withValues(alpha: 0.9),
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          s.onlyLeftBadge(stock),
                                          style: GoogleFonts.plusJakartaSans(
                                            color: Colors.white,
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: _darkText,
                              ),
                            ),
                            Text(
                              s.currency(price),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: _brown,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // Bottom Submit Order Bar
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            color: Colors.white,
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        s.itemsCountLabel(_totalCount),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11.5,
                          color: _mutedText,
                        ),
                      ),
                      Text(
                        s.currency(_total),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: _darkText,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 14),
                  if (_posItems.isNotEmpty)
                    IconButton(
                      onPressed: () => setState(() => _posItems.clear()),
                      icon: const Icon(Icons.delete_outline, color: _mutedText),
                    ),
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _posItems.isEmpty || _submitting
                            ? null
                            : () => _submitOrder(s),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _brown,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          _submitting ? s.sending : s.placePosOrder,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
