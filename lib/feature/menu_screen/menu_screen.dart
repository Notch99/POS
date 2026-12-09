import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pos/core/localization/locale_cubit.dart';
import 'package:pos/feature/barista_passkey/barista_passkey_screen.dart';
import 'package:pos/feature/item_customizer/item_customizer_screen.dart';
import 'package:pos/feature/menu_screen/cubits/cubit/menu_cubit.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final localeCubit = context.read<LocaleCubit>();

    return BlocProvider(create: (context) => MenuCubit()..getData(),
    child: Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _HiddenStaffTrigger(
                    onTriggered: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const BaristaPasskeyScreen(),
                        ),
                      );
                    },
                    child: Text(
                      s.goodMorning,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF1D1B17),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: localeCubit.toggleLanguage,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3EAE0),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.language,
                            size: 16,
                            color: Color(0xFF715743),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            localeCubit.isArabic ? 'EN' : 'عربي',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF715743),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 320,
                  height: 48,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFFFF),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x0F7C5E43),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Builder(
                    builder: (context) {
                      return TextField(
                        onChanged: (value) {
                          context.read<MenuCubit>().searchProducts(value);
                        },
                        textAlignVertical: TextAlignVertical.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      color: const Color(0xFF1D1B17),
                    ),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      prefixIcon: const Icon(
                        Icons.search,
                        color: Color(0xFF685C53),
                        size: 22,
                      ),
                      suffixIcon: const Icon(
                        Icons.mic_none_rounded,
                        color: Color(0xFF685C53),
                        size: 22,
                      ),
                      hintText: s.searchHint,
                      hintStyle: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        color: const Color(0xFF9E9389),
                      ),
                    ),
                  );
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            BlocBuilder<MenuCubit, MenuState>(
              builder: (context, state) {
                final cubit = context.read<MenuCubit>();
                if (cubit.categories.isEmpty) {
                  return const SizedBox.shrink();
                }

                return SizedBox(
                  height: 40,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    scrollDirection: Axis.horizontal,
                    itemCount: cubit.categories.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (context, index) {
                      final catName =
                          cubit.categories[index]['name']?.toString() ?? '';
                      final isSelected = cubit.selectedCategory == catName;

                      return GestureDetector(
                        onTap: () => cubit.selectCategory(catName),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFF715743)
                                : const Color(0xFFFFFFFF),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x0F7C5E43),
                                blurRadius: 6,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _categoryIcon(catName),
                                size: 16,
                                color: isSelected
                                    ? const Color(0xFFFFFFFF)
                                    : const Color(0xFF4F453E),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                catName,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: isSelected
                                      ? const Color(0xFFFFFFFF)
                                      : const Color(0xFF1D1B17),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            Expanded(child: BlocBuilder<MenuCubit, MenuState>(builder: (context,state){
              if (state is MenuLoading) return const Center(child: CircularProgressIndicator(),);
              if (state is MenuError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          s.isAr
                              ? 'تعذّر تحميل البيانات'
                              : 'Error in retrieving data',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1D1B17),
                          ),
                        ),
                        if (state.message.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            state.message,
                            textAlign: TextAlign.center,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11.5,
                              color: const Color(0xFF7C6C60),
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: () => context.read<MenuCubit>().getData(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF715743),
                            foregroundColor: Colors.white,
                          ),
                          icon: const Icon(Icons.refresh, size: 16),
                          label: Text(s.isAr ? 'إعادة المحاولة' : 'Retry'),
                        ),
                      ],
                    ),
                  ),
                );
              }
              if (state is MenuSuccess) {
                return GridView.builder(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.8,
                    ),
                    itemCount: state.products.length,
                    itemBuilder: (context, index){
                      final product = state.products[index];
                      final name = product['name']?.toString() ?? 'No Name';
                      final priceNum = (product['price'] as num?)?.toDouble() ??
                          double.tryParse(product['price']?.toString() ?? '') ??
                          0.0;
                      final imageUrl = product['image']?.toString() ?? '';
                      final int? stock =
                          (product['autoTrackInventory'] as bool? ?? true)
                              ? (product['stock'] as num?)?.toInt()
                              : null;
                      final int lowAlert =
                          (product['lowStockAlert'] as num?)?.toInt() ?? 8;

                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  ItemCustomizerScreen(product: product),
                            ),
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFFFFF),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Stack(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Image.network(
                                        imageUrl,
                                        width: double.infinity,
                                        height: double.infinity,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, _, _) => Container(
                                          color: const Color(0xFFF3EAE0),
                                          child: const Center(
                                            child: Icon(
                                              Icons.coffee,
                                              color: Color(0xFF8B6F5A),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    if (stock != null &&
                                        stock > 0 &&
                                        stock <= lowAlert)
                                      PositionedDirectional(
                                        bottom: 6,
                                        start: 6,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 7,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.orange.shade900
                                                .withValues(alpha: 0.9),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            s.onlyLeftBadge(stock),
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.plusJakartaSans(
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF1D1B17),
                                ),
                              ),
                              Text(
                                s.currency(priceNum),
                                style: GoogleFonts.plusJakartaSans(
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF8B6F5A),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    });

              }
              return const SizedBox.shrink();
            }))
          ],
        ),
      ),
    )
    );
  }

  IconData _categoryIcon(String name) {
    switch (name) {
      case 'Coffee':
        return Icons.coffee;
      case 'Hot Drinks':
        return Icons.local_cafe;
      case 'Cold Drinks':
        return Icons.ac_unit;
      case 'Pastries':
        return Icons.bakery_dining;
      default:
        return Icons.grid_view_rounded;
    }
  }
}

class _HiddenStaffTrigger extends StatefulWidget {
  final Widget child;
  final VoidCallback onTriggered;

  const _HiddenStaffTrigger({
    required this.child,
    required this.onTriggered,
  });

  @override
  State<_HiddenStaffTrigger> createState() => _HiddenStaffTriggerState();
}

class _HiddenStaffTriggerState extends State<_HiddenStaffTrigger> {
  static const int _requiredTaps = 5;
  static const Duration _tapResetWindow = Duration(seconds: 2);

  int _tapCount = 0;
  DateTime? _lastTapAt;

  void _handleTap() {
    final now = DateTime.now();
    if (_lastTapAt == null || now.difference(_lastTapAt!) > _tapResetWindow) {
      _tapCount = 0;
    }
    _tapCount++;
    _lastTapAt = now;

    if (_tapCount >= _requiredTaps) {
      _tapCount = 0;
      _lastTapAt = null;
      HapticFeedback.mediumImpact();
      widget.onTriggered();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _handleTap,
      child: widget.child,
    );
  }
}
