import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/localization/locale_cubit.dart';
import '../../core/supabase/supabase_config.dart';
import '../orders_screen/cubits/orders_cubit.dart';
import 'order_expedite_screen.dart';

class SalesReportsScreen extends StatefulWidget {
  const SalesReportsScreen({super.key});

  @override
  State<SalesReportsScreen> createState() => _SalesReportsScreenState();
}

class _SalesReportsScreenState extends State<SalesReportsScreen> {
  static const _bgColor = Color(0xFFFFF8F1);
  static const _brown = Color(0xFF7D624E);
  static const _darkCard = Color(0xFF2B211B);
  static const _darkText = Color(0xFF1D1B17);
  static const _mutedText = Color(0xFF7C6C60);
  static const _green = Color(0xFF2E7D32);

  String _period = 'all'; // 'today', '7d', '30d', 'all'
  bool _didAutoSelectPeriod = false;

  List<OrderModel> _filterByRange(
    List<OrderModel> all,
    DateTime? start,
    DateTime? end,
  ) {
    if (start == null && end == null) return all;
    return all.where((o) {
      if (start != null && o.createdAt.isBefore(start)) return false;
      if (end != null && !o.createdAt.isBefore(end)) return false;
      return true;
    }).toList();
  }

  IconData _catIcon(String cat) {
    switch (cat) {
      case 'Coffee':
        return Icons.coffee;
      case 'Hot Drinks':
        return Icons.local_cafe_outlined;
      case 'Cold Drinks':
        return Icons.ac_unit;
      case 'Pastries':
        return Icons.bakery_dining_outlined;
      default:
        return Icons.category_outlined;
    }
  }

