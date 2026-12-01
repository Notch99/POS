part of 'orders_cubit.dart';

@immutable
sealed class OrdersState {}

final class OrdersInitial extends OrdersState {}

final class OrdersUpdated extends OrdersState {
  final OrderModel? activeOrder;

  OrdersUpdated(this.activeOrder);
}

final class OrdersAllUpdated extends OrdersState {
  final List<OrderModel> orders;

  OrdersAllUpdated(this.orders);
}
