part of 'navbar_cubit.dart';

@immutable
sealed class NavbarState {}

final class NavbarInitial extends NavbarState {}

final class NavbarChanged extends NavbarState {
  final int currentIndex;

  NavbarChanged(this.currentIndex);
}
