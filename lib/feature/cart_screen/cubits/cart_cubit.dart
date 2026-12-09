import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'cart_state.dart';

class CartItem {
  final String productId;
  final String name;
  final String category;
  final String image;
  final double unitPrice;
  final double? unitCost;
  final double taxRate;
  int quantity;
  final String size;
  final String roast;
  final String milk;
  final String syrup;
  final String temperature;
  final String instructions;
  final String? customSummary;

  CartItem({
    this.productId = '',
    required this.name,
    this.category = '',
    required this.image,
    required this.unitPrice,
    this.unitCost,
    this.taxRate = 0.0,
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

  double get totalTax => totalPrice * (taxRate / 100.0);

  double get effectiveUnitCost => unitCost ?? (unitPrice * 0.35);

  double get totalCost => effectiveUnitCost * quantity;

  double get totalProfit => totalPrice - totalCost;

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

  double get tax => items.fold(0.0, (sum, item) => sum + item.totalTax);

  double get total => subtotal + tax;

  int get totalCount => items.fold(0, (sum, item) => sum + item.quantity);

  void addToCart(CartItem newItem) {
    final existingIndex = items.indexWhere(
      (item) =>
          item.name == newItem.name &&
          item.taxRate == newItem.taxRate &&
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
