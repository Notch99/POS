import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/notifications/notification_service.dart';
import '../../../core/supabase/supabase_config.dart';
import '../../cart_screen/cubits/cart_cubit.dart';

part 'orders_state.dart';

class OrderModel {
  final String id;
  final String code;
  final List<CartItem> items;
  final double subtotal;
  final double discount;
  final double tax;
  final double total;
  final String paymentMethod;
  final String customerName;
  final String customerPhone;
  final String customerEmail;
  final String status; // 'new', 'preparing', 'ready'
  final bool isCustomerOrder;
  final String? customerDeviceId;
  final String? customerFcmToken;
  final DateTime createdAt;

  OrderModel({
    required this.id,
    required this.code,
    required this.items,
    required this.subtotal,
    this.discount = 0.0,
    required this.tax,
    required this.total,
    required this.paymentMethod,
    required this.customerName,
    this.customerPhone = '',
    this.customerEmail = '',
    required this.status,
    this.isCustomerOrder = true,
    this.customerDeviceId,
    this.customerFcmToken,
    required this.createdAt,
  });

  int get totalItems => items.fold(0, (s, item) => s + item.quantity);

  double get netSales {
    final net = subtotal - discount;
    return net > 0 ? net : (total - tax > 0 ? total - tax : total);
  }

  double get totalCost => items.fold(0, (s, item) => s + item.totalCost);

  double get netProfit => netSales - totalCost;

  factory OrderModel.fromMap(Map<String, dynamic> data, [String? overrideId]) {
    final rawItems = (data['items'] as List<dynamic>?) ?? [];
    final parsedItems = rawItems.map((e) {
      final m = Map<String, dynamic>.from(e as Map);
      return CartItem(
        productId: m['productId']?.toString() ?? '',
        name: m['name']?.toString() ?? '',
        category: m['category']?.toString() ?? '',
        image: m['image']?.toString() ?? '',
        unitPrice: (m['unitPrice'] as num?)?.toDouble() ?? 0.0,
        unitCost: (m['unitCost'] as num?)?.toDouble(),
        taxRate: (m['taxRate'] as num?)?.toDouble() ?? 0.0,
        quantity: (m['quantity'] as num?)?.toInt() ?? 1,
        size: m['size']?.toString() ?? 'Regular',
        roast: m['roast']?.toString() ?? 'House Blend',
        milk: m['milk']?.toString() ?? 'Oat Milk',
        syrup: m['syrup']?.toString() ?? 'No Syrup',
        temperature: m['temperature']?.toString() ?? 'Hot',
        instructions: m['instructions']?.toString() ?? '',
      );
    }).toList();

    return OrderModel(
      id: overrideId ?? data['id']?.toString() ?? '',
      code: data['code']?.toString() ?? '#A-000',
      items: parsedItems,
      subtotal: (data['subtotal'] as num?)?.toDouble() ?? 0.0,
      discount: (data['discount'] as num?)?.toDouble() ?? 0.0,
      tax: (data['tax'] as num?)?.toDouble() ?? 0.0,
      total: (data['total'] as num?)?.toDouble() ?? 0.0,
      paymentMethod: data['paymentMethod']?.toString() ?? 'Card',
      customerName: data['customerName']?.toString() ?? 'Guest',
      customerPhone: data['customerPhone']?.toString() ?? '',
      customerEmail: data['customerEmail']?.toString() ?? '',
      status: data['status']?.toString() ?? 'new',
      isCustomerOrder: data['isCustomerOrder'] as bool? ?? true,
      customerDeviceId: data['customerDeviceId']?.toString(),
      customerFcmToken: data['customerFcmToken']?.toString(),
      createdAt: SupabaseConfig.parseDate(data['createdAt']),
    );
  }
}

class OrdersCubit extends Cubit<OrdersState> {
  OrdersCubit() : super(OrdersInitial()) {
    _init();
  }

  static const _prefsMyOrdersKey = 'my_customer_order_ids';
  static const _prefsActiveOrderKey = 'active_customer_order_id';
  static const _prefsNotifiedOrdersKey = 'notified_ready_order_ids';
  static const _prefsDeviceIdKey = 'customer_device_id';

  StreamSubscription? _ordersSub;

  List<OrderModel> allOrders = [];
  String? _activeOrderId;
  String? _deviceId;
  final Set<String> _myOrderIds = {};
  final Set<String> _notifiedReadyOrderIds = {};
  final Map<String, String> _knownStatuses = {};
  final Map<String, Future<void>> _inFlightOrderRequests = {};
  final Set<String> _completedIdempotencyKeys = {};
  bool _hasInitialSnapshot = false;

  static String generateIdempotencyKey() {
    final ts = DateTime.now().microsecondsSinceEpoch;
    final rand = Random().nextInt(999999).toString().padLeft(6, '0');
    return 'ord_${ts}_$rand';
  }

