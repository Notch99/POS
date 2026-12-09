import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/localization/locale_cubit.dart';
import '../cart_screen/cubits/cart_cubit.dart';

class ItemCustomizerScreen extends StatefulWidget {
  final Map<String, dynamic> product;

  const ItemCustomizerScreen({super.key, required this.product});

  @override
  State<ItemCustomizerScreen> createState() => _ItemCustomizerScreenState();
}

class _ItemCustomizerScreenState extends State<ItemCustomizerScreen> {
  static const _bgColor = Color(0xFFFFF8F1);
  static const _brown = Color(0xFF8B6F5A);
  static const _darkText = Color(0xFF1D1B17);
  static const _mutedText = Color(0xFF7C6C60);

  bool _isFavorite = false;
  int _quantity = 1;

  // Dynamic selections: groupIndex -> selected option Map
  final Map<int, Map<String, dynamic>> _selectedByGroup = {};

  final TextEditingController _notesController = TextEditingController();
  int _notesLength = 0;

  List<Map<String, dynamic>> get _modifierGroups {
    final raw = widget.product['modifierGroups'];
    if (raw is List) {
      return raw.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    }
    return [];
  }

  @override
  void initState() {
    super.initState();
    final groups = _modifierGroups;
    for (int i = 0; i < groups.length; i++) {
      final opts = (groups[i]['options'] as List<dynamic>?) ?? [];
      if (opts.isNotEmpty) {
        _selectedByGroup[i] = Map<String, dynamic>.from(opts.first as Map);
      }
    }
  }

  double get _basePrice {
    final raw = widget.product['price'];
    if (raw is num) return raw.toDouble();
    return double.tryParse(raw?.toString() ?? '0') ?? 0.0;
  }

  double get _unitPrice {
    double extra = 0.0;
    for (final opt in _selectedByGroup.values) {
      extra += (opt['extraPrice'] as num?)?.toDouble() ?? 0.0;
    }
    return _basePrice + extra;
  }

