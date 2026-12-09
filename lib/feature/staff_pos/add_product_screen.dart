import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/localization/locale_cubit.dart';
import '../../core/supabase/supabase_config.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  static const _bgColor = Color(0xFFFFF8F1);
  static const _brown = Color(0xFF7D624E);
  static const _darkText = Color(0xFF1D1B17);
  static const _mutedText = Color(0xFF7C6C60);
  static const _green = Color(0xFF2E7D32);

  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _skuCtrl = TextEditingController(text: 'BEAN-GUA-04');
  final _barcodeCtrl = TextEditingController(text: '84117028994123');
  final _originCtrl = TextEditingController(text: 'Guatemala, Huehuetenango');
  final _elevationCtrl = TextEditingController(text: '1,850 MASL');
  final _priceCtrl = TextEditingController(text: '19.50');
  final _costCtrl = TextEditingController(text: '8.20');
  final _imageCtrl = TextEditingController(
    text:
        'https://commons.wikimedia.org/wiki/Special:FilePath/Flat_white_coffee_with_pretty_feather_pattern.jpg?width=600',
  );
  final _lowStockCtrl = TextEditingController(text: '10');
  final _taxRateCtrl = TextEditingController(text: '14');

  String _selectedCategory = 'Coffee';
  String _processMethod = 'Washed';
  String _roastLevel = 'Med-Light';
  bool _applyTax = false;
  bool _autoTrack = true;
  int _inStock = 45;
  bool _availPos = true;
  bool _availMobile = true;
  bool _isFeatured = false;
  bool _isSaving = false;

  // Dynamic Modifier Groups saved per product in Firebase
  final List<Map<String, dynamic>> _modifierGroups = [];

  void _addPresetGroup(
      String title, bool required, List<Map<String, dynamic>> options) {
    setState(() {
      _modifierGroups.add({
        'title': title,
        'required': required,
        'options': options,
      });
    });
  }

  Future<void> _addCustomGroupDialog(AppStrings s) async {
    final titleCtrl = TextEditingController();
    final optNameCtrl = TextEditingController();
    final optPriceCtrl = TextEditingController(text: '0.00');
    bool isRequired = true;
    final List<Map<String, dynamic>> options = [];

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          backgroundColor: _bgColor,
          title: Text(
            s.addModifierGroupTitle,
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: InputDecoration(
                    labelText: s.groupNameLabel,
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(s.requiredLabel),
                  value: isRequired,
                  activeTrackColor: _brown,
                  onChanged: (v) => setDlg(() => isRequired = v),
                ),
                const Divider(),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: optNameCtrl,
                        decoration: InputDecoration(labelText: s.optionLabel),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: optPriceCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(labelText: '+${s.currencyUnit}'),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_circle, color: _brown),
                      onPressed: () {
                        final n = optNameCtrl.text.trim();
                        if (n.isEmpty) return;
                        final p =
                            double.tryParse(optPriceCtrl.text.trim()) ?? 0.0;
                        setDlg(() {
                          options.add({'name': n, 'extraPrice': p});
                          optNameCtrl.clear();
                          optPriceCtrl.text = '0.00';
                        });
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ...options.map(
                  (o) => ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                        '${o['name']} (+${s.currency(o['extraPrice'] as double)})'),
                    trailing: IconButton(
                      icon: const Icon(Icons.close, size: 16),
                      onPressed: () => setDlg(() => options.remove(o)),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(s.cancel),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: _brown),
              onPressed: () {
                if (titleCtrl.text.trim().isEmpty || options.isEmpty) return;
                _addPresetGroup(titleCtrl.text.trim(), isRequired, options);
                Navigator.pop(ctx);
              },
              child: Text(
                s.saveGroup,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static const _categories = [
    'Coffee',
    'Hot Drinks',
    'Cold Drinks',
    'Pastries',
  ];

  static const _processes = ['Washed', 'Natural', 'Honey', 'Anaerobic'];
  static const _roasts = ['Light', 'Med-Light', 'Medium', 'Med-Dark'];

  double get _price => double.tryParse(_priceCtrl.text.trim()) ?? 0.0;
  double get _cost => double.tryParse(_costCtrl.text.trim()) ?? 0.0;
  double get _profit => _price - _cost;
  double get _margin => _price > 0 ? (_profit / _price) * 100 : 0.0;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _skuCtrl.dispose();
    _barcodeCtrl.dispose();
    _originCtrl.dispose();
    _elevationCtrl.dispose();
    _priceCtrl.dispose();
    _costCtrl.dispose();
    _imageCtrl.dispose();
    _lowStockCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveProduct({
    required bool publish,
    required AppStrings s,
  }) async {
    final name = _titleCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.enterProductTitleAlert)),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      await SupabaseConfig.client.from('products').insert({
        'name': name,
        'description': _descCtrl.text.trim().isEmpty
            ? 'Freshly crafted at Atelier Roast'
            : _descCtrl.text.trim(),
        'price': _price,
        'cost': _cost,
        'taxRate': _applyTax
            ? (double.tryParse(_taxRateCtrl.text.trim()) ?? 0.0)
                .clamp(0.0, 100.0)
            : 0.0,
        'rating': 4.9,
        'category': _selectedCategory,
        'sku': _skuCtrl.text.trim(),
        'barcode': _barcodeCtrl.text.trim(),
        'origin': _originCtrl.text.trim(),
        'elevation': _elevationCtrl.text.trim(),
        'processMethod': _processMethod,
        'roastLevel': _roastLevel,
        'autoTrackInventory': _autoTrack,
        'stock': _inStock,
        'lowStockAlert': int.tryParse(_lowStockCtrl.text.trim()) ?? 10,
        'isAvailable': publish && _availMobile,
        'isDraft': !publish,
        'isFeatured': _isFeatured,
        'image': _imageCtrl.text.trim(),
        'modifierGroups': _modifierGroups,
      });

      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            publish ? s.productPublishedMsg(name) : s.productDraftMsg(name),
          ),
          backgroundColor: _green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(s.errorSavingProduct(e.toString())),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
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
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.addNewProduct,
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
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              s.discard,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: _mutedText,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category Selector Pills
                  SizedBox(
                    height: 36,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _categories.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final cat = _categories[index];
                        final active = _selectedCategory == cat;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedCategory = cat),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(
                              color: active ? _brown : Colors.white,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Center(
                              child: Text(
                                s.translateCategory(cat),
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: active ? Colors.white : _darkText,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 16),

                  // 1. Product Visuals
                  _card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              s.productVisuals,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                color: _darkText,
                              ),
                            ),
                            Text(
                              s.primaryLabel,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                color: _mutedText,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          s.productVisualsSub,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            color: _mutedText,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: SizedBox(
                            width: double.infinity,
                            height: 160,
                            child: _imageCtrl.text.trim().isNotEmpty
                                ? Image.network(
                                    _imageCtrl.text.trim(),
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => Container(
                                      color: const Color(0xFFF3EAE0),
                                      child: const Icon(Icons.coffee,
                                          size: 48, color: _brown),
                                    ),
                                  )
                                : Container(
                                    color: const Color(0xFFF3EAE0),
                                    child: const Icon(Icons.coffee,
                                        size: 48, color: _brown),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        _inputField(s.imageUrlLabel, _imageCtrl,
                            onChanged: (_) => setState(() {})),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // 2. Essential Product Data
                  _card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _cardHeader(
                            Icons.article_outlined, s.essentialProductData),
                        const SizedBox(height: 12),
                        _inputField(
                          s.productDisplayTitle,
                          _titleCtrl,
                          hint: s.productTitleHint,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              s.tastingNotesStory,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: _mutedText,
                              ),
                            ),
                            Text(
                              s.charsCount(_descCtrl.text.length),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10.5,
                                color: _mutedText,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFDF8F2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: TextField(
                            controller: _descCtrl,
                            maxLines: 3,
                            maxLength: 160,
                            onChanged: (_) => setState(() {}),
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              counterText: '',
                              hintText: s.tastingNotesHint,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        _inputField(s.skuIdentifier, _skuCtrl),
                        const SizedBox(height: 12),
                        _inputField(s.barcodeEan, _barcodeCtrl),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // 3. Roastery Terroir & Specs
                  _card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _cardHeader(Icons.public_outlined, s.roasterySpecs),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                                child: _inputField(s.originRegion, _originCtrl)),
                            const SizedBox(width: 10),
                            Expanded(
                                child: _inputField(
                                    s.farmElevation, _elevationCtrl)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          s.processMethod,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: _mutedText,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: _processes.map((p) {
                            final active = _processMethod == p;
                            return ChoiceChip(
                              label: Text(s.translateProcess(p)),
                              selected: active,
                              selectedColor: _brown,
                              labelStyle: TextStyle(
                                color: active ? Colors.white : _darkText,
                                fontSize: 12,
                              ),
                              backgroundColor: const Color(0xFFF6EFE7),
                              onSelected: (_) =>
                                  setState(() => _processMethod = p),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          s.targetRoastLevel,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: _mutedText,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: _roasts.map((r) {
                            final active = _roastLevel == r;
                            return ChoiceChip(
                              label: Text(s.translateRoast(r)),
                              selected: active,
                              selectedColor: _brown,
                              labelStyle: TextStyle(
                                color: active ? Colors.white : _darkText,
                                fontSize: 12,
                              ),
                              backgroundColor: const Color(0xFFF6EFE7),
                              onSelected: (_) =>
                                  setState(() => _roastLevel = r),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // 4. Pricing & Margins
                  _card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _cardHeader(
                            Icons.payments_outlined, s.pricingMargins),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _inputField(
                                s.retailBasePrice,
                                _priceCtrl,
                                keyboardType: TextInputType.number,
                                onChanged: (_) => setState(() {}),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _inputField(
                                s.unitCost,
                                _costCtrl,
                                keyboardType: TextInputType.number,
                                onChanged: (_) => setState(() {}),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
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
                          value: _applyTax,
                          onChanged: (v) => setState(() => _applyTax = v),
                        ),
                        if (_applyTax) ...[
                          _inputField(
                            s.taxRatePercentLabel,
                            _taxRateCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                          ),
                        ],
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE9F4EC),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    s.grossProfitUnit,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11,
                                      color: _green,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    s.perUnitPrice(_profit),
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: _green,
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
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Text(
                                  s.marginPercent(_margin),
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
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // 4b. Modifier Groups (Options for this product)
                  _card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _cardHeader(Icons.tune, s.modifierGroups),
                            TextButton.icon(
                              onPressed: () => _addCustomGroupDialog(s),
                              icon:
                                  const Icon(Icons.add, size: 16, color: _brown),
                              label: Text(
                                s.addGroup,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: _brown,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Text(
                          s.modifierGroupsDesc,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            color: _mutedText,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            ActionChip(
                              label: Text(s.presetCupSize,
                                  style: const TextStyle(fontSize: 11)),
                              backgroundColor: const Color(0xFFF6EFE7),
                              onPressed: () => _addPresetGroup('Cup Size', true, [
                                {'name': 'Small (8oz)', 'extraPrice': 0.0},
                                {'name': 'Regular (12oz)', 'extraPrice': 0.50},
                                {'name': 'Large (16oz)', 'extraPrice': 1.00},
                              ]),
                            ),
                            ActionChip(
                              label: Text(s.presetMilkBase,
                                  style: const TextStyle(fontSize: 11)),
                              backgroundColor: const Color(0xFFF6EFE7),
                              onPressed: () =>
                                  _addPresetGroup('Milk Base', false, [
                                {'name': 'Oat Milk', 'extraPrice': 0.0},
                                {'name': 'Whole Milk', 'extraPrice': 0.0},
                                {'name': 'Almond Milk', 'extraPrice': 0.50},
                              ]),
                            ),
                            ActionChip(
                              label: Text(s.presetBagWeight,
                                  style: const TextStyle(fontSize: 11)),
                              backgroundColor: const Color(0xFFF6EFE7),
                              onPressed: () =>
                                  _addPresetGroup('Bag Size / Weight', true, [
                                {'name': '250g', 'extraPrice': 0.0},
                                {'name': '500g', 'extraPrice': 14.0},
                                {'name': '1kg Bulk', 'extraPrice': 36.0},
                              ]),
                            ),
                          ],
                        ),
                        if (_modifierGroups.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          ...List.generate(_modifierGroups.length, (i) {
                            final g = _modifierGroups[i];
                            final opts = (g['options'] as List<dynamic>);
                            final reqText = g['required'] == true
                                ? s.requiredLabel
                                : s.optionalLabel;
                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFDF8F2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        '${g['title']} ($reqText)',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: _darkText,
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: () => setState(
                                            () => _modifierGroups.removeAt(i)),
                                        child: const Icon(Icons.delete_outline,
                                            size: 16, color: _mutedText),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 4,
                                    children: opts.map((o) {
                                      final p = (o['extraPrice'] as num)
                                          .toDouble();
                                      return Chip(
                                        label: Text(
                                          p > 0
                                              ? '${o['name']} (+${s.currency(p)})'
                                              : '${o['name']}',
                                          style:
                                              const TextStyle(fontSize: 10.5),
                                        ),
                                        backgroundColor: Colors.white,
                                        materialTapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      );
                                    }).toList(),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // 5. Inventory & Channels
                  _card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _cardHeader(
                            Icons.inventory_2_outlined, s.inventoryChannels),
                        const SizedBox(height: 10),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            s.automatedTracking,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: _darkText,
                            ),
                          ),
                          subtitle: Text(
                            s.automatedTrackingSub,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              color: _mutedText,
                            ),
                          ),
                          value: _autoTrack,
                          activeTrackColor: _brown,
                          onChanged: (v) => setState(() => _autoTrack = v),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    s.currentInStock,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: _mutedText,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Container(
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFDF8F2),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        IconButton(
                                          icon: const Icon(Icons.remove,
                                              size: 16),
                                          onPressed: _inStock > 0
                                              ? () => setState(() => _inStock--)
                                              : null,
                                        ),
                                        Text(
                                          '$_inStock',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.add, size: 16),
                                          onPressed: () =>
                                              setState(() => _inStock++),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _inputField(
                                s.lowStockAlert,
                                _lowStockCtrl,
                                keyboardType: TextInputType.number,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          value: _availPos,
                          activeColor: _brown,
                          title: Text(
                            s.availOnPos,
                            style: GoogleFonts.plusJakartaSans(fontSize: 12.5),
                          ),
                          onChanged: (v) =>
                              setState(() => _availPos = v ?? true),
                        ),
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          value: _availMobile,
                          activeColor: _brown,
                          title: Text(
                            s.availOnMobile,
                            style: GoogleFonts.plusJakartaSans(fontSize: 12.5),
                          ),
                          onChanged: (v) =>
                              setState(() => _availMobile = v ?? true),
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          value: _isFeatured,
                          activeTrackColor: _green,
                          title: Text(
                            s.markFeatured,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          onChanged: (v) => setState(() => _isFeatured = v),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Sticky Bottom Bar
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            color: Colors.white,
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: _isSaving
                        ? null
                        : () => _saveProduct(publish: false, s: s),
                    icon: const Icon(Icons.save_outlined, size: 17),
                    label: Text(s.saveDraft),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _darkText,
                      side: const BorderSide(color: Color(0xFFE8DDD2)),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: _isSaving
                            ? null
                            : () => _saveProduct(publish: true, s: s),
                        icon: _isSaving
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.rocket_launch_outlined,
                                size: 17),
                        label: Text(
                          _isSaving ? s.publishing : s.publishToMenu,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _brown,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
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

  Widget _card({required Widget child}) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: child,
      ),
    );
  }

  Widget _cardHeader(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, size: 18, color: _brown),
        const SizedBox(width: 8),
        Text(
          title,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
            color: _darkText,
          ),
        ),
      ],
    );
  }

  Widget _inputField(
    String label,
    TextEditingController controller, {
    String? hint,
    TextInputType keyboardType = TextInputType.text,
    ValueChanged<String>? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: _mutedText,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFFDF8F2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            onChanged: onChanged,
            style: GoogleFonts.plusJakartaSans(fontSize: 13, color: _darkText),
            decoration: InputDecoration(
              border: InputBorder.none,
              hintText: hint,
              hintStyle: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                color: const Color(0xFFB5A99F),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
