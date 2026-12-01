import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/localization/locale_cubit.dart';
import '../orders_screen/cubits/orders_cubit.dart';
import 'live_order_queue_screen.dart';
import 'menu_stock_screen.dart';
import 'order_expedite_screen.dart';
import 'qr_scanner_screen.dart';
import 'sales_reports_screen.dart';
import 'staff_new_order_screen.dart';

class PosDashboardScreen extends StatefulWidget {
  final String baristaName;
  final String baristaRole;
  final int baristaLevel;
  final String station;

  const PosDashboardScreen({
    super.key,
    required this.baristaName,
    required this.baristaRole,
    this.baristaLevel = 3,
    required this.station,
  });

  @override
  State<PosDashboardScreen> createState() => _PosDashboardScreenState();
}

class _PosDashboardScreenState extends State<PosDashboardScreen> {
  int _tabIndex = 0;

  static const _bgColor = Color(0xFFFFF8F1);
  static const _brown = Color(0xFF7D624E);
  static const _darkText = Color(0xFF1D1B17);
  static const _mutedText = Color(0xFF7C6C60);
  static const _green = Color(0xFF2E7D32);

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final pages = <Widget>[
      _buildDashboardBody(s),
      LiveOrderQueueScreen(baristaLevel: widget.baristaLevel),
      if (widget.baristaLevel >= 2)
        MenuStockScreen(baristaLevel: widget.baristaLevel),
      if (widget.baristaLevel >= 3) const SalesReportsScreen(),
    ];

    final navItems = <BottomNavigationBarItem>[
      BottomNavigationBarItem(
        icon: const Icon(Icons.dashboard_outlined),
        label: s.terminal,
      ),
      BottomNavigationBarItem(
        icon: const Icon(Icons.receipt_long_outlined),
        label: s.queue,
      ),
      if (widget.baristaLevel >= 2)
        BottomNavigationBarItem(
          icon: const Icon(Icons.inventory_2_outlined),
          label: s.stock,
        ),
      if (widget.baristaLevel >= 3)
        BottomNavigationBarItem(
          icon: const Icon(Icons.bar_chart_outlined),
          label: s.reports,
        ),
    ];

    final safeIndex = _tabIndex >= pages.length ? 0 : _tabIndex;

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
            Row(
              children: [
                Text(
                  'Atelier Roast',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: _darkText,
                  ),
                ),
                const SizedBox(width: 6),
                const CircleAvatar(radius: 2.5, backgroundColor: _brown),
                const SizedBox(width: 6),
                Text(
                  'Lv.${widget.baristaLevel} • ${widget.baristaRole}',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: _brown,
                  ),
                ),
              ],
            ),
            Text(
              'Downtown Roastery • ${widget.baristaName}',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                color: _mutedText,
              ),
            ),
          ],
        ),
      ),
      body: pages[safeIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: safeIndex,
        onTap: (i) => setState(() => _tabIndex = i),
        backgroundColor: Colors.white,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: _brown,
        unselectedItemColor: _mutedText,
        items: navItems,
      ),
    );
  }

  Widget _buildDashboardBody(AppStrings s) {
    return BlocBuilder<OrdersCubit, OrdersState>(
      builder: (context, state) {
        final orders = context.read<OrdersCubit>().allOrders;
        final totalOrders = orders.length;
        final gross = orders.fold<double>(0, (s, o) => s + o.total);
        final pending = orders.where((o) => o.status == 'new').length;
        final preparing = orders.where((o) => o.status == 'preparing').length;
        final fulfilled = orders.where((o) => o.status == 'ready').length;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Station Banner
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3EAE0),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE6D8CA),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.badge_outlined, color: _brown),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'POS TERMINAL 01 • Live Sync',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: _green,
                            ),
                          ),
                          Text(
                            '${widget.station} • ${widget.baristaName}',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: _darkText,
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
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          const CircleAvatar(
                              radius: 3.5, backgroundColor: _green),
                          const SizedBox(width: 5),
                          Text(
                            'Optimal',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: _darkText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              Text(
                'QUICK TERMINAL ACTIONS',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: _mutedText,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _actionBtn(
                      Icons.add_circle_outline,
                      s.isAr ? 'طلب جديد' : '+ New Order',
                      _brown,
                      Colors.white,
                      () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const StaffNewOrderScreen(),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _actionBtn(
                      Icons.qr_code_scanner,
                      s.isAr ? 'مسح QR' : 'Scan QR',
                      const Color(0xFFEAE0D5),
                      _darkText,
                      () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const QrScannerScreen(),
                          ),
                        );
                      },
                    ),
                  ),
                  if (widget.baristaLevel >= 2) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: _actionBtn(
                        Icons.inventory_2_outlined,
                        "86'd Stock",
                        const Color(0xFFEAE0D5),
                        _darkText,
                        () => setState(() => _tabIndex = 2),
                      ),
                    ),
                  ],
                  if (widget.baristaLevel >= 3) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: _actionBtn(
                        Icons.bar_chart,
                        'Reports',
                        const Color(0xFFEAE0D5),
                        _darkText,
                        () => setState(() => _tabIndex = 3),
                      ),
                    ),
                  ],
                ],
              ),

              const SizedBox(height: 18),

              Text(
                'LIVE METRICS & STATION VOLUME',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: _mutedText,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _metricBox(
                    'Total Orders',
                    '$totalOrders',
                    '+\$${gross.toStringAsFixed(2)} gross',
                    _green,
                  ),
                  const SizedBox(width: 10),
                  _metricBox(
                    'Pending Queue',
                    '$pending',
                    'Awaiting acceptance',
                    _mutedText,
                    bg: const Color(0xFFF6EBE0),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _metricBox(
                    'In Preparation',
                    '$preparing',
                    'Espresso & oven queue',
                    _mutedText,
                  ),
                  const SizedBox(width: 10),
                  _metricBox(
                    'Fulfilled',
                    '$fulfilled',
                    'Ready for pickup',
                    _green,
                  ),
                ],
              ),

              const SizedBox(height: 18),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'RECENT RUSH ACTIVITY',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                      color: _mutedText,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => setState(() => _tabIndex = 1),
                    child: Text(
                      'View All (${orders.length})',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: _brown,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              if (orders.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    'No live orders in Firebase yet. Place an order from the Menu to see it here in real time!',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      color: _mutedText,
                    ),
                  ),
                )
              else
                ...orders.take(5).map((order) {
                  final statusColor = order.status == 'ready'
                      ? _green
                      : (order.status == 'preparing'
                          ? _brown
                          : Colors.orange.shade800);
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
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: order.status == 'ready'
                                  ? const Color(0xFFE3F3E6)
                                  : const Color(0xFFF3EAE0),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              order.code.replaceAll('#A-', '#'),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: statusColor,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      'Ticket ${order.code}',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: _darkText,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF3EAE0),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        order.status.toUpperCase(),
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w700,
                                          color: statusColor,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  '${order.totalItems} items • ${order.customerName}',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11.5,
                                    color: _mutedText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '\$${order.total.toStringAsFixed(2)}',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: _darkText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }

  Widget _actionBtn(
    IconData icon,
    String label,
    Color bg,
    Color fg,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Icon(icon, color: fg, size: 20),
            const SizedBox(height: 6),
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _metricBox(
    String title,
    String value,
    String sub,
    Color subColor, {
    Color bg = Colors.white,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11.5,
                color: _mutedText,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: _darkText,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              sub,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: subColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
