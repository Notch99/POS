import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/localization/locale_cubit.dart';
import '../../core/supabase/supabase_config.dart';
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
  static const _amber = Color(0xFFE65100);

  String _viewMode = 'inventory'; // 'inventory' | 'logs'
  String _search = '';
  String _statusFilter = 'all'; // 'all', 'healthy', 'low', 'out'
  String _categoryFilter = 'All';
  String _logFilter = 'all'; // 'all', 'sale', 'restock', 'waste'

  static const _categories = [
    'All',
    'Coffee',
    'Hot Drinks',
    'Cold Drinks',
    'Pastries',
  ];

  int _effectiveStock(Map<String, dynamic> data) {
    final isAvail = data['isAvailable'] as bool? ?? true;
    return (data['stock'] as num?)?.toInt() ?? (isAvail ? 25 : 0);
  }

  int _effectiveLowAlert(Map<String, dynamic> data) {
    return (data['lowStockAlert'] as num?)?.toInt() ?? 8;
  }

  double _effectivePrice(Map<String, dynamic> data) {
    return (data['price'] as num?)?.toDouble() ?? 0.0;
  }

  double _effectiveCost(Map<String, dynamic> data) {
    final p = _effectivePrice(data);
    return (data['cost'] as num?)?.toDouble() ?? (p * 0.35);
  }

  Future<void> _adjustStockQuick({
    required String docId,
    required Map<String, dynamic> data,
    required int delta,
    required String type,
    String? customNote,
  }) async {
    final currentStock = _effectiveStock(data);
    final newStock = (currentStock + delta) < 0 ? 0 : (currentStock + delta);
    final name = data['name']?.toString() ?? 'Item';
    final category = data['category']?.toString() ?? '';
    final isDraft = data['isDraft'] as bool? ?? false;

    final updates = <String, dynamic>{
      'stock': newStock,
    };
    if (newStock == 0) {
      updates['isAvailable'] = false;
    } else if (delta > 0 && !(data['isAvailable'] as bool? ?? true) && !isDraft) {
      updates['isAvailable'] = true;
    }

    await SupabaseConfig.client
        .from('products')
        .update(updates)
        .eq('id', docId);

    await SupabaseConfig.client.from('stock_logs').insert({
      'productId': docId,
      'productName': name,
      'category': category,
      'type': type,
      'delta': newStock - currentStock,
      'previousStock': currentStock,
      'newStock': newStock,
      'note': customNote ?? '',
    });
  }

  Future<void> _openManageStockSheet(
    BuildContext context,
    String docId,
    Map<String, dynamic> data,
    AppStrings s,
  ) async {
    final name = data['name']?.toString() ?? 'Item';
    final category = data['category']?.toString() ?? '';
    final currentStock = _effectiveStock(data);
    final currentLowAlert = _effectiveLowAlert(data);
    final currentPrice = _effectivePrice(data);
    final currentCost = _effectiveCost(data);
    final currentTaxRate = (data['taxRate'] as num?)?.toDouble() ?? 0.0;
    bool applyTax = currentTaxRate > 0;

    final stockCtrl = TextEditingController(text: '$currentStock');
    final lowAlertCtrl = TextEditingController(text: '$currentLowAlert');
    final priceCtrl =
        TextEditingController(text: currentPrice.toStringAsFixed(2));
    final costCtrl =
        TextEditingController(text: currentCost.toStringAsFixed(2));
    final taxRateCtrl = TextEditingController(
      text: (currentTaxRate > 0 ? currentTaxRate : 14.0).toStringAsFixed(1),
    );
    final noteCtrl = TextEditingController();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: _bgColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (sheetCtx, setSheetState) {
            return Padding(
          padding: EdgeInsets.fromLTRB(
            18,
            16,
            18,
            MediaQuery.of(sheetCtx).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD7C9BC),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  s.manageStockTitle(name),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: _darkText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${s.unitsLeftLabel(currentStock)} • ${s.alertThresholdLabel(currentLowAlert)}',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: _mutedText,
                  ),
                ),
                const SizedBox(height: 16),

                // Quick Restock Section
                Text(
                  s.quickRestockSection,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: _green,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [5, 10, 25, 50].map((amt) {
                    return ActionChip(
                      backgroundColor: const Color(0xFFE3F3E6),
                      label: Text(
                        '+$amt',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w700,
                          color: _green,
                        ),
                      ),
                      onPressed: () async {
                        final note = noteCtrl.text.trim();
                        Navigator.pop(sheetCtx);
                        await _adjustStockQuick(
                          docId: docId,
                          data: data,
                          delta: amt,
                          type: 'restock',
                          customNote: note,
                        );
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              s.stockUpdatedToast(name, currentStock + amt),
                            ),
                            backgroundColor: _green,
                          ),
                        );
                      },
                    );
                  }).toList(),
                ),

                const SizedBox(height: 14),

                // Record Waste Section
                Text(
                  s.recordWasteSection,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.red.shade700,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [1, 3, 5].map((amt) {
                    return ActionChip(
                      backgroundColor: const Color(0xFFFDE8E8),
                      label: Text(
                        '-$amt',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w700,
                          color: Colors.red.shade700,
                        ),
                      ),
                      onPressed: () async {
                        final note = noteCtrl.text.trim();
                        final next =
                            (currentStock - amt) < 0 ? 0 : (currentStock - amt);
                        Navigator.pop(sheetCtx);
                        await _adjustStockQuick(
                          docId: docId,
                          data: data,
                          delta: -amt,
                          type: 'waste',
                          customNote: note,
                        );
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(s.stockUpdatedToast(name, next)),
                            backgroundColor: _brown,
                          ),
                        );
                      },
                    );
                  }).toList(),
                ),

                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Divider(color: Color(0xFFE8DDD2)),
                ),

                // Exact Count & Unit Economics
                Text(
                  s.exactCountSection,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: _darkText,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _sheetField(
                        label: s.currentInStock,
                        controller: stockCtrl,
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _sheetField(
                        label: s.lowStockAlert,
                        controller: lowAlertCtrl,
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                if (widget.baristaLevel >= 3) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _sheetField(
                          label: s.retailBasePrice,
                          controller: priceCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _sheetField(
                          label: s.unitCost,
                          controller: costCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeTrackColor: _brown,
                  title: Text(
                    s.applyProductTaxLabel,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: _darkText,
                    ),
                  ),
                  value: applyTax,
                  onChanged: (v) => setSheetState(() => applyTax = v),
                ),
                if (applyTax) ...[
                  _sheetField(
                    label: s.taxRatePercentLabel,
                    controller: taxRateCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                  ),
                  const SizedBox(height: 10),
                ],
                _sheetField(
                  label: s.stockNoteHint,
                  controller: noteCtrl,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _brown,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () async {
                      final newStock = (int.tryParse(stockCtrl.text.trim()) ??
                              currentStock)
                          .clamp(0, 99999);
                      final newLowAlert =
                          (int.tryParse(lowAlertCtrl.text.trim()) ??
                                  currentLowAlert)
                              .clamp(1, 9999);
                      final newPrice =
                          double.tryParse(priceCtrl.text.trim()) ?? currentPrice;
                      final newCost =
                          double.tryParse(costCtrl.text.trim()) ?? currentCost;
                      final note = noteCtrl.text.trim();
                      final isDraft = data['isDraft'] as bool? ?? false;

                      Navigator.pop(sheetCtx);

                      final updates = <String, dynamic>{
                        'stock': newStock,
                        'lowStockAlert': newLowAlert,
                        'taxRate': applyTax
                            ? (double.tryParse(taxRateCtrl.text.trim()) ?? 0.0)
                                .clamp(0.0, 100.0)
                            : 0.0,
                        if (widget.baristaLevel >= 3) 'price': newPrice,
                        if (widget.baristaLevel >= 3) 'cost': newCost,
                        if (newStock == 0) 'isAvailable': false,
                        if (newStock > 0 &&
                            currentStock == 0 &&
                            !isDraft)
                          'isAvailable': true,
                      };

                      await SupabaseConfig.client
                          .from('products')
                          .update(updates)
                          .eq('id', docId);

                      if (newStock != currentStock || note.isNotEmpty) {
                        await SupabaseConfig.client.from('stock_logs').insert({
                          'productId': docId,
                          'productName': name,
                          'category': category,
                          'type': newStock > currentStock ? 'restock' : 'manual',
                          'delta': newStock - currentStock,
                          'previousStock': currentStock,
                          'newStock': newStock,
                          'note': note,
                        });
                      }

                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(s.stockUpdatedToast(name, newStock)),
                          backgroundColor: _green,
                        ),
                      );
                    },
                    child: Text(
                      s.saveChanges,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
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
      },
    );
  }

  Widget _sheetField({
    required String label,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: _mutedText,
          ),
        ),
        const SizedBox(height: 5),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE8DDD2)),
          ),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            style: GoogleFonts.plusJakartaSans(fontSize: 13, color: _darkText),
            decoration: const InputDecoration(
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.symmetric(vertical: 11),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header + Mode Switcher
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.menuStock,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 21,
                            fontWeight: FontWeight.w700,
                            color: _darkText,
                          ),
                        ),
                        Text(
                          s.stockSyncSubtitle,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            color: _mutedText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // View Mode Segmented Bar (Inventory vs Stock Log)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFFF0E7DD),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  _modeTab(
                    'inventory',
                    Icons.inventory_2_outlined,
                    s.inventoryTab,
                  ),
                  _modeTab(
                    'logs',
                    Icons.history,
                    s.stockLogsTab,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            Expanded(
              child: _viewMode == 'inventory'
                  ? _buildInventoryBody(context, s)
                  : _buildStockLogsBody(s),
            ),
          ],
        ),
      ),
    );
  }

  Widget _modeTab(String key, IconData icon, String label) {
    final active = _viewMode == key;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _viewMode = key),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: active ? _brown : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 15,
                color: active ? Colors.white : _darkText,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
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

  Widget _buildInventoryBody(BuildContext context, AppStrings s) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: SupabaseConfig.client.from('products').stream(primaryKey: ['id']),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: _brown),
          );
        }

        final docs = snapshot.data ?? [];

        int totalUnits = 0;
        double totalRetailValue = 0.0;
        double totalCostValue = 0.0;
        int outCount = 0;
        int lowCount = 0;
        int healthyCount = 0;

        for (final data in docs) {
          final isAvail = data['isAvailable'] as bool? ?? true;
          final stock = _effectiveStock(data);
          final lowAlert = _effectiveLowAlert(data);
          final price = _effectivePrice(data);
          final cost = _effectiveCost(data);

          totalUnits += stock;
          totalRetailValue += stock * price;
          totalCostValue += stock * cost;

          if (!isAvail || stock <= 0) {
            outCount++;
          } else if (stock <= lowAlert) {
            lowCount++;
          } else {
            healthyCount++;
          }
        }

        final filtered = docs.where((data) {
          final name = data['name']?.toString().toLowerCase() ?? '';
          final sku = data['sku']?.toString().toLowerCase() ?? '';
          final category = data['category']?.toString() ?? '';
          final isAvail = data['isAvailable'] as bool? ?? true;
          final stock = _effectiveStock(data);
          final lowAlert = _effectiveLowAlert(data);

          final isOut = !isAvail || stock <= 0;
          final isLow = !isOut && stock <= lowAlert;
          final isHealthy = !isOut && !isLow;

          final matchesSearch = _search.isEmpty ||
              name.contains(_search) ||
              sku.contains(_search);
          final matchesCat =
              _categoryFilter == 'All' || category == _categoryFilter;
          final matchesStatus = _statusFilter == 'all' ||
              (_statusFilter == 'out' && isOut) ||
              (_statusFilter == 'low' && isLow) ||
              (_statusFilter == 'healthy' && isHealthy);

          return matchesSearch && matchesCat && matchesStatus;
        }).toList();

        return Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 2, 16, 16),
                children: [
                  // 2x2 Stock KPI Summary Grid
                  Row(
                    children: [
                      _kpiBox(
                        title: s.totalStockUnits,
                        value: '$totalUnits',
                        sub: s.activeSkusSub(docs.length),
                        subColor: _brown,
                      ),
                      const SizedBox(width: 10),
                      _kpiBox(
                        title: s.stockRetailValue,
                        value: s.currency(totalRetailValue, decimals: 0),
                        sub: s.stockCostValueSub(totalCostValue),
                        subColor: _green,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _kpiBox(
                        title: s.lowStockTitle,
                        value: '$lowCount',
                        sub: s.needsRestockSub,
                        subColor: _amber,
                        bg: lowCount > 0
                            ? const Color(0xFFFFF5EB)
                            : Colors.white,
                      ),
                      const SizedBox(width: 10),
                      _kpiBox(
                        title: s.outOfStockTitle,
                        value: '$outCount',
                        sub: s.hiddenFromMenuSub,
                        subColor: Colors.red.shade700,
                        bg: outCount > 0
                            ? const Color(0xFFFDF0F0)
                            : Colors.white,
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Search bar
                  Container(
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
                        hintText: s.searchDrinksPastries,
                        hintStyle: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          color: _mutedText,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Status Filter Chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _statusChip('all', s.allItemsCount(docs.length)),
                        const SizedBox(width: 8),
                        _statusChip(
                            'healthy', s.healthyItemsCount(healthyCount)),
                        const SizedBox(width: 8),
                        _statusChip('low', s.lowItemsCount(lowCount)),
                        const SizedBox(width: 8),
                        _statusChip('out', s.outItemsCount(outCount)),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Category Filter Pills
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _categories.map((cat) {
                        final active = _categoryFilter == cat;
                        return Padding(
                          padding: const EdgeInsetsDirectional.only(end: 8),
                          child: GestureDetector(
                            onTap: () =>
                                setState(() => _categoryFilter = cat),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: active
                                    ? const Color(0xFFE6D8CA)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: active
                                      ? _brown
                                      : const Color(0xFFEFE6DC),
                                ),
                              ),
                              child: Text(
                                s.translateCategory(cat),
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11.5,
                                  fontWeight: active
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: _darkText,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Product Stock Cards
                  ...filtered.map((data) {
                    final docId = data['id']?.toString() ?? '';
                    final name = data['name']?.toString() ?? 'Item';
                    final sku = data['sku']?.toString() ?? '';
                    final category = data['category']?.toString() ?? '';
                    final price = _effectivePrice(data);
                    final cost = _effectiveCost(data);
                    final taxRate = (data['taxRate'] as num?)?.toDouble() ?? 0.0;
                    final margin =
                        price > 0 ? ((price - cost) / price) * 100 : 0.0;
                    final image = data['image']?.toString() ?? '';
                    final isAvailable = data['isAvailable'] as bool? ?? true;
                    final stock = _effectiveStock(data);
                    final lowAlert = _effectiveLowAlert(data);

                    final isOut = !isAvailable || stock <= 0;
                    final isLow = !isOut && stock <= lowAlert;
                    final statusColor = isOut
                        ? Colors.red.shade700
                        : (isLow ? _amber : _green);
                    final statusText = isOut
                        ? s.outStockDot
                        : (isLow ? '• ${s.lowStockTitle}' : s.inStockDot);

                    final targetMax =
                        (lowAlert * 4) > 0 ? (lowAlert * 4) : 40;
                    final fillRatio =
                        isOut ? 0.0 : (stock / targetMax).clamp(0.05, 1.0);

                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: isOut
                            ? Border.all(
                                color: Colors.red.shade200, width: 1.2)
                            : (isLow
                                ? Border.all(
                                    color: Colors.orange.shade200, width: 1.2)
                                : null),
                      ),
                      child: Column(
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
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
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              color: _darkText,
                                            ),
                                          ),
                                        ),
                                        if (sku.isNotEmpty) ...[
                                          const SizedBox(width: 6),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 1.5,
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFF3EAE0),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              sku,
                                              style:
                                                  GoogleFonts.plusJakartaSans(
                                                fontSize: 9.5,
                                                fontWeight: FontWeight.w600,
                                                color: _mutedText,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${s.translateCategory(category)} • ${s.currency(price)} • ${s.unitCostInline(cost)}${taxRate > 0 ? ' • ${s.taxRateBadge(taxRate)}' : ''}',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 11,
                                        color: _mutedText,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Text(
                                          statusText,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: statusColor,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 1.5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFE9F4EC),
                                            borderRadius:
                                                BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            s.unitMarginInline(margin),
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 9.5,
                                              fontWeight: FontWeight.w700,
                                              color: _green,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Switch(
                                value: isAvailable && stock > 0,
                                activeTrackColor: _green,
                                onChanged: (val) async {
                                  final updates = <String, dynamic>{
                                    'isAvailable': val,
                                  };
                                  if (val && stock <= 0) {
                                    updates['stock'] = 10;
                                  }
                                  await SupabaseConfig.client
                                      .from('products')
                                      .update(updates)
                                      .eq('id', docId);
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),

                          // Stock Level Bar & Label
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                s.unitsLeftLabel(stock),
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: statusColor,
                                ),
                              ),
                              Text(
                                s.alertThresholdLabel(lowAlert),
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 10.5,
                                  color: _mutedText,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: fillRatio,
                              minHeight: 6,
                              backgroundColor: const Color(0xFFF3EAE0),
                              color: statusColor,
                            ),
                          ),

                          const SizedBox(height: 10),

                          // Quick Stepper & Restock Modal Trigger
                          Row(
                            children: [
                              _miniStepBtn(
                                icon: Icons.remove,
                                onTap: stock > 0
                                    ? () => _adjustStockQuick(
                                          docId: docId,
                                          data: data,
                                          delta: -1,
                                          type: 'manual',
                                        )
                                    : null,
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 10),
                                child: Text(
                                  '$stock',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w800,
                                    color: _darkText,
                                  ),
                                ),
                              ),
                              _miniStepBtn(
                                icon: Icons.add,
                                onTap: () => _adjustStockQuick(
                                  docId: docId,
                                  data: data,
                                  delta: 1,
                                  type: 'restock',
                                ),
                              ),
                              const SizedBox(width: 8),
                              InkWell(
                                onTap: () => _adjustStockQuick(
                                  docId: docId,
                                  data: data,
                                  delta: 10,
                                  type: 'restock',
                                ),
                                borderRadius: BorderRadius.circular(8),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE3F3E6),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    '+10',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: _green,
                                    ),
                                  ),
                                ),
                              ),
                              const Spacer(),
                              TextButton.icon(
                                onPressed: () => _openManageStockSheet(
                                    context, docId, data, s),
                                style: TextButton.styleFrom(
                                  foregroundColor: _brown,
                                  backgroundColor: const Color(0xFFF6EFE7),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  minimumSize: Size.zero,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                icon: const Icon(Icons.tune, size: 14),
                                label: Text(
                                  s.restockEditBtn,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),

            if (widget.baristaLevel >= 3)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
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
                      s.addNewProduct,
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
    );
  }

  Widget _buildStockLogsBody(AppStrings s) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: SupabaseConfig.client
          .from('stock_logs')
          .stream(primaryKey: ['id'])
          .order('createdAt', ascending: false)
          .limit(60),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: _brown),
          );
        }

        final docs = snapshot.data ?? [];
        final filteredLogs = docs.where((data) {
          if (_logFilter == 'all') return true;
          final type = data['type']?.toString() ?? 'manual';
          if (_logFilter == 'restock') {
            return type == 'restock' || type == 'cancel_restore';
          }
          return type == _logFilter;
        }).toList();

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _logFilterChip('all', s.periodAll),
                    const SizedBox(width: 8),
                    _logFilterChip('sale', s.stockLogTypeLabel('sale')),
                    const SizedBox(width: 8),
                    _logFilterChip('restock', s.stockLogTypeLabel('restock')),
                    const SizedBox(width: 8),
                    _logFilterChip('waste', s.stockLogTypeLabel('waste')),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: filteredLogs.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(28),
                        child: Text(
                          s.noStockLogsYet,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            color: _mutedText,
                          ),
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
                      itemCount: filteredLogs.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final data = filteredLogs[index];
                        final name =
                            data['productName']?.toString() ?? 'Product';
                        final type = data['type']?.toString() ?? 'manual';
                        final delta = (data['delta'] as num?)?.toInt() ?? 0;
                        final newStock =
                            (data['newStock'] as num?)?.toInt() ?? 0;
                        final note = data['note']?.toString() ?? '';
                        final dt = SupabaseConfig.parseDate(data['createdAt']);

                        final isPositive = delta > 0;
                        final isWaste = type == 'waste';
                        final badgeColor = isPositive
                            ? _green
                            : (isWaste ? Colors.red.shade700 : _brown);
                        final badgeBg = isPositive
                            ? const Color(0xFFE3F3E6)
                            : (isWaste
                                ? const Color(0xFFFDE8E8)
                                : const Color(0xFFF3EAE0));

                        return Container(
                          padding: const EdgeInsets.all(13),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: badgeBg,
                                  borderRadius: BorderRadius.circular(11),
                                ),
                                child: Center(
                                  child: Text(
                                    delta > 0 ? '+$delta' : '$delta',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w800,
                                      color: badgeColor,
                                    ),
                                  ),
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
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                        color: _darkText,
                                      ),
                                    ),
                                    Text(
                                      note.isNotEmpty
                                          ? '${s.stockLogTypeLabel(type)} • $note'
                                          : s.stockLogTypeLabel(type),
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 11,
                                        color: _mutedText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    s.stockBalanceAfter(newStock),
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: _darkText,
                                    ),
                                  ),
                                  Text(
                                    _formatShortDateTime(dt, s.isAr),
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 10,
                                      color: _mutedText,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  String _formatShortDateTime(DateTime dt, bool isAr) {
    final h = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
    final m = dt.minute.toString().padLeft(2, '0');
    final p = dt.hour >= 12 ? (isAr ? 'م' : 'PM') : (isAr ? 'ص' : 'AM');
    return '${dt.day}/${dt.month} • $h:$m $p';
  }

  Widget _kpiBox({
    required String title,
    required String value,
    required String sub,
    required Color subColor,
    Color bg = Colors.white,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                color: _mutedText,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: _darkText,
              ),
            ),
            const SizedBox(height: 2),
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

  Widget _miniStepBtn({required IconData icon, VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: const Color(0xFFF6EFE7),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          size: 15,
          color: onTap == null ? const Color(0xFFC5B8AC) : _darkText,
        ),
      ),
    );
  }

  Widget _statusChip(String key, String label) {
    final active = _statusFilter == key;
    return GestureDetector(
      onTap: () => setState(() => _statusFilter = key),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
        decoration: BoxDecoration(
          color: active ? _brown : Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: active ? Colors.white : _darkText,
          ),
        ),
      ),
    );
  }

  Widget _logFilterChip(String key, String label) {
    final active = _logFilter == key;
    return GestureDetector(
      onTap: () => setState(() => _logFilter = key),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
        decoration: BoxDecoration(
          color: active ? _brown : Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: active ? Colors.white : _darkText,
          ),
        ),
      ),
    );
  }
}
