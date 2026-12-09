import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/localization/locale_cubit.dart';
import '../orders_screen/cubits/orders_cubit.dart';
import 'order_expedite_screen.dart';

class LiveOrderQueueScreen extends StatefulWidget {
  final int baristaLevel;

  const LiveOrderQueueScreen({super.key, this.baristaLevel = 3});

  @override
  State<LiveOrderQueueScreen> createState() => _LiveOrderQueueScreenState();
}

class _LiveOrderQueueScreenState extends State<LiveOrderQueueScreen> {
  static const _bgColor = Color(0xFFFFF8F1);
  static const _brown = Color(0xFF7D624E);
  static const _darkText = Color(0xFF1D1B17);
  static const _mutedText = Color(0xFF7C6C60);
  static const _green = Color(0xFF2E7D32);

  String _selectedTab = 'new'; // 'new', 'preparing', 'ready'

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return BlocBuilder<OrdersCubit, OrdersState>(
      builder: (context, state) {
        final cubit = context.read<OrdersCubit>();
        final orders = cubit.allOrders;

        final newOrders = orders.where((o) => o.status == 'new').toList();
        final prepOrders =
            orders.where((o) => o.status == 'preparing').toList();
        final readyOrders = orders.where((o) => o.status == 'ready').toList();

        final displayed = _selectedTab == 'new'
            ? newOrders
            : (_selectedTab == 'preparing' ? prepOrders : readyOrders);

        return Scaffold(
          backgroundColor: _bgColor,
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.liveOrderQueue,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: _darkText,
                              ),
                            ),
                            Text(
                              s.totalOrdersSynced(orders.length),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11.5,
                                color: _mutedText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE3F3E6),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            const CircleAvatar(
                                radius: 3.5, backgroundColor: _green),
                            const SizedBox(width: 5),
                            Text(
                              s.live,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: _green,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Filter Tabs
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0E7DD),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      _tab('new', s.newOrders, newOrders.length),
                      _tab('preparing', s.preparing, prepOrders.length),
                      _tab('ready', s.ready, readyOrders.length),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                Expanded(
                  child: displayed.isEmpty
                      ? Center(
                          child: Text(
                            s.noOrdersInQueue,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              color: _mutedText,
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                          itemCount: displayed.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final order = displayed[index];
                            return GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        OrderExpediteScreen(orderId: order.id),
                                  ),
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(18),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x0F7C5E43),
                                      blurRadius: 8,
                                      offset: Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          children: [
                                            Text(
                                              s.orderCodeLabel(order.code),
                                              style: GoogleFonts.plusJakartaSans(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w700,
                                                color: _darkText,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 3,
                                              ),
                                              decoration: BoxDecoration(
                                                color: order.status == 'new'
                                                    ? const Color(0xFFFDE8E8)
                                                    : const Color(0xFFE3F3E6),
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                              child: Text(
                                                s.queueStatusBadge(order.status),
                                                style:
                                                    GoogleFonts.plusJakartaSans(
                                                  fontSize: 10.5,
                                                  fontWeight: FontWeight.w600,
                                                  color: order.status == 'new'
                                                      ? Colors.red.shade700
                                                      : _green,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            Text(
                                              s.currency(order.total),
                                              style: GoogleFonts.plusJakartaSans(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w700,
                                                color: _darkText,
                                              ),
                                            ),
                                            Text(
                                              s.translatePaymentMethod(
                                                  order.paymentMethod),
                                              style: GoogleFonts.plusJakartaSans(
                                                fontSize: 10.5,
                                                color: _mutedText,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    ...order.items.map((item) {
                                      final details = [
                                        item.size,
                                        item.milk,
                                        item.temperature,
                                      ]
                                          .where((v) => v.trim().isNotEmpty)
                                          .map(s.translateOption)
                                          .join(' • ');

                                      return Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 8),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 7,
                                                vertical: 3,
                                              ),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFF3EAE0),
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                              ),
                                              child: Text(
                                                '${item.quantity}x',
                                                style:
                                                    GoogleFonts.plusJakartaSans(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w700,
                                                  color: _brown,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    item.name,
                                                    style: GoogleFonts
                                                        .plusJakartaSans(
                                                      fontSize: 13.5,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: _darkText,
                                                    ),
                                                  ),
                                                  if (details.isNotEmpty)
                                                    Text(
                                                      details,
                                                      style: GoogleFonts
                                                          .plusJakartaSans(
                                                        fontSize: 11,
                                                        color: _mutedText,
                                                      ),
                                                    ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }),
                                    const SizedBox(height: 8),
                                    if (order.status == 'new')
                                      Row(
                                        children: [
                                          Expanded(
                                            child: ElevatedButton.icon(
                                              onPressed: () {
                                                cubit.updateOrderStatus(
                                                  order.id,
                                                  'preparing',
                                                );
                                                ScaffoldMessenger.of(context)
                                                    .showSnackBar(
                                                  SnackBar(
                                                    content: Text(
                                                        '${order.code} → ${s.preparing}'),
                                                    backgroundColor: _brown,
                                                    duration: const Duration(
                                                        seconds: 1),
                                                  ),
                                                );
                                              },
                                              icon: const Icon(
                                                Icons.check_circle_outline,
                                                size: 17,
                                              ),
                                              label: Text(s.acceptOrder),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: _brown,
                                                foregroundColor: Colors.white,
                                                elevation: 0,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                              ),
                                            ),
                                          ),
                                          if (widget.baristaLevel >= 3) ...[
                                            const SizedBox(width: 10),
                                            TextButton(
                                              onPressed: () =>
                                                  cubit.cancelOrder(order.id),
                                              child: Text(
                                                s.decline,
                                                style:
                                                    GoogleFonts.plusJakartaSans(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w600,
                                                  color: Colors.red.shade700,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],
                                      )
                                    else if (order.status == 'preparing')
                                      SizedBox(
                                        width: double.infinity,
                                        child: ElevatedButton.icon(
                                          onPressed: () {
                                            cubit.updateOrderStatus(
                                              order.id,
                                              'ready',
                                            );
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  s.orderReadyToast(order.code),
                                                ),
                                                backgroundColor: _green,
                                                duration:
                                                    const Duration(seconds: 2),
                                              ),
                                            );
                                          },
                                          icon: const Icon(
                                            Icons.check_circle_outline,
                                            size: 17,
                                          ),
                                          label: Text(s.markAsReady),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: _green,
                                            foregroundColor: Colors.white,
                                            elevation: 0,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _tab(String key, String label, int count) {
    final active = _selectedTab == key;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTab = key),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: active ? _brown : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: active ? Colors.white : _darkText,
                  ),
                ),
              ),
              const SizedBox(width: 5),
              CircleAvatar(
                radius: 9,
                backgroundColor: active
                    ? Colors.white24
                    : const Color(0xFFE3D7CA),
                child: Text(
                  '$count',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: active ? Colors.white : _darkText,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
