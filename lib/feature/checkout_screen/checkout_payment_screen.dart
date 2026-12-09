import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/localization/locale_cubit.dart';
import '../../core/notifications/notification_service.dart';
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

  static const _prefsContactNameKey = 'customer_pickup_name';
  static const _prefsContactPhoneKey = 'customer_pickup_phone';
  static const _prefsContactEmailKey = 'customer_pickup_email';

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  String _paymentMethod = 'card'; // 'card' | 'cash'
  bool _showDetails = false;
  bool _isSubmitting = false;
  String _idempotencyKey = OrdersCubit.generateIdempotencyKey();
  double _discountRate = 0.0;
  final TextEditingController _promoController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadSavedContact();
  }

  Future<void> _loadSavedContact() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _nameController.text = prefs.getString(_prefsContactNameKey) ?? '';
      _phoneController.text = prefs.getString(_prefsContactPhoneKey) ?? '';
      _emailController.text = prefs.getString(_prefsContactEmailKey) ?? '';
    });
  }

  Future<void> _saveContactPrefs(String name, String phone, String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsContactNameKey, name);
    await prefs.setString(_prefsContactPhoneKey, phone);
    await prefs.setString(_prefsContactEmailKey, email);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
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

  void _clearContactFields() {
    setState(() {
      _nameController.clear();
      _phoneController.clear();
      _emailController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final cartCubit = context.watch<CartCubit>();
    final subtotal = cartCubit.subtotal;
    final discount = subtotal * _discountRate;
    final rawTax = cartCubit.tax;
    final tax = subtotal > 0 ? rawTax * ((subtotal - discount) / subtotal) : 0.0;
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
                                '${cartCubit.totalCount} ${s.itemsSelected} • ${s.currency(totalDue)}',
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
                                s.currency(item.totalPrice),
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
                crossAxisAlignment: CrossAxisAlignment.start,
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
                            s.pickupContact,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: _darkText,
                            ),
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: _clearContactFields,
                        child: Text(
                          s.isAr ? 'مسح' : 'Clear',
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
                  _contactField(
                    controller: _nameController,
                    label: s.name,
                    hint: s.isAr ? 'اكتب اسمك الكامل' : 'Enter your name',
                    icon: Icons.person_outline,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 10),
                  _contactField(
                    controller: _phoneController,
                    label: s.phone,
                    hint: s.isAr ? 'مثال: 01012345678' : 'e.g. 01012345678',
                    icon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 10),
                  _contactField(
                    controller: _emailController,
                    label: s.isAr
                        ? '${s.receiptTo} (اختياري)'
                        : '${s.receiptTo} (optional)',
                    hint: s.isAr
                        ? 'البريد الإلكتروني لإرسال الإيصال'
                        : 'Email for receipt',
                    icon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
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
                    s.subtotal,
                    s.currency(subtotal),
                  ),
                  if (tax > 0) ...[
                    const SizedBox(height: 6),
                    _breakdownRow(
                      s.taxLabel,
                      s.currency(tax),
                    ),
                  ],
                  if (discount > 0) ...[
                    const SizedBox(height: 6),
                    _breakdownRow(
                      '${s.discountsGivenLabel} (10%)',
                      '-${s.currency(discount)}',
                      color: _green,
                    ),
                  ],
                  const SizedBox(height: 6),
                  _breakdownRow(
                    s.isAr ? 'رصيد الكوب القابل لإعادة الاستخدام' : 'Reusable Cup Credit',
                    '-${s.currency(0)}',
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
                              s.totalDue,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: _darkText,
                              ),
                            ),
                            Text(
                              s.isAr ? 'شامل الضرائب' : 'Includes all local taxes',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10.5,
                                color: _mutedText,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          s.currency(totalDue),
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
                onPressed: cartCubit.items.isEmpty || _isSubmitting
                    ? null
                    : () async {
                        final customerName = _nameController.text.trim();
                        final customerPhone = _phoneController.text.trim();
                        final customerEmail = _emailController.text.trim();
                        if (customerName.isEmpty || customerPhone.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                s.isAr
                                    ? 'من فضلك أدخل الاسم ورقم الهاتف للاستلام'
                                    : 'Please enter your name and phone number for pickup',
                              ),
                              backgroundColor: Colors.red.shade700,
                            ),
                          );
                          return;
                        }
                        setState(() => _isSubmitting = true);
                        try {
                          await _saveContactPrefs(
                            customerName,
                            customerPhone,
                            customerEmail,
                          );
                          if (!NotificationService
                              .instance.permissionGranted.value) {
                            await NotificationService.instance
                                .requestPermission();
                          }
                          if (!context.mounted) return;
                          await context.read<OrdersCubit>().placeOrder(
                                items: cartCubit.items,
                                total: totalDue,
                                discount: discount,
                                paymentMethod: _paymentMethod == 'card'
                                    ? 'Credit / Debit Card'
                                    : 'Cash at Counter',
                                customerName: customerName,
                                customerPhone: customerPhone,
                                customerEmail: customerEmail,
                                idempotencyKey: _idempotencyKey,
                              );
                          cartCubit.clearCart();
                          _idempotencyKey = OrdersCubit.generateIdempotencyKey();
                          if (!context.mounted) return;
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  const OrdersScreen(showBackButton: true),
                            ),
                          );
                        } catch (_) {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(s.orderFailedRetry),
                                backgroundColor: Colors.red.shade700,
                              ),
                            );
                          }
                        } finally {
                          if (mounted) {
                            setState(() => _isSubmitting = false);
                          }
                        }
                      },
                icon: _isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.shopping_bag_outlined, size: 18),
                label: Text(
                  _isSubmitting
                      ? s.confirmingOrder
                      : '${s.confirmAndPay} • ${s.currency(totalDue)}',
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

  Widget _contactField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      style: GoogleFonts.plusJakartaSans(
        fontSize: 13.5,
        fontWeight: FontWeight.w600,
        color: _darkText,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: GoogleFonts.plusJakartaSans(
          fontSize: 12.5,
          color: _mutedText,
        ),
        hintStyle: GoogleFonts.plusJakartaSans(
          fontSize: 12.5,
          color: const Color(0xFFB3A79C),
        ),
        prefixIcon: Icon(icon, size: 18, color: _brown),
        filled: true,
        fillColor: const Color(0xFFFDF8F2),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE8DDD2)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE8DDD2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _brown, width: 1.5),
        ),
      ),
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
