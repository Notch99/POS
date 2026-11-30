import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'cubits/cubit/navbar_cubit.dart';

class Navbar extends StatelessWidget {
  const Navbar({super.key});

  static const _selectedColor = Color(0xFF715743);
  static const _unselectedColor = Color(0xFF4F453E);

  @override
  Widget build(BuildContext context) {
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
            _buildItem('assets/icons/menu.svg', 'Menu', cubit.currentIndex == 0),
            _buildItem('assets/icons/cart.svg', 'Cart', cubit.currentIndex == 1),
            _buildItem('assets/icons/orders.svg', 'Orders', cubit.currentIndex == 2),
          ],
        );
      },
    );
  }

  BottomNavigationBarItem _buildItem(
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
