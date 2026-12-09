import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pos/core/notifications/notification_service.dart';
import 'package:pos/feature/cart_screen/cart_screen.dart';
import 'package:pos/feature/menu_screen/menu_screen.dart';
import 'package:pos/feature/orders_screen/orders_screen.dart';
import '../../feature/navbar/cubits/cubit/navbar_cubit.dart';
import '../../feature/navbar/navbar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const List<Widget> _screens = [
    MenuScreen(),
    CartScreen(),
    OrdersScreen(),
  ];

  @override
  void initState() {
    super.initState();
    if (!kIsWeb) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        NotificationService.instance.requestPermission();
      });
    }
  }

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
