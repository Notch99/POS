import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/localization/locale_cubit.dart';
import '../cart_screen/cubits/cart_cubit.dart';
import '../orders_screen/cubits/orders_cubit.dart';
import '../orders_screen/orders_screen.dart';

class CheckoutPaymentScreen extends StatefulWidget {
  const CheckoutPaymentScreen({super.key});

  @override
  State<CheckoutPaymentScreen> createState() => _CheckoutPaymentScreenState();
}

class _CheckoutPaymentScreenState extends State<CheckoutPaymentScreen> {
  static const _bgColor = Color(0xFFFFF8F1);
  static const _brown = Color(0xFF8B6F5A);
  static const _darkText = Color(0xFF1D1B17);
  static const _mutedText = Color(0xFF7C6C60);
  static const _green = Color(0xFF2E7D32);

  String _contactName = 'Alex Morgan';
  String _contactPhone = '+1 (555) 382-9102';
  String _contactEmail = 'alex.m@example.com';

  String _paymentMethod = 'card'; // 'card' | 'cash'
  bool _showDetails = false;
  double _discountRate = 0.0;
  final TextEditingController _promoController = TextEditingController();

  @override
  void dispose() {
    _promoController.dispose();
    super.dispose();
  }

  void _applyPromo() {
    final code = _promoController.text.trim().toUpperCase();
    if (code == 'ROAST10') {
      setState(() => _discountRate = 0.10);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Promo ROAST10 applied (10% off)!'),
          backgroundColor: _green,
        ),
      );
    } else {
      setState(() => _discountRate = 0.0);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid promo code. Try ROAST10'),
          backgroundColor: _brown,
        ),
      );
    }
  }

  Future<void> _editContactDialog() async {
    final nameCtrl = TextEditingController(text: _contactName);
    final phoneCtrl = TextEditingController(text: _contactPhone);
    final emailCtrl = TextEditingController(text: _contactEmail);

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _bgColor,
        title: Text(
          'Edit Pickup Contact',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            TextField(
              controller: phoneCtrl,
              decoration: const InputDecoration(labelText: 'Phone'),
            ),
            TextField(
              controller: emailCtrl,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: _brown),
            onPressed: () {
              setState(() {
                _contactName = nameCtrl.text.trim().isEmpty
                    ? _contactName
                    : nameCtrl.text.trim();
                _contactPhone = phoneCtrl.text.trim().isEmpty
                    ? _contactPhone
                    : phoneCtrl.text.trim();
                _contactEmail = emailCtrl.text.trim().isEmpty
                    ? _contactEmail
                    : emailCtrl.text.trim();
              });
              Navigator.pop(ctx);
            },
            child: const Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final cartCubit = context.watch<CartCubit>();
    final subtotal = cartCubit.subtotal;
    final discount = subtotal * _discountRate;
    final tax = (subtotal - discount) * 0.05;
    final totalDue = (subtotal - discount) + tax;

    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: _bgColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: _darkText),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.checkoutPayment,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: _darkText,
              ),
            ),
            Text(
              'Atelier Roast • Downtown',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                color: _mutedText,
              ),
            ),
          ],
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: CircleAvatar(
              radius: 17,
              backgroundColor: Color(0xFFF3EAE0),
              child: Icon(Icons.coffee, size: 18, color: _brown),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Progress Stepper
            Container(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  _stepCircle(Icons.check, 'Cart', _green, true),
                  Expanded(
                    child: Container(
                      height: 2,
                      color: _green,
                      margin: const EdgeInsets.only(bottom: 18),
                    ),
                  ),
                  _stepCircle(Icons.credit_card, 'Payment', _brown, true),
                  Expanded(
                    child: Container(
                      height: 2,
                      color: const Color(0xFFE8DDD2),
                      margin: const EdgeInsets.only(bottom: 18),
                    ),
                  ),
                  _stepCircle(
                    Icons.check_circle_outline,
                    'Ready',
                    const Color(0xFFD5C7BA),
                    false,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Store & Items Expandable Bar
            GestureDetector(
              onTap: () => setState(() => _showDetails = !_showDetails),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5EDE4),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: const BoxDecoration(
                            color: Color(0xFFE6D8CA),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.coffee,
                            size: 18,
                            color: _darkText,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Downtown Roastery',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: _darkText,
                                ),
                              ),
                              Text(
                                '${cartCubit.totalCount} handcrafted items • \$${totalDue.toStringAsFixed(2)}',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11.5,
                                  color: _mutedText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          'Details',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: _brown,
                          ),
                        ),
                        Icon(
                          _showDetails
                              ? Icons.keyboard_arrow_up
                              : Icons.keyboard_arrow_down,
                          size: 18,
                          color: _brown,
                        ),
                      ],
                    ),
                    if (_showDetails) ...[
                      const Divider(color: Color(0xFFE6D8CA), height: 20),
                      ...cartCubit.items.map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  '${item.quantity}x ${item.name} (${item.size})',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    color: _darkText,
                                  ),
                                ),
                              ),
                              Text(
                                '\$${item.totalPrice.toStringAsFixed(2)}',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: _darkText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Pickup Contact Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.person_pin_outlined,
                            size: 18,
                            color: _brown,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Pickup Contact',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: _darkText,
                            ),
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: _editContactDialog,
                        child: Text(
                          'Edit',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: _brown,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFDF8F2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        _contactRow('Name', _contactName),
                        const SizedBox(height: 6),
                        _contactRow('Phone', _contactPhone),
                        const SizedBox(height: 6),
                        _contactRow('Receipt to', _contactEmail),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // Payment Method Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Payment Method',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: _darkText,
                  ),
                ),
                Row(
                  children: [
                    const Icon(Icons.lock_outline, size: 13, color: _green),
                    const SizedBox(width: 4),
                    Text(
                      'Encrypted',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: _green,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 10),

            // Credit / Debit Card Option
            GestureDetector(
              onTap: () => setState(() => _paymentMethod = 'card'),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _paymentMethod == 'card'
                        ? _brown
                        : const Color(0xFFF0E7DD),
                    width: 1.5,
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _radioDot(_paymentMethod == 'card'),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.isAr
                                    ? 'فيزا / بطاقة عند الكاشير'
                                    : 'Card at Counter (Visa / Mastercard)',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: _darkText,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                s.isAr
                                    ? 'ادفع بالفيزا عبر ماكينة الكاشير عند استلام الطلب.'
                                    : 'Pay with your Visa or card at the cashier terminal upon pickup.',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11.5,
                                  color: _mutedText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.credit_card, size: 20, color: _brown),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Cash at Counter Option
            GestureDetector(
              onTap: () => setState(() => _paymentMethod = 'cash'),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _paymentMethod == 'cash'
                        ? _brown
                        : const Color(0xFFF0E7DD),
                    width: 1.5,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _radioDot(_paymentMethod == 'cash'),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.cashAtCounter,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: _darkText,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            s.cashDesc,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11.5,
                              color: _mutedText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.payments_outlined, size: 20, color: _mutedText),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Gift or Promo Code
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Gift or Promo Code',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _mutedText,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 44,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFDF8F2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: TextField(
                            controller: _promoController,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              color: _darkText,
                            ),
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              icon: const Icon(
                                Icons.sell_outlined,
                                size: 17,
                                color: _mutedText,
                              ),
                              hintText: 'E.G. ROAST10',
                              hintStyle: GoogleFonts.plusJakartaSans(
                                fontSize: 12.5,
                                color: const Color(0xFFB5A99F),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        height: 44,
                        child: ElevatedButton(
                          onPressed: _applyPromo,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFEFE2D6),
                            foregroundColor: _darkText,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: Text(
                            'Apply',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Payment Breakdown
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Payment Breakdown',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: _darkText,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _breakdownRow(
                    'Subtotal',
                    '\$${subtotal.toStringAsFixed(2)}',
                  ),
                  const SizedBox(height: 6),
                  _breakdownRow(
                    'Sales Tax & Roastery Levy',
                    '\$${tax.toStringAsFixed(2)}',
                  ),
                  if (discount > 0) ...[
                    const SizedBox(height: 6),
                    _breakdownRow(
                      'Promo Discount (10%)',
                      '-\$${discount.toStringAsFixed(2)}',
                      color: _green,
                    ),
                  ],
                  const SizedBox(height: 6),
                  _breakdownRow(
                    'Reusable Cup Credit',
                    '-\$0.00',
                    color: _green,
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFDF8F2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total Due',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: _darkText,
                              ),
                            ),
                            Text(
                              'Includes all local taxes',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10.5,
                                color: _mutedText,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '\$${totalDue.toStringAsFixed(2)}',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: _brown,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // Confirm Order & Pay Button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: cartCubit.items.isEmpty
                    ? null
                    : () async {
                        await context.read<OrdersCubit>().placeOrder(
                              items: cartCubit.items,
                              total: totalDue,
                              paymentMethod: _paymentMethod == 'card'
                                  ? 'Credit / Debit Card'
                                  : 'Cash at Counter',
                              customerName: _contactName,
                            );
                        cartCubit.clearCart();
                        if (!context.mounted) return;
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                const OrdersScreen(showBackButton: true),
                          ),
                        );
                      },
                icon: const Icon(Icons.shopping_bag_outlined, size: 18),
                label: Text(
                  '${s.confirmAndPay} \$${totalDue.toStringAsFixed(2)}',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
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

            const SizedBox(height: 10),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.verified_user_outlined,
                    size: 13, color: _green),
                const SizedBox(width: 4),
                Text(
                  '256-bit SSL Secure Checkout • Fresh Roast Guarantee',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10.5,
                    color: _mutedText,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _stepCircle(IconData icon, String label, Color color, bool active) {
    return Column(
      children: [
        CircleAvatar(
          radius: 14,
          backgroundColor: active ? color : const Color(0xFFF3EAE0),
          child: Icon(
            icon,
            size: 15,
            color: active ? Colors.white : _mutedText,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            color: active ? color : _mutedText,
          ),
        ),
      ],
    );
  }

  Widget _contactRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(fontSize: 12, color: _mutedText),
        ),
        Text(
          value,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: _darkText,
          ),
        ),
      ],
    );
  }

  Widget _radioDot(bool selected) {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? _brown : const Color(0xFFD5C7BA),
          width: 2,
        ),
      ),
      child: selected
          ? const Center(
              child: CircleAvatar(radius: 5, backgroundColor: _brown),
            )
          : null,
    );
  }

  Widget _breakdownRow(String label, String value, {Color? color}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12.5,
            color: color ?? _mutedText,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: color ?? _darkText,
          ),
        ),
      ],
    );
  }
}
