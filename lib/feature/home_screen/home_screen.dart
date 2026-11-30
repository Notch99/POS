import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pos/feature/menu_screen/menu_screen.dart';
import '../../feature/navbar/cubits/cubit/navbar_cubit.dart';
import '../../feature/navbar/navbar.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const List<Widget> _screens = [
     MenuScreen(),
    Center(child: Text('Cart')),
    Center(child: Text('Orders')),
  ];

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => NavbarCubit(),
      child: Scaffold(
        bottomNavigationBar: const Navbar(),
        body: BlocBuilder<NavbarCubit, NavbarState>(
          builder: (context, state) {
            final currentIndex = context.read<NavbarCubit>().currentIndex;
            return _screens[currentIndex];
          },
        ),
      ),
    );
  }
}
