import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/localization/locale_cubit.dart';
import '../orders_screen/cubits/orders_cubit.dart';

class OrderExpediteScreen extends StatefulWidget {
  final String orderId;

  const OrderExpediteScreen({super.key, required this.orderId});

  @override
  State<OrderExpediteScreen> createState() => _OrderExpediteScreenState();
}

class _OrderExpediteScreenState extends State<OrderExpediteScreen> {
  static const _bgColor = Color(0xFFFFF8F1);
  static const _brown = Color(0xFF8B6F5A);
  static const _darkText = Color(0xFF1D1B17);
  static const _mutedText = Color(0xFF7C6C60);
  static const _green = Color(0xFF2E7D32);

  final Set<int> _checkedItems = {};

  String _formatTime(DateTime dt, bool isAr) {
    final hour = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
    final min = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? (isAr ? 'م' : 'PM') : (isAr ? 'ص' : 'AM');
    return '$hour:$min $period';
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return BlocBuilder<OrdersCubit, OrdersState>(
      builder: (context, state) {
        final cubit = context.read<OrdersCubit>();
        final order = cubit.allOrders.cast<OrderModel?>().firstWhere(
              (o) => o?.id == widget.orderId,
              orElse: () => null,
            );

        if (order == null) {
          return Scaffold(
            backgroundColor: _bgColor,
            appBar: AppBar(backgroundColor: _bgColor, elevation: 0),
            body: Center(child: Text(s.orderNotFoundOrDone)),
          );
        }

        final elapsed = DateTime.now().difference(order.createdAt).inMinutes;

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
                  s.orderExpedite,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: _darkText,
                  ),
                ),
                Text(
                  '${s.brandName} • ${s.branchShort}',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    color: _mutedText,
                  ),
                ),
              ],
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const CircleAvatar(radius: 4, backgroundColor: _green),
                        const SizedBox(width: 6),
                        Text(
                          s.liveExpediteStation,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: _mutedText,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      s.posTerminalSynced,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10.5,
                        color: _green,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Header Card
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
                              Text(
                                order.code,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: _darkText,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF3EAE0),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  s.pickupBadge,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                    color: _brown,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF3EAE0),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  s.minsElapsed(elapsed),
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                    color: _brown,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _formatTime(order.createdAt, s.isAr),
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 10.5,
                                  color: _mutedText,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        s.translateOption(order.customerName),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: _brown,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        s.mobileAppPickup,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11.5,
                          color: _mutedText,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // Preparation Status Switcher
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
                          Text(
                            s.preparationStatus,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: _mutedText,
                            ),
                          ),
                          Text(
                            s.statusLabel(order.status),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: _brown,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _statusTab(s, cubit, order, 'new', s.receivedLabel,
                              Icons.receipt_outlined),
                          const SizedBox(width: 8),
                          _statusTab(s, cubit, order, 'preparing', s.preparing,
                              Icons.coffee),
                          const SizedBox(width: 8),
                          _statusTab(s, cubit, order, 'ready', s.ready,
                              Icons.check_circle_outline),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Kitchen Fulfillment
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      s.kitchenFulfillment,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: _darkText,
                      ),
                    ),
                    Text(
                      s.itemsComplete(_checkedItems.length, order.items.length),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        color: _mutedText,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ...List.generate(order.items.length, (index) {
                  final item = order.items[index];
                  final checked = _checkedItems.contains(index);
                  final tags = [
                    item.size,
                    item.milk,
                    item.roast,
                    item.temperature,
                  ].where((v) => v.trim().isNotEmpty).toList();

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        if (checked) {
                          _checkedItems.remove(index);
                        } else {
                          _checkedItems.add(index);
                        }
                      });
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: checked ? _green : Colors.transparent,
                              border: Border.all(
                                color:
                                    checked ? _green : const Color(0xFFD5C7BA),
                                width: 1.8,
                              ),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: checked
                                ? const Icon(Icons.check,
                                    size: 16, color: Colors.white)
                                : null,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${item.quantity}x ${item.name}',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w700,
                                          color: _darkText,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      s.currency(item.totalPrice),
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w600,
                                        color: _mutedText,
                                      ),
                                    ),
                                  ],
                                ),
                                if (tags.isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 4,
                                    children: tags
                                        .map((t) => _pill(s.translateOption(t)))
                                        .toList(),
                                  ),
                                ],
                                if (item.instructions.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF9F3EB),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      s.customerNote(item.instructions),
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 11.5,
                                        color: _brown,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),

                const SizedBox(height: 8),

                // Payment Summary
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
                          Text(
                            s.paymentSummary,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: _darkText,
                            ),
                          ),
                          Text(
                            s.settledVerified,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: _green,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      _sumRow(
                        s.tender,
                        s.translatePaymentMethod(order.paymentMethod),
                      ),
                      const SizedBox(height: 4),
                      _sumRow(
                        s.subtotal,
                        s.currency(order.subtotal),
                      ),
                      const SizedBox(height: 4),
                      _sumRow(
                        s.taxLabel,
                        s.currency(order.tax),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFDF8F2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              s.totalPaid,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: _darkText,
                              ),
                            ),
                            Text(
                              s.currency(order.total),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 19,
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

                const SizedBox(height: 16),

                // Mark as Ready CTA
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: order.status == 'ready'
                        ? null
                        : () {
                            cubit.updateOrderStatus(order.id, 'ready');
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(s.orderReadyToast(order.code)),
                                backgroundColor: _green,
                                duration: const Duration(seconds: 2),
                              ),
                            );
                            Navigator.pop(context);
                          },
                    icon: const Icon(Icons.check_circle_outline, size: 18),
                    label: Text(
                      order.status == 'ready'
                          ? s.alreadyReadyForPickup
                          : s.markAsReadyForPickup,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _green,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _statusTab(
    AppStrings s,
    OrdersCubit cubit,
    OrderModel order,
    String status,
    String label,
    IconData icon,
  ) {
    final active = order.status == status;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          cubit.updateOrderStatus(order.id, status);
          if (status == 'ready' && order.status != 'ready') {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(s.orderReadyToast(order.code)),
                backgroundColor: _green,
                duration: const Duration(seconds: 2),
              ),
            );
          }
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? _brown : const Color(0xFFF6EFE7),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Icon(icon, size: 16, color: active ? Colors.white : _mutedText),
              const SizedBox(height: 4),
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: active ? Colors.white : _darkText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pill(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFF3EAE0),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 10.5,
          color: _mutedText,
        ),
      ),
    );
  }

  Widget _sumRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: GoogleFonts.plusJakartaSans(fontSize: 12, color: _mutedText)),
        Text(value,
            style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5, fontWeight: FontWeight.w600, color: _darkText)),
      ],
    );
  }
}
