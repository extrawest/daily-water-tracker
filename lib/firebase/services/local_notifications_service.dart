import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

class LocalNotificationsService {
  LocalNotificationsService({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;

  static const String defaultChannelId = 'water_reminders';
  static const String defaultChannelName = 'Water reminders';
  static const String defaultChannelDescription = 'Daily water tracker reminders and updates.';

  static const String payloadRouteKey = 'route';

  Future<void> initialize({
    required Future<void> Function(String? route) onNotificationTap,
  }) async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();
    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (response) async {
        final route = _parseRouteFromPayload(response.payload);
        await onNotificationTap(route);
      },
      onDidReceiveBackgroundNotificationResponse: _backgroundTapHandler,
    );

    await _ensureAndroidChannel();
  }

  @pragma('vm:entry-point')
  static void _backgroundTapHandler(NotificationResponse response) {
    // Navigation is handled after [initialize] via [consumeLaunchNotificationRoute] or the tap callback.
    // Required top-level entry point for Android background notification actions.
  }

  /// Call after [initialize]. Handles cold start when the user opened the app from a notification.
  Future<String?> consumeLaunchNotificationRoute() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details == null || !details.didNotificationLaunchApp) return null;
    return _parseRouteFromPayload(details.notificationResponse?.payload);
  }

  Future<void> _ensureAndroidChannel() async {
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) return;

    const channel = AndroidNotificationChannel(
      defaultChannelId,
      defaultChannelName,
      description: defaultChannelDescription,
      importance: Importance.high,
    );

    await android.createNotificationChannel(channel);
  }

  Future<void> requestIosNotificationPermissions() async {
    final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    await ios?.requestPermissions(alert: true, badge: true, sound: true);
  }

  /// Android 12+ exact alarm permission when using [AndroidScheduleMode.exactAllowWhileIdle].
  Future<void> requestAndroidExactAlarmPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestExactAlarmsPermission();
  }

  Future<void> showForegroundNotification({
    required int id,
    required String? title,
    required String? body,
    Map<String, dynamic>? data,
  }) async {
    final payload = _encodePayload(data);

    const androidDetails = AndroidNotificationDetails(
      defaultChannelId,
      defaultChannelName,
      channelDescription: defaultChannelDescription,
      importance: Importance.high,
      priority: Priority.high,
      icon: 'ic_notification',
    );

    const iosDetails = DarwinNotificationDetails();
    const details = NotificationDetails(android: androidDetails, iOS: iosDetails);
    await _plugin.show(id, title, body, details, payload: payload);
  }

  /// One-shot local notification at [when] (device local wall clock).
  Future<void> scheduleZonedOneShot({
    required int id,
    required DateTime when,
    required String title,
    required String body,
    required String routePayload,
  }) async {
    if (!when.isAfter(DateTime.now())) return;

    const androidDetails = AndroidNotificationDetails(
      defaultChannelId,
      defaultChannelName,
      channelDescription: defaultChannelDescription,
      importance: Importance.high,
      priority: Priority.high,
      icon: 'ic_notification',
    );
    const iosDetails = DarwinNotificationDetails();
    const details = NotificationDetails(android: androidDetails, iOS: iosDetails);

    final scheduled = tz.TZDateTime.from(when, tz.local);
    final androidMode = defaultTargetPlatform == TargetPlatform.android
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;

    await _plugin.zonedSchedule(
      id,
      title,
      body,
      scheduled,
      details,
      androidScheduleMode: androidMode,
      payload: jsonEncode(<String, dynamic>{payloadRouteKey: routePayload}),
    );
  }

  Future<void> cancelNotification(int id) => _plugin.cancel(id);

  Future<void> cancelNotificationIdsInclusive(int startId, int endId) async {
    for (var id = startId; id <= endId; id++) {
      await _plugin.cancel(id);
    }
  }

  static String? _encodePayload(Map<String, dynamic>? data) {
    if (data == null || data.isEmpty) return null;
    try {
      return jsonEncode(data);
    } catch (e) {
      if (kDebugMode) {
        // ignore: avoid_print
        print('Failed to encode notification payload: $e');
      }
      return null;
    }
  }

  static String? _parseRouteFromPayload(String? payload) {
    if (payload == null || payload.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(payload);
      if (decoded is Map && decoded[payloadRouteKey] is String) {
        return (decoded[payloadRouteKey] as String).trim();
      }
    } catch (_) {}
    return null;
  }
}
