import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pos/feature/menu_screen/cubits/cubit/menu_cubit.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (context) => MenuCubit()..getData(),
    child: Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Row(
              children: [
                const SizedBox(height: 80),
                TextButton(
                  onPressed: () {},
                  child: Text(
                    '  Good morning,',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1D1B17),
                    ),
                  ),
                ),
              ],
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
                      hintText: 'Search roasts, blends, pastries...',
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
              if (state is MenuError) return Center(child: Text('Error in retrieving data'));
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
                      final price = product['price']?.toString() ?? '0';
                      final imageUrl = product['image']?.toString() ?? '';

                      return Container(
                        decoration: BoxDecoration(
                          color: Color(0xFFFFFFFF),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.all(12),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                        Expanded(
                        child: Image.network(imageUrl, fit: BoxFit.cover),
                      ),
                      const SizedBox(height: 8),
                      Text(name),
                      Text('\$$price'),
                      ]
                      )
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
