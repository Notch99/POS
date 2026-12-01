import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../orders_screen/cubits/orders_cubit.dart';

class SalesReportsScreen extends StatelessWidget {
  const SalesReportsScreen({super.key});

  static const _bgColor = Color(0xFFFFF8F1);
  static const _brown = Color(0xFF7D624E);
  static const _darkText = Color(0xFF1D1B17);
  static const _mutedText = Color(0xFF7C6C60);
  static const _green = Color(0xFF2E7D32);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: BlocBuilder<OrdersCubit, OrdersState>(
          builder: (context, state) {
            final orders = context.read<OrdersCubit>().allOrders;

            final grossSales =
                orders.fold<double>(0, (sum, o) => sum + o.total);
            final orderCount = orders.length;
            final avgOrder = orderCount > 0 ? grossSales / orderCount : 0.0;

            final cardSales = orders
                .where((o) => o.paymentMethod.toLowerCase().contains('card'))
                .fold<double>(0, (sum, o) => sum + o.total);
            final cashSales = grossSales - cardSales;

            // Aggregate top sellers from real Firestore orders
            final Map<String, Map<String, dynamic>> productStats = {};
            for (final order in orders) {
              for (final item in order.items) {
                final existing = productStats[item.name];
                if (existing == null) {
                  productStats[item.name] = {
                    'name': item.name,
                    'image': item.image,
                    'qty': item.quantity,
                    'revenue': item.totalPrice,
                  };
                } else {
                  existing['qty'] = (existing['qty'] as int) + item.quantity;
                  existing['revenue'] =
                      (existing['revenue'] as double) + item.totalPrice;
                }
              }
            }
            final topSellers = productStats.values.toList()
              ..sort((a, b) =>
                  (b['revenue'] as double).compareTo(a['revenue'] as double));

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Sales & Performance\nReports',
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
                      const CircleAvatar(radius: 3.5, backgroundColor: _green),
                      const SizedBox(width: 6),
                      Text(
                        'Live Cloud Sync • Computed from Firebase Orders',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          color: _mutedText,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  Row(
                    children: [
                      _metricCard(
                        'Total Gross Sales',
                        '\$${grossSales.toStringAsFixed(2)}',
                        'Live revenue',
                        _green,
                      ),
                      const SizedBox(width: 10),
                      _metricCard(
                        'Order Count',
                        '$orderCount',
                        'Avg. \$${avgOrder.toStringAsFixed(2)} / order',
                        _mutedText,
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Top Sellers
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
                          'Top Sellers Today',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: _darkText,
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (topSellers.isEmpty)
                          Text(
                            'No orders placed yet.',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12.5,
                              color: _mutedText,
                            ),
                          )
                        else
                          ...topSellers.take(5).map((item) {
                            final img = item['image'] as String;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: img.isNotEmpty
                                        ? Image.network(
                                            img,
                                            width: 40,
                                            height: 40,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, _, _) => Container(
                                              width: 40,
                                              height: 40,
                                              color: const Color(0xFFF3EAE0),
                                              child: const Icon(Icons.coffee,
                                                  size: 18, color: _brown),
                                            ),
                                          )
                                        : Container(
                                            width: 40,
                                            height: 40,
                                            color: const Color(0xFFF3EAE0),
                                            child: const Icon(Icons.coffee,
                                                size: 18, color: _brown),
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
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: _darkText,
                                          ),
                                        ),
                                        Text(
                                          '${item['qty']} sold',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 11,
                                            color: _mutedText,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    '\$${(item['revenue'] as double).toStringAsFixed(2)}',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: _darkText,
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

                  // Payment Breakdown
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
                          'Payment Breakdown',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: _darkText,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: grossSales > 0 ? cardSales / grossSales : 0,
                            minHeight: 8,
                            backgroundColor: const Color(0xFFEFE6DC),
                            color: _brown,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _payRow('Credit / Debit Card',
                            '\$${cardSales.toStringAsFixed(2)}'),
                        const SizedBox(height: 6),
                        _payRow('Cash at Counter',
                            '\$${cashSales.toStringAsFixed(2)}'),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _metricCard(
      String title, String value, String sub, Color subColor) {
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

  Widget _payRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: GoogleFonts.plusJakartaSans(fontSize: 12, color: _mutedText)),
        Text(value,
            style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5, fontWeight: FontWeight.w700, color: _darkText)),
      ],
    );
  }
}