  double get _totalPrice => _unitPrice * _quantity;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final name = widget.product['name']?.toString() ?? 'Item';
    final description = widget.product['description']?.toString() ??
        'Freshly prepared at Atelier Roast.';
    final imageUrl = widget.product['image']?.toString() ?? '';
    final groups = _modifierGroups;
    final int? trackedStock =
        (widget.product['autoTrackInventory'] as bool? ?? true)
            ? (widget.product['stock'] as num?)?.toInt()
            : null;
    final int lowAlert =
        (widget.product['lowStockAlert'] as num?)?.toInt() ?? 8;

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
              s.itemCustomizer,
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
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: CircleAvatar(
              radius: 18,
              backgroundColor: const Color(0xFFF3EAE0),
              backgroundImage:
                  imageUrl.isNotEmpty ? NetworkImage(imageUrl) : null,
              child: imageUrl.isEmpty
                  ? const Icon(Icons.coffee, size: 18, color: _brown)
                  : null,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Hero Image + Overlapping Card
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      SizedBox(
                        width: double.infinity,
                        height: 220,
                        child: imageUrl.isNotEmpty
                            ? Image.network(
                                imageUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => Container(
                                  color: const Color(0xFFF3EAE0),
                                  child: const Icon(
                                    Icons.coffee,
                                    size: 56,
                                    color: _brown,
                                  ),
                                ),
                              )
                            : Container(
                                color: const Color(0xFFF3EAE0),
                                child: const Icon(
                                  Icons.coffee,
                                  size: 56,
                                  color: _brown,
                                ),
                              ),
                      ),
                      Positioned(
                        top: 12,
                        right: 16,
                        child: Row(
                          children: [
                            if (widget.product['isFeatured'] == true)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.eco,
                                      size: 13,
                                      color: Color(0xFF2E7D32),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'House Favorite',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: _darkText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: () =>
                                  setState(() => _isFavorite = !_isFavorite),
                              child: CircleAvatar(
                                radius: 16,
                                backgroundColor: Colors.white,
                                child: Icon(
                                  _isFavorite
                                      ? Icons.favorite
                                      : Icons.favorite_border,
                                  size: 17,
                                  color: _isFavorite ? Colors.red : _brown,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        margin: const EdgeInsets.fromLTRB(16, 175, 16, 0),
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x127C5E43),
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
                                Expanded(
                                  child: Text(
                                    name,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                      color: _darkText,
                                    ),
                                  ),
                                ),
                                Text(
                                  s.currency(_basePrice),
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                    color: _brown,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              description,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12.5,
                                height: 1.45,
                                color: _mutedText,
                              ),
                            ),
                            if (widget.product['category'] != null) ...[
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: [
                                  _tagChip(
                                      widget.product['category'].toString()),
                                  if (widget.product['roastLevel'] != null)
                                    _tagChip(widget.product['roastLevel']
                                        .toString()),
                                  if (widget.product['processMethod'] != null)
                                    _tagChip(widget.product['processMethod']
                                        .toString()),
                                  if (trackedStock != null &&
                                      trackedStock > 0 &&
                                      trackedStock <= lowAlert)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFFF3E0),
                                        borderRadius:
                                            BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        s.onlyLeftBadge(trackedStock),
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.orange.shade900,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 22),

                  // Dynamic Modifier Groups from Firebase for THIS product
                  ...List.generate(groups.length, (groupIndex) {
                    final group = groups[groupIndex];
                    final title = group['title']?.toString() ?? 'Options';
                    final isRequired = group['required'] == true;
                    final opts = (group['options'] as List<dynamic>? ?? [])
                        .map((e) => Map<String, dynamic>.from(e as Map))
                        .toList();
                    final currentSelected = _selectedByGroup[groupIndex];

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _sectionHeader(
                            title, isRequired ? 'Required' : 'Optional'),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: opts.map((opt) {
                              final optName = opt['name']?.toString() ?? '';
                              final extra =
                                  (opt['extraPrice'] as num?)?.toDouble() ??
                                      0.0;
                              final isSelected =
                                  currentSelected?['name'] == optName;

                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    if (isSelected && !isRequired) {
                                      _selectedByGroup.remove(groupIndex);
                                    } else {
                                      _selectedByGroup[groupIndex] = opt;
                                    }
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected ? _brown : Colors.white,
                                    borderRadius: BorderRadius.circular(14),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Color(0x0A7C5E43),
                                        blurRadius: 6,
                                        offset: Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Text(
                                    extra > 0
                                        ? '$optName (+${s.currency(extra)})'
                                        : optName,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color:
                                          isSelected ? Colors.white : _darkText,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    );
                  }),

                  // Special Barista Instructions
                  _sectionHeader(
                    s.specialInstructions,
                    '$_notesLength/120',
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: TextField(
                        controller: _notesController,
                        maxLength: 120,
                        maxLines: 3,
                        onChanged: (val) =>
                            setState(() => _notesLength = val.length),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          color: _darkText,
                        ),
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          counterText: '',
                          hintText: s.instructionsHint,
                          hintStyle: GoogleFonts.plusJakartaSans(
                            fontSize: 12.5,
                            color: const Color(0xFFB5A99F),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Sticky Bottom Bar
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            decoration: const BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Color(0x147C5E43),
                  blurRadius: 10,
                  offset: Offset(0, -3),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9F3EB),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: _quantity > 1
                              ? () => setState(() => _quantity--)
                              : null,
                          icon: const Icon(Icons.remove, size: 18),
                          color: _darkText,
                        ),
                        Text(
                          '$_quantity',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: _darkText,
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            if (trackedStock != null &&
                                _quantity >= trackedStock) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content:
                                      Text(s.maxStockReachedMsg(trackedStock)),
                                  backgroundColor: Colors.orange.shade800,
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                              return;
                            }
                            setState(() => _quantity++);
                          },
                          icon: const Icon(Icons.add, size: 18),
                          color: _darkText,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () {
                          final selectedLabels = _selectedByGroup.values
                              .map((o) => o['name']?.toString() ?? '')
                              .where((s) => s.isNotEmpty)
                              .join(' • ');

                          context.read<CartCubit>().addToCart(
                                CartItem(
                                  productId:
                                      widget.product['id']?.toString() ?? '',
                                  name: name,
                                  category:
                                      widget.product['category']?.toString() ??
                                          '',
                                  image: imageUrl,
                                  unitPrice: _unitPrice,
                                  unitCost:
                                      (widget.product['cost'] as num?)?.toDouble(),
                                  taxRate:
                                      (widget.product['taxRate'] as num?)
                                              ?.toDouble() ??
                                          0.0,
                                  quantity: _quantity,
                                  customSummary: selectedLabels.isNotEmpty
                                      ? selectedLabels
                                      : 'Standard',
                                  size: selectedLabels.isNotEmpty
                                      ? selectedLabels
                                      : 'Standard',
                                  instructions: _notesController.text.trim(),
                                ),
                              );
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('$name added to cart'),
                              backgroundColor: const Color(0xFF715743),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _brown,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              s.addToCart,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              s.currency(_totalPrice),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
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

  Widget _sectionHeader(String title, String trailing) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: _darkText,
            ),
          ),
          Text(
            trailing,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11.5,
              color: _mutedText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _tagChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF3EAE0),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 10.5,
          fontWeight: FontWeight.w500,
          color: _mutedText,
        ),
      ),
    );
  }
}
