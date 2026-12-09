part of 'menu_cubit.dart';

@immutable
sealed class MenuState {}

final class MenuInitial extends MenuState {}

class MenuLoading extends MenuState{}
class MenuSuccess extends MenuState{
  final List<Map<String, dynamic>> products;
  MenuSuccess(this.products);
}
class MenuError extends MenuState {
  final String message;
  MenuError([this.message = '']);
}