  Future<void> _init() async {
    await _loadLocalPrefs();
    if (!isClosed) {
      listenToOrders();
    }
  }

  Future<void> _loadLocalPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      var savedDeviceId = prefs.getString(_prefsDeviceIdKey);
      if (savedDeviceId == null || savedDeviceId.isEmpty) {
        final rand = Random().nextInt(999999).toString().padLeft(6, '0');
        savedDeviceId =
            'dev_${DateTime.now().microsecondsSinceEpoch}_$rand';
        await prefs.setString(_prefsDeviceIdKey, savedDeviceId);
      }
      _deviceId = savedDeviceId;
      _activeOrderId = prefs.getString(_prefsActiveOrderKey);
      _myOrderIds
        ..clear()
        ..addAll(prefs.getStringList(_prefsMyOrdersKey) ?? const []);
      _notifiedReadyOrderIds
        ..clear()
        ..addAll(prefs.getStringList(_prefsNotifiedOrdersKey) ?? const []);
    } catch (e) {
      debugPrint('Failed loading local order prefs: $e');
    }
  }

  Future<void> _saveLocalPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_activeOrderId != null) {
        await prefs.setString(_prefsActiveOrderKey, _activeOrderId!);
      } else {
        await prefs.remove(_prefsActiveOrderKey);
      }
      await prefs.setStringList(_prefsMyOrdersKey, _myOrderIds.toList());
      await prefs.setStringList(
        _prefsNotifiedOrdersKey,
        _notifiedReadyOrderIds.toList(),
      );
    } catch (e) {
      debugPrint('Failed saving local order prefs: $e');
    }
  }

  bool _isMyCustomerOrder(OrderModel order) {
    if (!order.isCustomerOrder) return false;
    if (_deviceId != null &&
        order.customerDeviceId != null &&
        order.customerDeviceId!.isNotEmpty) {
      return order.customerDeviceId == _deviceId;
    }
    return _myOrderIds.contains(order.id) || _activeOrderId == order.id;
  }

  OrderModel? get activeOrder {
    if (_activeOrderId != null) {
      for (final o in allOrders) {
        if (o.id == _activeOrderId) return o;
      }
    }
    for (final o in allOrders) {
      if (_isMyCustomerOrder(o)) return o;
    }
    return null;
  }

  void listenToOrders() {
    _ordersSub?.cancel();
    _ordersSub = SupabaseConfig.client
        .from('orders')
        .stream(primaryKey: ['id'])
        .order('createdAt', ascending: false)
        .listen(
      (rows) {
        allOrders = rows
            .map((row) => OrderModel.fromMap(Map<String, dynamic>.from(row)))
            .toList();

        _handleOrderNotifications(allOrders);

        if (!isClosed) {
          emit(OrdersAllUpdated(allOrders));
        }
      },
      onError: (Object err) {
        debugPrint('Supabase orders stream error: $err');
      },
    );
  }

  void _handleOrderNotifications(List<OrderModel> orders) {
    if (!_hasInitialSnapshot) {
      _hasInitialSnapshot = true;
      final recentCutoff = DateTime.now().subtract(const Duration(hours: 24));
      for (final order in orders) {
        _knownStatuses[order.id] = order.status;
        if (_isMyCustomerOrder(order) &&
            order.status == 'ready' &&
            !_notifiedReadyOrderIds.contains(order.id) &&
            order.createdAt.isAfter(recentCutoff)) {
          _triggerReadyNotification(order);
        }
      }
      return;
    }

    for (final order in orders) {
      final prevStatus = _knownStatuses[order.id];
      _knownStatuses[order.id] = order.status;

      final transitionedToReady =
          prevStatus != null && prevStatus != 'ready' && order.status == 'ready';

      if (!transitionedToReady) continue;
      if (_notifiedReadyOrderIds.contains(order.id)) continue;

      if (_isMyCustomerOrder(order)) {
        _triggerReadyNotification(order);
      }
    }
  }

  void _triggerReadyNotification(OrderModel order) {
    _notifiedReadyOrderIds.add(order.id);
    _saveLocalPrefs();
    NotificationService.instance.showOrderReadyNotification(
      orderId: order.id,
      orderCode: order.code,
      customerName: order.customerName,
    );
  }

  Future<void> placeOrder({
    required List<CartItem> items,
    required double total,
    required String paymentMethod,
    required String customerName,
    String customerPhone = '',
    String customerEmail = '',
    double discount = 0.0,
    bool isCustomerOrder = true,
    String? idempotencyKey,
  }) async {
    final key = (idempotencyKey != null && idempotencyKey.trim().isNotEmpty)
        ? idempotencyKey.trim()
        : generateIdempotencyKey();

    if (_completedIdempotencyKeys.contains(key)) {
      return;
    }

    final existingInFlight = _inFlightOrderRequests[key];
    if (existingInFlight != null) {
      return existingInFlight;
    }

    final future = _executePlaceOrder(
      key: key,
      items: List<CartItem>.from(items),
      total: total,
      paymentMethod: paymentMethod,
      customerName: customerName,
      customerPhone: customerPhone,
      customerEmail: customerEmail,
      discount: discount,
      isCustomerOrder: isCustomerOrder,
    );
    _inFlightOrderRequests[key] = future;
    try {
      await future;
      _completedIdempotencyKeys.add(key);
    } finally {
      _inFlightOrderRequests.remove(key);
    }
  }

  Future<void> _executePlaceOrder({
    required String key,
    required List<CartItem> items,
    required double total,
    required String paymentMethod,
    required String customerName,
    required String customerPhone,
    required String customerEmail,
    required double discount,
    required bool isCustomerOrder,
  }) async {
    if (_deviceId == null) {
      await _loadLocalPrefs();
    }

    // 1) Supabase Query check for existing order with the same idempotencyKey
    final existingRows = await SupabaseConfig.client
        .from('orders')
        .select('id')
        .eq('idempotencyKey', key)
        .limit(1)
        .timeout(const Duration(seconds: 15));

    if (existingRows.isNotEmpty) {
      final existingId = existingRows.first['id'].toString();
      if (isCustomerOrder) {
        _activeOrderId = existingId;
        _myOrderIds.add(existingId);
        await _saveLocalPrefs();
      }
      return;
    }

    final subtotal = items.fold<double>(0, (s, i) => s + i.totalPrice);
    final discountedSubtotal =
        (subtotal - discount) > 0 ? (subtotal - discount) : 0.0;
    final tax = total - discountedSubtotal;

    // 2) Atomic Postgres RPC transaction: assigns sequential code, prevents duplicates,
    //    deducts stock, and writes stock_logs in one atomic operation.
    final res = await SupabaseConfig.client
        .rpc(
          'place_order_atomic',
          params: {
            'p_idempotency_key': key,
            'p_customer_name': customerName,
            'p_customer_phone': customerPhone.trim(),
            'p_customer_email': customerEmail.trim(),
            'p_payment_method': paymentMethod,
            'p_subtotal': subtotal,
            'p_discount': discount,
            'p_tax': tax < 0 ? 0.0 : tax,
            'p_total': total,
            'p_is_customer_order': isCustomerOrder,
            'p_customer_device_id': isCustomerOrder ? _deviceId : null,
            'p_locale': NotificationService.instance.isArabic ? 'ar' : 'en',
            'p_items': items
                .map((i) => {
                      'productId': i.productId,
                      'name': i.name,
                      'category': i.category,
                      'image': i.image,
                      'unitPrice': i.unitPrice,
                      'unitCost': i.effectiveUnitCost,
                      'taxRate': i.taxRate,
                      'quantity': i.quantity,
                      'size': i.size,
                      'roast': i.roast,
                      'milk': i.milk,
                      'syrup': i.syrup,
                      'temperature': i.temperature,
                      'instructions': i.instructions,
                    })
                .toList(),
          },
        )
        .timeout(const Duration(seconds: 20));

    final createdId = (res is Map ? res['id']?.toString() : null) ?? key;

    if (isCustomerOrder) {
      _activeOrderId = createdId;
      _myOrderIds.add(createdId);
      await _saveLocalPrefs();
    }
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
    await SupabaseConfig.client.from('orders').update({
      'status': newStatus,
      if (newStatus == 'ready')
        'readyAt': DateTime.now().toUtc().toIso8601String(),
    }).eq('id', orderId);

    if (newStatus == 'ready') {
      final order = allOrders.cast<OrderModel?>().firstWhere(
            (o) => o?.id == orderId,
            orElse: () => null,
          );
      if (order != null) {
        try {
          await SupabaseConfig.client.from('notifications').insert({
            'orderId': order.id,
            'orderCode': order.code,
            'customerName': order.customerName,
            if (order.customerDeviceId != null)
              'customerDeviceId': order.customerDeviceId,
            'titleEn': 'Order ${order.code} is Ready! ☕',
            'bodyEn':
                'Hi ${order.customerName}, your order is finished and ready for pickup.',
            'titleAr': 'طلبك ${order.code} جاهز! ☕',
            'bodyAr':
                'أهلاً ${order.customerName}، طلبك خلص وجاهز للاستلام من الكاشير.',
            'read': false,
          });
        } catch (e) {
          debugPrint('Failed writing notification log: $e');
        }
      }
    }
  }

  Future<void> cancelOrder([String? orderId]) async {
    final targetId = orderId ?? activeOrder?.id;
    if (targetId == null) return;

    await SupabaseConfig.client.rpc(
      'cancel_order_atomic',
      params: {'p_order_id': targetId},
    );

    _myOrderIds.remove(targetId);
    if (_activeOrderId == targetId) {
      _activeOrderId = null;
    }
    await _saveLocalPrefs();
  }

  @override
  Future<void> close() {
    _ordersSub?.cancel();
    return super.close();
  }
}
