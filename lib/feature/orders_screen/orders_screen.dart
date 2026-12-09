import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../core/localization/locale_cubit.dart';
import '../../core/notifications/notification_service.dart';
import 'cubits/orders_cubit.dart';

class OrdersScreen extends StatefulWidget {
  final bool showBackButton;

  const OrdersScreen({super.key, this.showBackButton = false});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen>
    with WidgetsBindingObserver {
  static const _bgColor = Color(0xFFFFF8F1);
  static const _brown = Color(0xFF8B6F5A);
  static const _darkText = Color(0xFF1D1B17);
  static const _mutedText = Color(0xFF7C6C60);
  static const _green = Color(0xFF2E7D32);

  bool _summaryExpanded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    NotificationService.instance.refreshPermissionStatus();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      NotificationService.instance.refreshPermissionStatus();
    }
  }

  Future<void> _handleEnableNotifications(AppStrings s) async {
    final granted = await NotificationService.instance.requestPermission();
    if (!mounted) return;
    if (granted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(s.notificationsEnabledMsg),
          backgroundColor: _green,
        ),
      );
    } else {
      await NotificationService.instance.openAppNotificationSettings();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(s.notificationsDeniedMsg),
          backgroundColor: _brown,
        ),
      );
    }
  }

  String _formatTime(DateTime dt, bool isAr) {
    final hour = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
    final min = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? (isAr ? 'م' : 'PM') : (isAr ? 'ص' : 'AM');
    return '$hour:$min $period';
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: _bgColor,
        elevation: 0,
        automaticallyImplyLeading: widget.showBackButton,
        leading: widget.showBackButton
            ? IconButton(
                icon: const Icon(Icons.arrow_back, color: _darkText),
                onPressed: () => Navigator.pop(context),
              )
            : null,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  s.brandName,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: _darkText,
                  ),
                ),
                const SizedBox(width: 6),
                const CircleAvatar(radius: 2.5, backgroundColor: _brown),
                const SizedBox(width: 6),
                Text(
                  s.orders,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _brown,
                  ),
                ),
              ],
            ),
            Text(
              s.branchName,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                color: _mutedText,
              ),
            ),
          ],
        ),
        actions: [
          ValueListenableBuilder<bool>(
            valueListenable: NotificationService.instance.permissionGranted,
            builder: (context, granted, _) {
              return IconButton(
                onPressed: () => _handleEnableNotifications(s),
                tooltip: granted
                    ? s.notificationsEnabledMsg
                    : s.enableNotificationsPrompt,
                icon: CircleAvatar(
                  radius: 17,
                  backgroundColor: granted
                      ? const Color(0xFFE3F3E6)
                      : const Color(0xFFF3EAE0),
                  child: Icon(
                    granted
                        ? Icons.notifications_active_outlined
                        : Icons.notifications_off_outlined,
                    size: 18,
                    color: granted ? _green : _brown,
                  ),
                ),
              );
            },
          ),
          const Padding(
            padding: EdgeInsetsDirectional.only(end: 14),
            child: CircleAvatar(
              radius: 17,
              backgroundColor: Color(0xFFF3EAE0),
              child: Icon(Icons.coffee, size: 18, color: _brown),
            ),
          ),
        ],
      ),
      body: BlocBuilder<OrdersCubit, OrdersState>(
        builder: (context, state) {
          final order = context.read<OrdersCubit>().activeOrder;

          if (order == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: const BoxDecoration(
                        color: Color(0xFFF3EAE0),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.receipt_long_outlined,
                        size: 36,
                        color: _brown,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      s.noActiveOrders,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: _darkText,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      s.noActiveOrdersSub,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        color: _mutedText,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final firstName = order.customerName.split(' ').first;
          final pickupTime = _formatTime(
            order.createdAt.add(const Duration(minutes: 10)),
            s.isAr,
          );
          final receivedTime = _formatTime(order.createdAt, s.isAr);
          final isReady = order.status == 'ready';

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            child: Column(
              children: [
                // Notification Permission Banner if not granted yet
                ValueListenableBuilder<bool>(
                  valueListenable:
                      NotificationService.instance.permissionGranted,
                  builder: (context, granted, _) {
                    if (granted) return const SizedBox.shrink();
                    return Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5EDE4),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFE5D6C5)),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.notifications_active_outlined,
                            color: _brown,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              s.enableNotificationsPrompt,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: _darkText,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: () => _handleEnableNotifications(s),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _brown,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: Text(
                              s.enableNotificationsBtn,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),

                // Green Check Header
                Container(
                  width: 64,
                  height: 64,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE3ECE4),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: CircleAvatar(
                      radius: 20,
                      backgroundColor: _green,
                      child: Icon(
                        isReady ? Icons.local_cafe : Icons.check,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  isReady ? s.orderReadyHeadline : s.orderConfirmed,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: isReady ? _green : _darkText,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  isReady
                      ? s.orderReadySubtitle(firstName)
                      : s.orderSentThankYou(firstName),
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    height: 1.4,
                    color: _mutedText,
                  ),
                ),
                const SizedBox(height: 20),

                // Pickup Code Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x0F7C5E43),
                        blurRadius: 10,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            s.pickupCode,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.8,
                              color: _mutedText,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF3EAE0),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.schedule,
                                  size: 13,
                                  color: _green,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  pickupTime,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: _darkText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                order.code,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w800,
                                  color: _brown,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                s.scanAtCashier,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: _mutedText,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFDF8F2),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFFE8DDD2),
                              ),
                            ),
                            child: QrImageView(
                              data: order.code,
                              version: QrVersions.auto,
                              size: 82,
                              eyeStyle: const QrEyeStyle(
                                eyeShape: QrEyeShape.square,
                                color: _darkText,
                              ),
                              dataModuleStyle: const QrDataModuleStyle(
                                dataModuleShape: QrDataModuleShape.square,
                                color: _darkText,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Divider(color: Color(0xFFF3EAE0), height: 1),
                      ),
                      Row(
                        children: [
                          const Icon(
                            Icons.access_time,
                            size: 15,
                            color: _brown,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            isReady ? s.readyForPickup : s.readyInMins,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: isReady ? _green : _darkText,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(
                            Icons.storefront_outlined,
                            size: 15,
                            color: _mutedText,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            s.counterLine,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              color: _mutedText,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Live Preparation Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x0F7C5E43),
                        blurRadius: 10,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            s.livePreparation,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: _darkText,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE3F3E6),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              isReady ? s.readyForPickup : s.inProgress,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: _green,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _prepStep(
                        title: s.orderReceived,
                        subtitle: s.sentToQueue,
                        time: receivedTime,
                        isCompleted: true,
                        isActive: order.status == 'new',
                        showLine: true,
                      ),
                      _prepStep(
                        title: s.preparingBrew,
                        subtitle: s.baristaPreparingSub,
                        time: order.status == 'preparing' ? s.nowLabel : '',
                        isCompleted: isReady,
                        isActive: order.status == 'preparing',
                        showLine: true,
                        badgeText: s.originBadge,
                      ),
                      _prepStep(
                        title: s.readyForPickup,
                        subtitle: s.listenForOrder(order.code),
                        time: isReady ? s.ready : '',
                        isCompleted: isReady,
                        isActive: false,
                        showLine: false,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Expandable Order Summary
                GestureDetector(
                  onTap: () =>
                      setState(() => _summaryExpanded = !_summaryExpanded),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.receipt_outlined,
                                  size: 18,
                                  color: _brown,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  s.orderSummaryWithCount(order.totalItems),
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: _darkText,
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                Text(
                                  s.currency(order.total),
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: _darkText,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(
                                  _summaryExpanded
                                      ? Icons.keyboard_arrow_up
                                      : Icons.keyboard_arrow_down,
                                  size: 18,
                                  color: _mutedText,
                                ),
                              ],
                            ),
                          ],
                        ),
                        if (_summaryExpanded) ...[
                          const Divider(color: Color(0xFFF3EAE0), height: 20),
                          ...order.items.map(
                            (item) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${item.quantity}x ${item.name} (${s.translateOption(item.size)})',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12.5,
                                        color: _mutedText,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    s.currency(item.totalPrice),
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: _darkText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                TextButton.icon(
                  onPressed: () {
                    context.read<OrdersCubit>().cancelOrder();
                    if (widget.showBackButton) Navigator.pop(context);
                  },
                  icon: const Icon(
                    Icons.cancel_outlined,
                    size: 16,
                    color: _mutedText,
                  ),
                  label: Text(
                    s.cancelOrder,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: _mutedText,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _prepStep({
    required String title,
    required String subtitle,
    required String time,
    required bool isCompleted,
    required bool isActive,
    required bool showLine,
    String? badgeText,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isCompleted
                      ? _green
                      : (isActive
                          ? const Color(0xFFEFE2D6)
                          : const Color(0xFFF3EAE0)),
                ),
                child: isCompleted
                    ? const Icon(Icons.check, size: 13, color: Colors.white)
                    : (isActive
                        ? const Center(
                            child: CircleAvatar(
                              radius: 4.5,
                              backgroundColor: _brown,
                            ),
                          )
                        : const Center(
                            child: CircleAvatar(
                              radius: 4,
                              backgroundColor: Color(0xFFD5C7BA),
                            ),
                          )),
              ),
              if (showLine)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    color: const Color(0xFFEAE0D5),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: showLine ? 16 : 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: (isCompleted || isActive)
                                ? _darkText
                                : _mutedText,
                          ),
                        ),
                      ),
                      if (time.isNotEmpty)
                        Text(
                          time,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            color: _mutedText,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11.5,
                      color: _mutedText,
                    ),
                  ),
                  if (badgeText != null) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF9F3EB),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.eco, size: 13, color: _brown),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              badgeText,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                color: _brown,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
