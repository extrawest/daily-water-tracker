import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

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
    const initSettings = InitializationSettings(android: androidInit);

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
    // No-op: UI navigation is handled on app start via Firebase getInitialMessage/onMessageOpenedApp.
    // This exists to satisfy plugin requirements for background callback entry-point.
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

    const details = NotificationDetails(android: androidDetails);
    await _plugin.show(id, title, body, details, payload: payload);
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

