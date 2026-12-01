import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/localization/locale_cubit.dart';
import 'feature/cart_screen/cubits/cart_cubit.dart';
import 'feature/orders_screen/cubits/orders_cubit.dart';
import 'feature/splash_screen/cubits/splash_cubit.dart';
import 'feature/splash_screen/splash_screen.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => LocaleCubit()),
        BlocProvider(create: (context) => CartCubit()),
        BlocProvider(create: (context) => OrdersCubit()),
      ],
      child: BlocBuilder<LocaleCubit, Locale>(
        builder: (context, locale) {
          return Directionality(
            textDirection: locale.languageCode == 'ar'
                ? TextDirection.rtl
                : TextDirection.ltr,
            child: MaterialApp(
              title: 'Pos',
              locale: locale,
              theme: ThemeData(
                scaffoldBackgroundColor: const Color(0xFFfff8f1),
              ),
              debugShowCheckedModeBanner: false,
              builder: (context, child) {
                return Directionality(
                  textDirection: locale.languageCode == 'ar'
                      ? TextDirection.rtl
                      : TextDirection.ltr,
                  child: child ?? const SizedBox.shrink(),
                );
              },
              home: BlocProvider(
                create: (context) => SplashCubit(),
                child: const SplashScreen(),
              ),
            ),
          );
        },
      ),
    );
  }
}
