import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
part 'navbar_state.dart';

class NavbarCubit extends Cubit<NavbarState> {
  NavbarCubit() : super(NavbarInitial());

  int currentIndex = 0;

  void changeIndex(int index) {
    final safeIndex = index.clamp(0, 2);
    if (currentIndex == safeIndex) return;
    currentIndex = safeIndex;
    emit(NavbarChanged(currentIndex));
  }
}
