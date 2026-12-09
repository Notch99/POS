import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  static const String orderReadyChannelId = 'order_ready_channel';
  static const String orderReadyChannelName = 'Order Ready Alerts';
  static const String orderReadyChannelDesc =
      'Notifications when your order is ready for pickup';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  final ValueNotifier<bool> permissionGranted = ValueNotifier<bool>(false);
  bool _initialized = false;
  bool isArabic = false;

  Future<void> init() async {
    if (_initialized) return;

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const linuxSettings = LinuxInitializationSettings(
      defaultActionName: 'Open notification',
    );
    const windowsSettings = WindowsInitializationSettings(
      appName: 'Atelier Roast POS',
      appUserModelId: 'com.example.pos',
      guid: 'd49b0314-ee7a-4626-bf79-97cdb8a991bb',
    );
    const webSettings = WebInitializationSettings();

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
      macOS: darwinSettings,
      linux: linuxSettings,
      windows: windowsSettings,
      web: webSettings,
    );

    try {
      await _plugin.initialize(settings: initSettings);
    } catch (e) {
      debugPrint('Local notifications init failed: $e');
    }

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (androidPlugin != null) {
        const channel = AndroidNotificationChannel(
          orderReadyChannelId,
          orderReadyChannelName,
          description: orderReadyChannelDesc,
          importance: Importance.max,
          playSound: true,
          enableVibration: true,
        );
        await androidPlugin.createNotificationChannel(channel);
      }
    }

    _initialized = true;
    await refreshPermissionStatus();
  }

  Future<bool> refreshPermissionStatus() async {
    try {
      if (kIsWeb) {
        final webPlugin = _plugin.resolvePlatformSpecificImplementation<
            WebFlutterLocalNotificationsPlugin>();
        final granted =
            webPlugin?.permissionStatus == WebNotificationPermission.granted;
        permissionGranted.value = granted;
        return granted;
      }

      if (defaultTargetPlatform == TargetPlatform.android) {
        final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        final enabled = await androidPlugin?.areNotificationsEnabled() ?? false;
        permissionGranted.value = enabled;
        return enabled;
      }

      if (defaultTargetPlatform == TargetPlatform.iOS) {
        final iosPlugin = _plugin.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
        final status = await iosPlugin?.checkPermissions();
        final enabled = status?.isEnabled ?? false;
        permissionGranted.value = enabled;
        return enabled;
      }
    } catch (e) {
      debugPrint('Permission status check failed: $e');
    }
    return permissionGranted.value;
  }

  Future<bool> requestPermission() async {
    if (!_initialized) {
      await init();
    }

    bool granted = false;

    try {
      if (kIsWeb) {
        final webPlugin = _plugin.resolvePlatformSpecificImplementation<
            WebFlutterLocalNotificationsPlugin>();
        granted = await webPlugin?.requestNotificationsPermission() ?? false;
      } else if (defaultTargetPlatform == TargetPlatform.android) {
        final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        granted =
            await androidPlugin?.requestNotificationsPermission() ?? false;
      } else if (defaultTargetPlatform == TargetPlatform.iOS) {
        final iosPlugin = _plugin.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
        granted = await iosPlugin?.requestPermissions(
              alert: true,
              badge: true,
              sound: true,
            ) ??
            false;
      } else if (defaultTargetPlatform == TargetPlatform.macOS) {
        final macPlugin = _plugin.resolvePlatformSpecificImplementation<
            MacOSFlutterLocalNotificationsPlugin>();
        granted = await macPlugin?.requestPermissions(
              alert: true,
              badge: true,
              sound: true,
            ) ??
            false;
      } else {
        granted = true;
      }
    } catch (e) {
      debugPrint('Notification permission request failed: $e');
    }

    permissionGranted.value = granted;
    return granted;
  }

  Future<void> openAppNotificationSettings() async {
    try {
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
        await _plugin
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>()
            ?.openAppNotificationSettings();
      } else if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
        await _plugin
            .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin>()
            ?.openAppNotificationSettings();
      }
    } catch (e) {
      debugPrint('Open notification settings failed: $e');
    }
  }

  Future<void> showOrderReadyNotification({
    required String orderId,
    required String orderCode,
    required String customerName,
  }) async {
    final firstName = customerName.trim().isEmpty
        ? (isArabic ? 'عميلنا العزيز' : 'Guest')
        : customerName.trim().split(' ').first;

    final title = isArabic
        ? 'طلبك $orderCode جاهز! ☕'
        : 'Order $orderCode is Ready! ☕';
    final body = isArabic
        ? 'أهلاً $firstName، طلبك خلص وجاهز للاستلام من الكاشير.'
        : 'Hi $firstName, your order is finished and ready for pickup.';

    await showRawNotification(
      id: orderId.hashCode & 0x7fffffff,
      title: title,
      body: body,
      payload: orderId,
    );
  }

  Future<void> showRawNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    if (!_initialized) {
      await init();
    }

    const androidDetails = AndroidNotificationDetails(
      orderReadyChannelId,
      orderReadyChannelName,
      channelDescription: orderReadyChannelDesc,
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      icon: '@mipmap/ic_launcher',
    );
    const darwinDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBanner: true,
      presentList: true,
      presentSound: true,
    );
    const linuxDetails = LinuxNotificationDetails();
    const windowsDetails = WindowsNotificationDetails();
    const webDetails = WebNotificationDetails();

    const details = NotificationDetails(
      android: androidDetails,
      iOS: darwinDetails,
      macOS: darwinDetails,
      linux: linuxDetails,
      windows: windowsDetails,
      web: webDetails,
    );

    try {
      await _plugin.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: details,
        payload: payload,
      );
    } catch (e) {
      debugPrint('Show notification failed: $e');
    }
  }
}
