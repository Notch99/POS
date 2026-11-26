import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'feature/splash_screen/cubits/splash_cubit.dart';
import 'feature/splash_screen/splash_screen.dart';
import 'package:google_fonts/google_fonts.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pos',
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFfff8f1),
      ),
      debugShowCheckedModeBanner: false,
      home: BlocProvider(
        create: (context) => SplashCubit(),
        child: const SplashScreen(),
      ),
    );
  }
}