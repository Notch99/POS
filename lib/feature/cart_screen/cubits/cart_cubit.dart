import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'cart_state.dart';

class CartItem {
  final String name;
  final String image;
  final double unitPrice;
  int quantity;
  final String size;
  final String roast;
  final String milk;
  final String syrup;
  final String temperature;
  final String instructions;
  final String? customSummary;

  CartItem({
    required this.name,
    required this.image,
    required this.unitPrice,
    required this.quantity,
    this.size = 'Standard',
    this.roast = '',
    this.milk = '',
    this.syrup = 'No Syrup',
    this.temperature = '',
    this.instructions = '',
    this.customSummary,
  });

  double get totalPrice => unitPrice * quantity;

  String get customizationSummary {
    if (customSummary != null && customSummary!.isNotEmpty) {
      return customSummary!;
    }
    return [size, roast, milk, if (syrup != 'No Syrup') syrup]
        .where((s) => s.isNotEmpty)
        .join(' • ');
  }
}

class CartCubit extends Cubit<CartState> {
  CartCubit() : super(CartInitial());

  final List<CartItem> items = [];

  double get subtotal =>
      items.fold(0, (sum, item) => sum + item.totalPrice);

  double get tax => subtotal * 0.05;

  double get total => subtotal + tax;

  int get totalCount => items.fold(0, (sum, item) => sum + item.quantity);

  void addToCart(CartItem newItem) {
    final existingIndex = items.indexWhere(
      (item) =>
          item.name == newItem.name &&
          item.size == newItem.size &&
          item.roast == newItem.roast &&
          item.milk == newItem.milk &&
          item.syrup == newItem.syrup &&
          item.temperature == newItem.temperature &&
          item.instructions == newItem.instructions,
    );

    if (existingIndex != -1) {
      items[existingIndex].quantity += newItem.quantity;
    } else {
      items.add(newItem);
    }

    emit(CartUpdated(List.from(items)));
  }

  void incrementQuantity(int index) {
    items[index].quantity++;
    emit(CartUpdated(List.from(items)));
  }

  void decrementQuantity(int index) {
    if (items[index].quantity > 1) {
      items[index].quantity--;
    } else {
      items.removeAt(index);
    }
    emit(CartUpdated(List.from(items)));
  }

  void removeItem(int index) {
    items.removeAt(index);
    emit(CartUpdated(List.from(items)));
  }

  void clearCart() {
    items.clear();
    emit(CartUpdated(List.from(items)));
  }
}
