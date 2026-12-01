import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../core/localization/locale_cubit.dart';
import 'cubits/cubit/navbar_cubit.dart';

class Navbar extends StatelessWidget {
  const Navbar({super.key});

  static const _selectedColor = Color(0xFF715743);
  static const _unselectedColor = Color(0xFF4F453E);

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return BlocBuilder<NavbarCubit, NavbarState>(
      builder: (context, state) {
        final cubit = context.read<NavbarCubit>();
        return BottomNavigationBar(
          backgroundColor: const Color(0xFFFFFFFF),
          type: BottomNavigationBarType.fixed,
          currentIndex: cubit.currentIndex,
          onTap: cubit.changeIndex,
          selectedItemColor: _selectedColor,
          unselectedItemColor: _unselectedColor,
          items: [
            _buildSvgItem('assets/icons/menu.svg', s.menu, cubit.currentIndex == 0),
            _buildSvgItem('assets/icons/cart.svg', s.cart, cubit.currentIndex == 1),
            _buildSvgItem('assets/icons/orders.svg', s.orders, cubit.currentIndex == 2),
            BottomNavigationBarItem(
              icon: Icon(
                Icons.point_of_sale_outlined,
                color: cubit.currentIndex == 3
                    ? _selectedColor
                    : _unselectedColor,
              ),
              label: s.staffPos,
            ),
          ],
        );
      },
    );
  }

  BottomNavigationBarItem _buildSvgItem(
    String assetPath,
    String label,
    bool isSelected,
  ) {
    return BottomNavigationBarItem(
      icon: SvgPicture.asset(
        assetPath,
        colorFilter: ColorFilter.mode(
          isSelected ? _selectedColor : _unselectedColor,
          BlendMode.srcIn,
        ),
      ),
      label: label,
    );
  }
}
