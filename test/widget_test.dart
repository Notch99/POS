import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos/core/localization/locale_cubit.dart';
import 'package:pos/feature/navbar/cubits/cubit/navbar_cubit.dart';
import 'package:pos/feature/navbar/navbar.dart';

void main() {
  testWidgets('Navbar hides Staff POS tab and keeps only 3 customer tabs', (
    WidgetTester tester,
  ) async {
    final localeCubit = LocaleCubit();
    final navbarCubit = NavbarCubit();
    addTearDown(localeCubit.close);
    addTearDown(navbarCubit.close);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: localeCubit),
          BlocProvider.value(value: navbarCubit),
        ],
        child: const MaterialApp(
          home: Scaffold(bottomNavigationBar: Navbar()),
        ),
      ),
    );

    final bottomNav = tester.widget<BottomNavigationBar>(
      find.byType(BottomNavigationBar),
    );
    expect(bottomNav.items.length, 3);
    expect(find.text('Menu'), findsOneWidget);
    expect(find.text('Cart'), findsOneWidget);
    expect(find.text('Orders'), findsOneWidget);
    expect(find.text('Staff POS'), findsNothing);
    expect(find.byIcon(Icons.point_of_sale_outlined), findsNothing);
  });

  test('NavbarCubit clamps out-of-bounds tab indices safely', () {
    final navbarCubit = NavbarCubit();
    addTearDown(navbarCubit.close);

    navbarCubit.changeIndex(3);
    expect(navbarCubit.currentIndex, 2);

    navbarCubit.changeIndex(-1);
    expect(navbarCubit.currentIndex, 0);
  });
}
