import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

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

  String _selectedCategory = 'Coffee';
  String _processMethod = 'Washed';
  String _roastLevel = 'Med-Light';
  bool _autoTrack = true;
  int _inStock = 45;
  bool _availPos = true;
  bool _availMobile = true;
  bool _isFeatured = false;
  bool _isSaving = false;

  // Dynamic Modifier Groups saved per product in Firebase
  final List<Map<String, dynamic>> _modifierGroups = [];

  void _addPresetGroup(String title, bool required, List<Map<String, dynamic>> options) {
    setState(() {
      _modifierGroups.add({
        'title': title,
        'required': required,
        'options': options,
      });
    });
  }

  Future<void> _addCustomGroupDialog() async {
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
            'Add Modifier Group',
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Group Name (e.g. Cup Size, Grind)',
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Required'),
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
                        decoration: const InputDecoration(labelText: 'Option'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: optPriceCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: '+\$'),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_circle, color: _brown),
                      onPressed: () {
                        final n = optNameCtrl.text.trim();
                        if (n.isEmpty) return;
                        final p = double.tryParse(optPriceCtrl.text.trim()) ?? 0.0;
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
                    title: Text('${o['name']} (+\$${(o['extraPrice'] as double).toStringAsFixed(2)})'),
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
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: _brown),
              onPressed: () {
                if (titleCtrl.text.trim().isEmpty || options.isEmpty) return;
                _addPresetGroup(titleCtrl.text.trim(), isRequired, options);
                Navigator.pop(ctx);
              },
              child: const Text('Save Group', style: TextStyle(color: Colors.white)),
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

  Future<void> _saveProduct({required bool publish}) async {
    final name = _titleCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a Product Display Title')),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      await FirebaseFirestore.instance.collection('products').add({
        'name': name,
        'description': _descCtrl.text.trim().isEmpty
            ? 'Freshly crafted at Atelier Roast'
            : _descCtrl.text.trim(),
        'price': _price,
        'cost': _cost,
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
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(publish
              ? '$name published to Firebase Menu!'
              : '$name saved as draft.'),
          backgroundColor: _green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error saving product: $e'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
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
              'Add New Product',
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
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Discard',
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
                                cat,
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
                              'Product Visuals',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                color: _darkText,
                              ),
                            ),
                            Text(
                              'Primary',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                color: _mutedText,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Display photo for POS screen & customer app.',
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
                        _inputField('Image URL', _imageCtrl,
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
                            Icons.article_outlined, 'Essential Product Data'),
                        const SizedBox(height: 12),
                        _inputField(
                          'Product Display Title',
                          _titleCtrl,
                          hint: 'e.g. Guatemala Huehuetenango Single Origin',
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Tasting Notes & Story',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: _mutedText,
                              ),
                            ),
                            Text(
                              '${_descCtrl.text.length}/160 chars',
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
                            decoration: const InputDecoration(
                              border: InputBorder.none,
                              counterText: '',
                              hintText:
                                  'Milk chocolate, candied orange peel, and toasted hazelnut...',
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        _inputField('SKU Identifier', _skuCtrl),
                        const SizedBox(height: 12),
                        _inputField('Barcode / EAN', _barcodeCtrl),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // 3. Roastery Terroir & Specs
                  _card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _cardHeader(
                            Icons.public_outlined, 'Roastery Terroir & Specs'),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                                child: _inputField(
                                    'Origin & Region', _originCtrl)),
                            const SizedBox(width: 10),
                            Expanded(
                                child: _inputField(
                                    'Farm Elevation', _elevationCtrl)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Process Method',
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
                              label: Text(p),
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
                          'Target Roast Level',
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
                              label: Text(r),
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
                            Icons.payments_outlined, 'Pricing & Margins'),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _inputField(
                                'Retail Base Price (\$)',
                                _priceCtrl,
                                keyboardType: TextInputType.number,
                                onChanged: (_) => setState(() {}),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _inputField(
                                'Unit Cost (COGS)',
                                _costCtrl,
                                keyboardType: TextInputType.number,
                                onChanged: (_) => setState(() {}),
                              ),
                            ),
                          ],
                        ),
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
                                    'Gross Profit / Unit',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11,
                                      color: _green,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    '\$${_profit.toStringAsFixed(2)} per unit',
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
                                  '${_margin.toStringAsFixed(1)}% Margin',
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
                            _cardHeader(Icons.tune, 'Modifier Groups'),
                            TextButton.icon(
                              onPressed: _addCustomGroupDialog,
                              icon: const Icon(Icons.add, size: 16, color: _brown),
                              label: Text(
                                'Add Group',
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
                          'Define the options customers see when ordering this product (leave empty if none).',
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
                              label: const Text('+ Cup Size', style: TextStyle(fontSize: 11)),
                              backgroundColor: const Color(0xFFF6EFE7),
                              onPressed: () => _addPresetGroup('Cup Size', true, [
                                {'name': 'Small (8oz)', 'extraPrice': 0.0},
                                {'name': 'Regular (12oz)', 'extraPrice': 0.50},
                                {'name': 'Large (16oz)', 'extraPrice': 1.00},
                              ]),
                            ),
                            ActionChip(
                              label: const Text('+ Milk Base', style: TextStyle(fontSize: 11)),
                              backgroundColor: const Color(0xFFF6EFE7),
                              onPressed: () => _addPresetGroup('Milk Base', false, [
                                {'name': 'Oat Milk', 'extraPrice': 0.0},
                                {'name': 'Whole Milk', 'extraPrice': 0.0},
                                {'name': 'Almond Milk', 'extraPrice': 0.50},
                              ]),
                            ),
                            ActionChip(
                              label: const Text('+ Bag Weight', style: TextStyle(fontSize: 11)),
                              backgroundColor: const Color(0xFFF6EFE7),
                              onPressed: () => _addPresetGroup('Bag Size / Weight', true, [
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
                                        '${g['title']} (${g['required'] == true ? 'Required' : 'Optional'})',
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
                                      final p = (o['extraPrice'] as num).toDouble();
                                      return Chip(
                                        label: Text(
                                          p > 0
                                              ? '${o['name']} (+\$${p.toStringAsFixed(2)})'
                                              : '${o['name']}',
                                          style: const TextStyle(fontSize: 10.5),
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
                        _cardHeader(Icons.inventory_2_outlined,
                            'Inventory & Channels'),
                        const SizedBox(height: 10),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            'Automated Inventory Tracking',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: _darkText,
                            ),
                          ),
                          subtitle: Text(
                            'Deduct stock automatically upon order sale',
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
                                    'Current In-Stock',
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
                                'Low Stock Alert',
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
                            'Available on POS Register Terminal',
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
                            'Available on Patron Mobile Ordering',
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
                            'Mark as Downtown Feature Special',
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
                        : () => _saveProduct(publish: false),
                    icon: const Icon(Icons.save_outlined, size: 17),
                    label: const Text('Save Draft'),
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
                            : () => _saveProduct(publish: true),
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
                          _isSaving ? 'Publishing...' : 'Publish to Menu',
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