  String _formatDateTime(DateTime dt, bool isAr) {
    final h = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
    final m = dt.minute.toString().padLeft(2, '0');
    final p = dt.hour >= 12 ? (isAr ? 'م' : 'PM') : (isAr ? 'ص' : 'AM');
    return '${dt.day}/${dt.month} • $h:$m $p';
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: StreamBuilder<List<Map<String, dynamic>>>(
          stream:
              SupabaseConfig.client.from('products').stream(primaryKey: ['id']),
          builder: (context, prodSnap) {
            // Build live product lookup maps for cost & category enrichment
            final Map<String, Map<String, dynamic>> prodById = {};
            final Map<String, Map<String, dynamic>> prodByName = {};
            for (final d in prodSnap.data ?? const []) {
              final id = d['id']?.toString() ?? '';
              if (id.isNotEmpty) prodById[id] = d;
              final nm = d['name']?.toString().trim().toLowerCase() ?? '';
              if (nm.isNotEmpty) prodByName[nm] = d;
            }

            double resolveUnitCost(
              String productId,
              String name,
              double unitPrice,
              double? savedUnitCost,
            ) {
              if (savedUnitCost != null && savedUnitCost > 0) {
                return savedUnitCost;
              }
              final p = (productId.isNotEmpty ? prodById[productId] : null) ??
                  prodByName[name.trim().toLowerCase()];
              final c = (p?['cost'] as num?)?.toDouble();
              if (c != null && c > 0) return c;
              return unitPrice * 0.35;
            }

            String resolveCategory(
              String productId,
              String name,
              String savedCategory,
            ) {
              if (savedCategory.trim().isNotEmpty) return savedCategory;
              final p = (productId.isNotEmpty ? prodById[productId] : null) ??
                  prodByName[name.trim().toLowerCase()];
              final cat = p?['category']?.toString() ?? '';
              return cat.isNotEmpty ? cat : 'Coffee';
            }

            return BlocBuilder<OrdersCubit, OrdersState>(
              builder: (context, state) {
                final allOrders = context.read<OrdersCubit>().allOrders;
                final now = DateTime.now();
                final startOfToday = DateTime(now.year, now.month, now.day);

                if (!_didAutoSelectPeriod && allOrders.isNotEmpty) {
                  _didAutoSelectPeriod = true;
                  final hasToday =
                      allOrders.any((o) => !o.createdAt.isBefore(startOfToday));
                  _period = hasToday ? 'today' : 'all';
                }

                DateTime? currentStart;
                DateTime? prevStart;
                DateTime? prevEnd;

                if (_period == 'today') {
                  currentStart = startOfToday;
                  prevStart = startOfToday.subtract(const Duration(days: 1));
                  prevEnd = startOfToday;
                } else if (_period == '7d') {
                  currentStart = startOfToday.subtract(const Duration(days: 6));
                  prevStart = startOfToday.subtract(const Duration(days: 13));
                  prevEnd = currentStart;
                } else if (_period == '30d') {
                  currentStart =
                      startOfToday.subtract(const Duration(days: 29));
                  prevStart = startOfToday.subtract(const Duration(days: 59));
                  prevEnd = currentStart;
                }

                final orders = _filterByRange(allOrders, currentStart, null);
                final prevOrders = prevStart != null
                    ? _filterByRange(allOrders, prevStart, prevEnd)
                    : <OrderModel>[];

                // Core Financial Aggregations
                final grossSales =
                    orders.fold<double>(0, (acc, o) => acc + o.total);
                final prevGrossSales =
                    prevOrders.fold<double>(0, (acc, o) => acc + o.total);
                final double? growthPct = (prevStart != null &&
                        prevGrossSales > 0)
                    ? ((grossSales - prevGrossSales) / prevGrossSales) * 100
                    : null;

                final totalTax =
                    orders.fold<double>(0, (acc, o) => acc + o.tax);
                final totalDiscount =
                    orders.fold<double>(0, (acc, o) => acc + o.discount);
                final netSales =
                    orders.fold<double>(0, (acc, o) => acc + o.netSales);

                final orderCount = orders.length;
                final avgOrder = orderCount > 0 ? grossSales / orderCount : 0.0;
                final totalUnitsSold =
                    orders.fold<int>(0, (acc, o) => acc + o.totalItems);
                final avgItems =
                    orderCount > 0 ? totalUnitsSold / orderCount : 0.0;

                final fulfilledOrders =
                    orders.where((o) => o.status == 'ready').toList();
                final fulfilledSales =
                    fulfilledOrders.fold<double>(0, (acc, o) => acc + o.total);
                final activeOrdersCount = orderCount - fulfilledOrders.length;
                final activeSales =
                    (grossSales - fulfilledSales).clamp(0.0, double.infinity);

                // Payment & Channel Split
                final cardOrders = orders
                    .where(
                        (o) => o.paymentMethod.toLowerCase().contains('card'))
                    .toList();
                final cardSales =
                    cardOrders.fold<double>(0, (acc, o) => acc + o.total);
                final cashOrdersCount = orderCount - cardOrders.length;
                final cashSales =
                    (grossSales - cardSales).clamp(0.0, double.infinity);

                final appOrders =
                    orders.where((o) => o.isCustomerOrder).toList();
                final appSales =
                    appOrders.fold<double>(0, (acc, o) => acc + o.total);
                final posOrdersCount = orderCount - appOrders.length;
                final posSales =
                    (grossSales - appSales).clamp(0.0, double.infinity);

                // Product Profitability & Category Breakdown
                double totalCogs = 0.0;
                final Map<String, Map<String, dynamic>> productStats = {};
                final Map<String, Map<String, dynamic>> categoryStats = {};
                final Map<String, double> orderCogsById = {};

                for (final order in orders) {
                  double singleOrderCogs = 0.0;
                  for (final item in order.items) {
                    final unitCost = resolveUnitCost(
                      item.productId,
                      item.name,
                      item.unitPrice,
                      item.unitCost,
                    );
                    final cat = resolveCategory(
                      item.productId,
                      item.name,
                      item.category,
                    );
                    final itemRevenue = item.totalPrice;
                    final itemCost = unitCost * item.quantity;

                    singleOrderCogs += itemCost;
                    totalCogs += itemCost;

                    // Product stats
                    final existingProd = productStats[item.name];
                    if (existingProd == null) {
                      productStats[item.name] = {
                        'name': item.name,
                        'image': item.image,
                        'category': cat,
                        'qty': item.quantity,
                        'revenue': itemRevenue,
                        'cost': itemCost,
                      };
                    } else {
                      existingProd['qty'] =
                          (existingProd['qty'] as int) + item.quantity;
                      existingProd['revenue'] =
                          (existingProd['revenue'] as double) + itemRevenue;
                      existingProd['cost'] =
                          (existingProd['cost'] as double) + itemCost;
                    }

                    // Category stats
                    final existingCat = categoryStats[cat];
                    if (existingCat == null) {
                      categoryStats[cat] = {
                        'category': cat,
                        'qty': item.quantity,
                        'revenue': itemRevenue,
                      };
                    } else {
                      existingCat['qty'] =
                          (existingCat['qty'] as int) + item.quantity;
                      existingCat['revenue'] =
                          (existingCat['revenue'] as double) + itemRevenue;
                    }
                  }
                  orderCogsById[order.id] = singleOrderCogs;
                }

                final netProfit = netSales - totalCogs;
                final profitMarginPct =
                    netSales > 0 ? (netProfit / netSales) * 100 : 0.0;

                final topProducts = productStats.values.toList()
                  ..sort((a, b) => (b['revenue'] as double)
                      .compareTo(a['revenue'] as double));

                final sortedCategories = categoryStats.values.toList()
                  ..sort((a, b) => (b['revenue'] as double)
                      .compareTo(a['revenue'] as double));
                final totalCatRevenue = sortedCategories.fold<double>(
                    0, (acc, c) => acc + (c['revenue'] as double));

                // Build Trend Chart Buckets
                final chartBuckets =
                    _buildChartBuckets(orders, _period, now, s.isAr);
                double maxBucketVal = 0.0;
                String peakLabel = '';
                for (final b in chartBuckets) {
                  final v = b['value'] as double;
                  if (v > maxBucketVal) {
                    maxBucketVal = v;
                    peakLabel = b['label'] as String;
                  }
                }

                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title & Live Badge
                      Text(
                        s.salesReportsMultiline,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: _darkText,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const CircleAvatar(
                              radius: 3.5, backgroundColor: _green),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              s.liveCloudSyncOrders,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                color: _mutedText,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      // Period Selector Bar
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0E7DD),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            _periodTab('today', s.periodToday),
                            _periodTab('7d', s.period7Days),
                            _periodTab('30d', s.period30Days),
                            _periodTab('all', s.periodAll),
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),

                      // Hero Financial & Profit Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: _darkCard,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x222B211B),
                              blurRadius: 12,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  s.totalGrossSales,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFFD7C8BA),
                                  ),
                                ),
                                if (growthPct != null)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: growthPct >= 0
                                          ? const Color(0xFF1F4D28)
                                          : const Color(0xFF5C2323),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      s.vsPreviousPeriod(growthPct),
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: growthPct >= 0
                                            ? const Color(0xFF8CE99A)
                                            : const Color(0xFFFFA8A8),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              s.currency(grossSales),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 30,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Net Profit Highlight Box
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF3A2E26),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        s.netProfitLabel,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 11,
                                          color: const Color(0xFFD7C8BA),
                                        ),
                                      ),
                                      Text(
                                        s.currency(netProfit),
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 19,
                                          fontWeight: FontWeight.w800,
                                          color: const Color(0xFF8CE99A),
                                        ),
                                      ),
                                    ],
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _green,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      s.profitMarginBadge(profitMarginPct),
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 12),

                            // 4-Item Accounting Breakdown Row
                            Row(
                              children: [
                                _heroMiniStat(
                                  s.netSalesPreTax,
                                  s.currency(netSales),
                                ),
                                _heroMiniStat(
                                  s.totalCogsLabel,
                                  s.currency(totalCogs),
                                ),
                                _heroMiniStat(
                                  s.collectedTaxLabel,
                                  s.currency(totalTax),
                                ),
                                _heroMiniStat(
                                  s.discountsGivenLabel,
                                  s.currency(totalDiscount),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Operational KPIs 2x2 Grid
                      Row(
                        children: [
                          _metricCard(
                            s.orderCountLabel,
                            '$orderCount',
                            s.avgPerOrder(avgOrder),
                            _brown,
                          ),
                          const SizedBox(width: 10),
                          _metricCard(
                            s.unitsSoldLabel,
                            '$totalUnitsSold',
                            s.avgItemsPerOrder(avgItems),
                            _mutedText,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          _metricCard(
                            s.fulfilledSalesLabel,
                            s.currency(fulfilledSales),
                            s.ordersCountShort(fulfilledOrders.length),
                            _green,
                          ),
                          const SizedBox(width: 10),
                          _metricCard(
                            s.activePipelineLabel,
                            s.currency(activeSales),
                            s.ordersCountShort(activeOrdersCount),
                            Colors.orange.shade800,
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Revenue Trend Bar Chart
                      Container(
                        width: double.infinity,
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
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        s.revenueTrendTitle,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: _darkText,
                                        ),
                                      ),
                                      Text(
                                        _period == 'today'
                                            ? s.hourlyBreakdownSub
                                            : s.dailyBreakdownSub,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 11,
                                          color: _mutedText,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (maxBucketVal > 0 && peakLabel.isNotEmpty)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF3EAE0),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      s.peakPeriodBadge(peakLabel),
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                        color: _brown,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            SizedBox(
                              height: 145,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: chartBuckets.map((b) {
                                  final val = b['value'] as double;
                                  final label = b['label'] as String;
                                  final isPeak =
                                      maxBucketVal > 0 && val == maxBucketVal;
                                  final ratio = maxBucketVal > 0
                                      ? (val / maxBucketVal).clamp(0.06, 1.0)
                                      : 0.06;

                                  return Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 3),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          Text(
                                            val > 0
                                                ? val.toStringAsFixed(0)
                                                : '-',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 9.5,
                                              fontWeight: isPeak
                                                  ? FontWeight.w800
                                                  : FontWeight.w600,
                                              color: isPeak
                                                  ? _green
                                                  : _mutedText,
                                            ),
                                          ),
                                          const SizedBox(height: 5),
                                          Container(
                                            height: 92 * ratio,
                                            decoration: BoxDecoration(
                                              color: val == 0
                                                  ? const Color(0xFFF3EAE0)
                                                  : (isPeak ? _green : _brown),
                                              borderRadius:
                                                  BorderRadius.circular(7),
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            label,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 10,
                                              fontWeight: isPeak
                                                  ? FontWeight.w700
                                                  : FontWeight.w500,
                                              color:
                                                  isPeak ? _darkText : _mutedText,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),

                      // Revenue by Category
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.categoryRevenueTitle,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: _darkText,
                              ),
                            ),
                            const SizedBox(height: 12),
                            if (sortedCategories.isEmpty)
                              Text(
                                s.noTransactionsInPeriod,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12.5,
                                  color: _mutedText,
                                ),
                              )
                            else
                              ...sortedCategories.map((c) {
                                final catName = c['category'] as String;
                                final rev = c['revenue'] as double;
                                final qty = c['qty'] as int;
                                final share = totalCatRevenue > 0
                                    ? (rev / totalCatRevenue)
                                    : 0.0;

                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: Column(
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            width: 32,
                                            height: 32,
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFF3EAE0),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Icon(
                                              _catIcon(catName),
                                              size: 16,
                                              color: _brown,
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  s.translateCategory(catName),
                                                  style: GoogleFonts
                                                      .plusJakartaSans(
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w700,
                                                    color: _darkText,
                                                  ),
                                                ),
                                                Text(
                                                  '${s.soldCount(qty)} • ${(share * 100).toStringAsFixed(1)}%',
                                                  style: GoogleFonts
                                                      .plusJakartaSans(
                                                    fontSize: 10.5,
                                                    color: _mutedText,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Text(
                                            s.currency(rev),
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w700,
                                              color: _darkText,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(5),
                                        child: LinearProgressIndicator(
                                          value: share.clamp(0.0, 1.0),
                                          minHeight: 6,
                                          backgroundColor:
                                              const Color(0xFFF3EAE0),
                                          color: _brown,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),

                      // Channels & Payment Split
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.channelsAndPaymentsTitle,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: _darkText,
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Card vs Cash Bar
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value:
                                    grossSales > 0 ? cardSales / grossSales : 0,
                                minHeight: 8,
                                backgroundColor: const Color(0xFFEFE6DC),
                                color: _brown,
                              ),
                            ),
                            const SizedBox(height: 10),
                            _splitRow(
                              icon: Icons.credit_card,
                              label: s.creditCard,
                              sub:
                                  '${s.ordersCountShort(cardOrders.length)} • ${grossSales > 0 ? ((cardSales / grossSales) * 100).toStringAsFixed(0) : 0}%',
                              value: s.currency(cardSales),
                            ),
                            const SizedBox(height: 8),
                            _splitRow(
                              icon: Icons.payments_outlined,
                              label: s.cashAtCounter,
                              sub:
                                  '${s.ordersCountShort(cashOrdersCount)} • ${grossSales > 0 ? ((cashSales / grossSales) * 100).toStringAsFixed(0) : 0}%',
                              value: s.currency(cashSales),
                            ),

                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              child: Divider(
                                  color: Color(0xFFF0E7DD), height: 1),
                            ),

                            // Mobile App vs POS Register Bar
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value:
                                    grossSales > 0 ? appSales / grossSales : 0,
                                minHeight: 8,
                                backgroundColor: const Color(0xFFEFE6DC),
                                color: _green,
                              ),
                            ),
                            const SizedBox(height: 10),
                            _splitRow(
                              icon: Icons.phone_iphone,
                              label: s.mobileAppOrders,
                              sub:
                                  '${s.ordersCountShort(appOrders.length)} • ${grossSales > 0 ? ((appSales / grossSales) * 100).toStringAsFixed(0) : 0}%',
                              value: s.currency(appSales),
                            ),
                            const SizedBox(height: 8),
                            _splitRow(
                              icon: Icons.point_of_sale,
                              label: s.posCounterOrders,
                              sub:
                                  '${s.ordersCountShort(posOrdersCount)} • ${grossSales > 0 ? ((posSales / grossSales) * 100).toStringAsFixed(0) : 0}%',
                              value: s.currency(posSales),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),

                      // Detailed Product Profitability
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.productProfitabilityTitle,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: _darkText,
                              ),
                            ),
                            const SizedBox(height: 12),
                            if (topProducts.isEmpty)
                              Text(
                                s.noOrdersPlacedYet,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12.5,
                                  color: _mutedText,
                                ),
                              )
                            else
                              ...List.generate(
                                topProducts.length > 8
                                    ? 8
                                    : topProducts.length,
                                (idx) {
                                  final item = topProducts[idx];
                                  final img = item['image'] as String;
                                  final rev = item['revenue'] as double;
                                  final cost = item['cost'] as double;
                                  final profit = rev - cost;
                                  final margin =
                                      rev > 0 ? (profit / rev) * 100 : 0.0;

                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 10),
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFDF8F2),
                                      borderRadius: BorderRadius.circular(13),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 24,
                                          height: 24,
                                          decoration: BoxDecoration(
                                            color: idx == 0
                                                ? _brown
                                                : const Color(0xFFEADFD4),
                                            shape: BoxShape.circle,
                                          ),
                                          child: Center(
                                            child: Text(
                                              '#${idx + 1}',
                                              style:
                                                  GoogleFonts.plusJakartaSans(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w800,
                                                color: idx == 0
                                                    ? Colors.white
                                                    : _darkText,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          child: img.isNotEmpty
                                              ? Image.network(
                                                  img,
                                                  width: 40,
                                                  height: 40,
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (_, _, _) =>
                                                      Container(
                                                    width: 40,
                                                    height: 40,
                                                    color:
                                                        const Color(0xFFF3EAE0),
                                                    child: const Icon(
                                                        Icons.coffee,
                                                        size: 18,
                                                        color: _brown),
                                                  ),
                                                )
                                              : Container(
                                                  width: 40,
                                                  height: 40,
                                                  color:
                                                      const Color(0xFFF3EAE0),
                                                  child: const Icon(
                                                      Icons.coffee,
                                                      size: 18,
                                                      color: _brown),
                                                ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                item['name'] as String,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style:
                                                    GoogleFonts.plusJakartaSans(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w700,
                                                  color: _darkText,
                                                ),
                                              ),
                                              Text(
                                                '${s.soldCount(item['qty'] as int)} • ${s.costAmountShort(cost)}',
                                                style:
                                                    GoogleFonts.plusJakartaSans(
                                                  fontSize: 10.5,
                                                  color: _mutedText,
                                                ),
                                              ),
                                              Text(
                                                '${s.profitAmountShort(profit)} (${margin.toStringAsFixed(0)}%)',
                                                style:
                                                    GoogleFonts.plusJakartaSans(
                                                  fontSize: 10.5,
                                                  fontWeight: FontWeight.w700,
                                                  color: _green,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Text(
                                          s.currency(rev),
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w800,
                                            color: _darkText,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),

                      // Recent Financial Transactions Ledger
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.recentTransactionsTitle,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: _darkText,
                              ),
                            ),
                            const SizedBox(height: 12),
                            if (orders.isEmpty)
                              Text(
                                s.noTransactionsInPeriod,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12.5,
                                  color: _mutedText,
                                ),
                              )
                            else
                              ...orders.take(12).map((o) {
                                final cogs = orderCogsById[o.id] ?? o.totalCost;
                                final orderProfit = o.netSales - cogs;
                                final isCard = o.paymentMethod
                                    .toLowerCase()
                                    .contains('card');

                                return GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            OrderExpediteScreen(orderId: o.id),
                                      ),
                                    );
                                  },
                                  child: Container(
                                    margin: const EdgeInsets.only(bottom: 9),
                                    padding: const EdgeInsets.all(11),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFDF8F2),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: o.status == 'ready'
                                                ? const Color(0xFFE3F3E6)
                                                : const Color(0xFFF3EAE0),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            o.code,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w800,
                                              color: o.status == 'ready'
                                                  ? _green
                                                  : _brown,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Flexible(
                                                    child: Text(
                                                      s.translateOption(
                                                          o.customerName),
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: GoogleFonts
                                                          .plusJakartaSans(
                                                        fontSize: 12.5,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: _darkText,
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 6),
                                                  Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                      horizontal: 5,
                                                      vertical: 1.5,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: Colors.white,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              5),
                                                    ),
                                                    child: Text(
                                                      o.isCustomerOrder
                                                          ? s.appChannelShort
                                                          : s.posChannelShort,
                                                      style: GoogleFonts
                                                          .plusJakartaSans(
                                                        fontSize: 9.5,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: _brown,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              Text(
                                                '${_formatDateTime(o.createdAt, s.isAr)} • ${isCard ? s.cardShort : s.cashShort}',
                                                style:
                                                    GoogleFonts.plusJakartaSans(
                                                  fontSize: 10.5,
                                                  color: _mutedText,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            Text(
                                              s.currency(o.total),
                                              style:
                                                  GoogleFonts.plusJakartaSans(
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.w800,
                                                color: _darkText,
                                              ),
                                            ),
                                            Text(
                                              s.profitAmountShort(orderProfit),
                                              style:
                                                  GoogleFonts.plusJakartaSans(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w700,
                                                color: _green,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  List<Map<String, dynamic>> _buildChartBuckets(
    List<OrderModel> orders,
    String period,
    DateTime now,
    bool isAr,
  ) {
    if (period == 'today') {
      final labels = isAr
          ? ['6-9ص', '9-12ظ', '12-3م', '3-6م', '6-9م', '9م+']
          : ['6-9a', '9-12p', '12-3p', '3-6p', '6-9p', '9p+'];
      final values = List<double>.filled(6, 0.0);
      for (final o in orders) {
        final h = o.createdAt.hour;
        int idx;
        if (h < 9) {
          idx = 0;
        } else if (h < 12) {
          idx = 1;
        } else if (h < 15) {
          idx = 2;
        } else if (h < 18) {
          idx = 3;
        } else if (h < 21) {
          idx = 4;
        } else {
          idx = 5;
        }
        values[idx] += o.total;
      }
      return List.generate(
        6,
        (i) => {'label': labels[i], 'value': values[i]},
      );
    }

    // Last 7 days buckets (anchoring to most recent order date when 'all' has older data)
    DateTime anchor = DateTime(now.year, now.month, now.day);
    if (period == 'all' && orders.isNotEmpty) {
      final latest = orders
          .map((o) => o.createdAt)
          .reduce((a, b) => a.isAfter(b) ? a : b);
      anchor = DateTime(latest.year, latest.month, latest.day);
    }

    final List<Map<String, dynamic>> buckets = [];
    for (int i = 6; i >= 0; i--) {
      final dayStart = anchor.subtract(Duration(days: i));
      final dayEnd = dayStart.add(const Duration(days: 1));
      final dayTotal = orders
          .where((o) =>
              !o.createdAt.isBefore(dayStart) && o.createdAt.isBefore(dayEnd))
          .fold<double>(0, (acc, o) => acc + o.total);
      buckets.add({
        'label': '${dayStart.day}/${dayStart.month}',
        'value': dayTotal,
      });
    }
    return buckets;
  }

  Widget _periodTab(String key, String label) {
    final active = _period == key;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _period = key),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: active ? _brown : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: active ? Colors.white : _darkText,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _heroMiniStat(String label, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 9.5,
              color: const Color(0xFFB8A99A),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _metricCard(
    String title,
    String value,
    String sub,
    Color subColor,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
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
            const SizedBox(height: 5),
            Text(
              value,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 21,
                fontWeight: FontWeight.w800,
                color: _darkText,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              sub,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: subColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _splitRow({
    required IconData icon,
    required String label,
    required String sub,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 16, color: _brown),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: _darkText,
                ),
              ),
              Text(
                sub,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 10.5,
                  color: _mutedText,
                ),
              ),
            ],
          ),
        ),
        Text(
          value,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: _darkText,
          ),
        ),
      ],
    );
  }
}
