import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cart_screen/cubits/cart_cubit.dart';

part 'orders_state.dart';

class OrderModel {
  final String id;
  final String code;
  final List<CartItem> items;
  final double subtotal;
  final double tax;
  final double total;
  final String paymentMethod;
  final String customerName;
  final String status; // 'new', 'preparing', 'ready'
  final DateTime createdAt;

  OrderModel({
    required this.id,
    required this.code,
    required this.items,
    required this.subtotal,
    required this.tax,
    required this.total,
    required this.paymentMethod,
    required this.customerName,
    required this.status,
    required this.createdAt,
  });

  int get totalItems => items.fold(0, (s, item) => s + item.quantity);

  factory OrderModel.fromFirestore(String id, Map<String, dynamic> data) {
    final rawItems = (data['items'] as List<dynamic>?) ?? [];
    final parsedItems = rawItems.map((e) {
      final m = Map<String, dynamic>.from(e as Map);
      return CartItem(
        name: m['name']?.toString() ?? '',
        image: m['image']?.toString() ?? '',
        unitPrice: (m['unitPrice'] as num?)?.toDouble() ?? 0.0,
        quantity: (m['quantity'] as num?)?.toInt() ?? 1,
        size: m['size']?.toString() ?? 'Regular',
        roast: m['roast']?.toString() ?? 'House Blend',
        milk: m['milk']?.toString() ?? 'Oat Milk',
        syrup: m['syrup']?.toString() ?? 'No Syrup',
        temperature: m['temperature']?.toString() ?? 'Hot',
        instructions: m['instructions']?.toString() ?? '',
      );
    }).toList();

    final ts = data['createdAt'];
    final created = ts is Timestamp ? ts.toDate() : DateTime.now();

    return OrderModel(
      id: id,
      code: data['code']?.toString() ?? '#A-000',
      items: parsedItems,
      subtotal: (data['subtotal'] as num?)?.toDouble() ?? 0.0,
      tax: (data['tax'] as num?)?.toDouble() ?? 0.0,
      total: (data['total'] as num?)?.toDouble() ?? 0.0,
      paymentMethod: data['paymentMethod']?.toString() ?? 'Card',
      customerName: data['customerName']?.toString() ?? 'Guest',
      status: data['status']?.toString() ?? 'new',
      createdAt: created,
    );
  }
}

class OrdersCubit extends Cubit<OrdersState> {
  OrdersCubit() : super(OrdersInitial()) {
    listenToOrders();
  }

  final _ordersRef = FirebaseFirestore.instance.collection('orders');
  final _counterRef =
      FirebaseFirestore.instance.collection('counters').doc('orders');
  StreamSubscription? _ordersSub;

  List<OrderModel> allOrders = [];
  String? _activeOrderId;

  OrderModel? get activeOrder {
    if (_activeOrderId == null) {
      return allOrders.isNotEmpty ? allOrders.first : null;
    }
    try {
      return allOrders.firstWhere((o) => o.id == _activeOrderId);
    } catch (_) {
      return null;
    }
  }

  void listenToOrders() {
    _ordersSub?.cancel();
    _ordersSub = _ordersRef
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen((snapshot) {
      allOrders = snapshot.docs
          .map((doc) => OrderModel.fromFirestore(doc.id, doc.data()))
          .toList();
      if (!isClosed) {
        emit(OrdersAllUpdated(allOrders));
      }
    });
  }

  Future<void> placeOrder({
    required List<CartItem> items,
    required double total,
    required String paymentMethod,
    required String customerName,
  }) async {
    // Sequential order number via Firestore Transaction (never repeats!)
    final nextNum = await FirebaseFirestore.instance.runTransaction((tx) async {
      final snap = await tx.get(_counterRef);
      final current =
          snap.exists ? ((snap.data()?['lastOrderNumber'] as num?)?.toInt() ?? 247) : 247;
      final next = current + 1;
      tx.set(_counterRef, {'lastOrderNumber': next}, SetOptions(merge: true));
      return next;
    });

    final code = '#A-$nextNum';
    final subtotal = items.fold<double>(0, (s, i) => s + i.totalPrice);
    final tax = total - subtotal;

    final docRef = await _ordersRef.add({
      'code': code,
      'orderNumber': nextNum,
      'customerName': customerName,
      'paymentMethod': paymentMethod,
      'subtotal': subtotal,
      'tax': tax < 0 ? 0.0 : tax,
      'total': total,
      'status': 'new',
      'createdAt': FieldValue.serverTimestamp(),
      'items': items
          .map((i) => {
                'name': i.name,
                'image': i.image,
                'unitPrice': i.unitPrice,
                'quantity': i.quantity,
                'size': i.size,
                'roast': i.roast,
                'milk': i.milk,
                'syrup': i.syrup,
                'temperature': i.temperature,
                'instructions': i.instructions,
              })
          .toList(),
    });

    _activeOrderId = docRef.id;
  }

  OrderModel? findByCodeOrId(String query) {
    final clean = query.trim().toLowerCase();
    for (final o in allOrders) {
      if (o.id.toLowerCase() == clean ||
          o.code.toLowerCase() == clean ||
          o.code.replaceAll('#', '').toLowerCase() == clean) {
        return o;
      }
    }
    return null;
  }

  Future<void> updateOrderStatus(String orderId, String newStatus) async {
    await _ordersRef.doc(orderId).update({'status': newStatus});
  }

  Future<void> cancelOrder([String? orderId]) async {
    final targetId = orderId ?? _activeOrderId;
    if (targetId == null) return;
    await _ordersRef.doc(targetId).delete();
    if (_activeOrderId == targetId) {
      _activeOrderId = null;
    }
  }

  @override
  Future<void> close() {
    _ordersSub?.cancel();
    return super.close();
  }
}
