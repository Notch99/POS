import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'cubits/splash_cubit.dart';
import 'cubits/splash_state.dart';
import '../onboarding _screen/onboarding_screen.dart';
import 'package:google_fonts/google_fonts.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<SplashCubit, SplashState>(
      listener: (context, state) {
        if (state is SplashNavigateToOnboarding) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const OnboardingScreen()),
          );
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFFFF8F1),
        body: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 55),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 112,
                    height: 112,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3EAE0),
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Center(
                      child: Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFAF5ED),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x147C5E43),
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Center(
                          child: SvgPicture.asset(
                            'assets/icons/Icon.svg',
                            width: 36,
                            height: 36,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20,),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Gold Coffee',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 30,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1D1B17),
                   ),
                  ),
                ],
              ),
              Text('Roastery and Coffee Shop',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF685C53),
                  ),
                  ),
                  const SizedBox(height: 20,),
              BlocBuilder<SplashCubit, SplashState>(
                builder: (context, state) {
                double progress = 0;
                if(state is SplashLoading){
                  progress = state.progress;
                }
                return Padding(padding: const EdgeInsets.symmetric(horizontal: 40),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 10,
                  backgroundColor: const Color(0xFFF9F3EB),
                  color: Color(0xFF8B6F5A),
                  borderRadius: BorderRadius.circular(8),
                ),
                );
                },
              ),
              const SizedBox(height: 10,),
              Row(
                children: [
                  SizedBox(width: 45,),
                 Text('Syncing daily roast & menu...',
                 style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: Color(0xFF4F453E),
                 ),
                 ),
              ],),
              const SizedBox(height: 300,),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    backgroundColor: Color(0xFF3B6548),
                    radius: 3,
                  ),
                  Text('  Initailizing POS & Bar Sync',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: Color(0xFF81756D),
                  ),
                  )
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
