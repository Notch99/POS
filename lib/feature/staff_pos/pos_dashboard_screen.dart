import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/localization/locale_cubit.dart';
import '../../core/supabase/supabase_config.dart';
import '../orders_screen/cubits/orders_cubit.dart';
import 'live_order_queue_screen.dart';
import 'menu_stock_screen.dart';
import 'order_expedite_screen.dart';
import 'qr_scanner_screen.dart';
import 'sales_reports_screen.dart';
import 'staff_management_screen.dart';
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
    final localeCubit = context.read<LocaleCubit>();

    final pages = <Widget>[
      _buildDashboardBody(s),
      LiveOrderQueueScreen(baristaLevel: widget.baristaLevel),
      if (widget.baristaLevel >= 2)
        MenuStockScreen(baristaLevel: widget.baristaLevel),
      if (widget.baristaLevel >= 3) const SalesReportsScreen(),
      if (widget.baristaLevel >= 3)
        StaffManagementScreen(currentBaristaName: widget.baristaName),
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
      if (widget.baristaLevel >= 3) ...[
        BottomNavigationBarItem(
          icon: const Icon(Icons.bar_chart_outlined),
          label: s.reports,
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.group_outlined),
          label: s.staffTeam,
        ),
      ],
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
                  s.brandName,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: _darkText,
                  ),
                ),
                const SizedBox(width: 6),
                const CircleAvatar(radius: 2.5, backgroundColor: _brown),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    '${s.levelShort(widget.baristaLevel)} • ${s.translateStaffRole(widget.baristaRole)}',
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: _brown,
                    ),
                  ),
                ),
              ],
            ),
            Text(
              '${s.branchName} • ${widget.baristaName}',
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                color: _mutedText,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: GestureDetector(
              onTap: localeCubit.toggleLanguage,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3EAE0),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.language, size: 14, color: _brown),
                    const SizedBox(width: 4),
                    Text(
                      localeCubit.isArabic ? 'EN' : 'عربي',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: _brown,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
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
        final gross = orders.fold<double>(0, (acc, o) => acc + o.total);
        final netProfit =
            orders.fold<double>(0, (acc, o) => acc + o.netProfit);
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
                            s.posTerminalLiveSync,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: _green,
                            ),
                          ),
                          Text(
                            '${s.translateStation(widget.station)} • ${widget.baristaName}',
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
                            s.optimal,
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

              const SizedBox(height: 12),

              if (widget.baristaLevel >= 2)
                StreamBuilder<List<Map<String, dynamic>>>(
                  stream: SupabaseConfig.client
                      .from('products')
                      .stream(primaryKey: ['id']),
                  builder: (context, prodSnap) {
                    final docs = prodSnap.data ?? const [];
                    int outCount = 0;
                    int lowCount = 0;
                    for (final data in docs) {
                      final isAvail = data['isAvailable'] as bool? ?? true;
                      final stock = (data['stock'] as num?)?.toInt() ??
                          (isAvail ? 25 : 0);
                      final lowAlert =
                          (data['lowStockAlert'] as num?)?.toInt() ?? 8;
                      if (!isAvail || stock <= 0) {
                        outCount++;
                      } else if (stock <= lowAlert) {
                        lowCount++;
                      }
                    }
                    if (outCount == 0 && lowCount == 0) {
                      return const SizedBox.shrink();
                    }
                    final isCritical = outCount > 0;
                    return GestureDetector(
                      onTap: () => setState(() => _tabIndex = 2),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: isCritical
                              ? const Color(0xFFFDECEC)
                              : const Color(0xFFFFF4E6),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isCritical
                                ? Colors.red.shade200
                                : Colors.orange.shade200,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.warning_amber_rounded,
                              size: 19,
                              color: isCritical
                                  ? Colors.red.shade700
                                  : Colors.orange.shade900,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                s.stockAlertBanner(outCount, lowCount),
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: _darkText,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios,
                              size: 13,
                              color: isCritical
                                  ? Colors.red.shade700
                                  : Colors.orange.shade900,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),

              const SizedBox(height: 4),

              Text(
                s.quickTerminalActions,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: s.isAr ? 0 : 0.6,
                  color: _mutedText,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _actionBtn(
                      Icons.add_circle_outline,
                      s.newOrderAction,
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
                      s.scanQrAction,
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
                        s.stockAction,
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
                        s.reportsAction,
                        const Color(0xFFEAE0D5),
                        _darkText,
                        () => setState(() => _tabIndex = 3),
                      ),
                    ),
                  ],
                ],
              ),
              if (widget.baristaLevel >= 3) ...[
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: () => setState(() => _tabIndex = 4),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE8DDD2)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3EAE0),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.person_add_alt_1,
                            size: 18,
                            color: _brown,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.manageStaffTitle,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: _darkText,
                                ),
                              ),
                              Text(
                                s.isAr
                                    ? 'إضافة باريستا جديد أو تعديل الأرقام السرية بسهولة'
                                    : 'Add baristas, set permissions & PINs',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  color: _mutedText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_ios,
                          size: 14,
                          color: _brown,
                        ),
                      ],
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 18),

              Text(
                s.liveMetricsTitle,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: s.isAr ? 0 : 0.6,
                  color: _mutedText,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _metricBox(
                    s.totalGrossSales,
                    s.currency(gross),
                    '${s.profitAmountShort(netProfit)} • $totalOrders',
                    _green,
                    onTap: widget.baristaLevel >= 3
                        ? () => setState(() => _tabIndex = 3)
                        : null,
                  ),
                  const SizedBox(width: 10),
                  _metricBox(
                    s.pendingQueue,
                    '$pending',
                    s.awaitingAcceptance,
                    _mutedText,
                    bg: const Color(0xFFF6EBE0),
                    onTap: () => setState(() => _tabIndex = 1),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _metricBox(
                    s.inPrep,
                    '$preparing',
                    s.espressoOvenQueue,
                    _mutedText,
                  ),
                  const SizedBox(width: 10),
                  _metricBox(
                    s.fulfilled,
                    '$fulfilled',
                    s.readyForPickupSub,
                    _green,
                  ),
                ],
              ),

              const SizedBox(height: 18),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    s.recentActivity,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: s.isAr ? 0 : 0.6,
                      color: _mutedText,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => setState(() => _tabIndex = 1),
                    child: Text(
                      s.viewAllCount(orders.length),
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
                    s.noLiveOrdersYet,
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
                                      s.ticketLabel(order.code),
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
                                        s.statusLabel(order.status),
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
                                  s.itemsAndCustomer(
                                    order.totalItems,
                                    s.translateOption(order.customerName),
                                  ),
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11.5,
                                    color: _mutedText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            s.currency(order.total),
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
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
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
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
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
    VoidCallback? onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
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
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11.5,
                  color: _mutedText,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  color: _darkText,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                sub,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: subColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
