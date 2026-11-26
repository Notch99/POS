import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'splash_state.dart';

class SplashCubit extends Cubit<SplashState> {
  SplashCubit() : super(SplashInitial()) {
    startSplash();
  }

  Timer? timer;

  void startSplash() {
    const duration = 1000;
    const interval = 30;

    int elapsed = 0;

    timer = Timer.periodic(
      const Duration(milliseconds: interval),
      (timer) {
        elapsed += interval;

        double progress = elapsed / (duration * 1000);

        if (progress >= 1) {
          timer.cancel();
          emit(SplashLoading(1));
          emit(SplashNavigateToOnboarding());
        } else {
          emit(SplashLoading(progress));
        }
      },
    );
  }

  @override
  Future<void> close() {
    timer?.cancel();
    return super.close();
  }
}