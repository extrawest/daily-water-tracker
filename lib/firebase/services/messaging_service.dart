import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc_project_starter/firebase/services/auth_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/firestore_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/local_notifications_service.dart';
import 'package:permission_handler/permission_handler.dart';

class MessagingService {
  MessagingService({
    required FirebaseMessaging messaging,
    required AuthService authService,
    required FirestoreService firestoreService,
    required LocalNotificationsService localNotifications,
  })  : _messaging = messaging,
        _authService = authService,
        _firestoreService = firestoreService,
        _localNotifications = localNotifications;

  final FirebaseMessaging _messaging;
  final AuthService _authService;
  final FirestoreService _firestoreService;
  final LocalNotificationsService _localNotifications;

  StreamSubscription<String>? _tokenRefreshSub;
  bool _started = false;
  bool _reminderTopicSubscribed = false;
  String? _pendingRoute;
  bool? _lastSyncedReminderTopicSubscribed;

  static const String dataRouteKey = 'route';

  Future<NotificationSettings> requestPermission() {
    return _messaging.requestPermission();
  }

  /// Runtime POST_NOTIFICATIONS (Android 13+) + FCM/APNs prompt. Call only when user is signed in.
  Future<void> setupPushNotificationsForSignedInUser() async {
    if (_authService.currentUser == null) return;
    try {
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
        await Permission.notification.request();
      }
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
        await _localNotifications.requestOsNotificationPermissions();
      }
      await requestPermission();
      await startTokenSync();
      await syncTokenNow();
      await syncReminderTopicWithPreferences();
    } catch (e, st) {
      if (kDebugMode) {
        // ignore: avoid_print
        print('setupPushNotificationsForSignedInUser: $e\n$st');
      }
    }
  }

  Future<void> teardownPushForSignedOutUser() async {
    try {
      _lastSyncedReminderTopicSubscribed = null;
      if (_reminderTopicSubscribed) {
        await unsubscribeFromTopic('reminder');
      }
    } catch (_) {}
    await stop();
  }

  Future<String?> getToken() => _messaging.getToken();

  /// Starts token refresh sync. Safe to call multiple times.
  Future<void> startTokenSync() async {
    if (_started) return;
    _started = true;

    // Always try to persist the latest token when a user is logged in.
    await syncTokenNow();

    _tokenRefreshSub = _messaging.onTokenRefresh.listen((token) async {
      await _persistToken(token);
    });
  }

  Future<void> stop() async {
    await _tokenRefreshSub?.cancel();
    _tokenRefreshSub = null;
    _started = false;
  }

  /// Persists the current token to Firestore if a user is signed in.
  Future<void> syncTokenNow() async {
    final user = _authService.currentUser;
    if (user == null) return;
    final token = await _messaging.getToken();
    await _persistToken(token);
  }

  Future<void> _persistToken(String? token) async {
    final user = _authService.currentUser;
    if (user == null) return;
    final trimmed = (token ?? '').trim();
    if (trimmed.isEmpty) return;

    try {
      await _firestoreService.updateUserProfile(fcmToken: trimmed);
    } catch (e, st) {
      if (kDebugMode) {
        // ignore: avoid_print
        print('Failed to persist FCM token: $e\n$st');
      }
    }
  }

  /// Subscribes to `reminder` only when Firestore allows reminders **and** OS notification permission is granted.
  Future<void> syncReminderTopicWithPreferences() async {
    if (_authService.currentUser == null) {
      _lastSyncedReminderTopicSubscribed = null;
      return;
    }
    try {
      final profile = await _firestoreService.getUserProfile();
      final os = await _localNotifications.areOsNotificationsEnabled();
      final pref = profile?.notificationsEnabled ?? true;
      final shouldSubscribe = pref && os;

      if (!shouldSubscribe) {
        await unsubscribeFromTopic('reminder');
        _lastSyncedReminderTopicSubscribed = false;
        return;
      }
      if (_lastSyncedReminderTopicSubscribed == true) return;
      await subscribeToTopic('reminder');
      _lastSyncedReminderTopicSubscribed = true;
    } catch (e, st) {
      if (kDebugMode) {
        // ignore: avoid_print
        print('syncReminderTopicWithPreferences: $e\n$st');
      }
    }
  }

  /// Whether FCM “reminder” pushes should be surfaced (foreground mirror / UI).
  Future<bool> remoteReminderNotificationsAllowed() async {
    if (_authService.currentUser == null) return false;
    final profile = await _firestoreService.getUserProfile();
    if (profile != null && !profile.notificationsEnabled) return false;
    return _localNotifications.areOsNotificationsEnabled();
  }

  /// Routes are handled in UI layer; here we only expose streams/hooks.
  Stream<RemoteMessage> get onForegroundMessage => FirebaseMessaging.onMessage;

  Stream<RemoteMessage> get onMessageOpenedApp => FirebaseMessaging.onMessageOpenedApp;

  Future<RemoteMessage?> getInitialMessage() => _messaging.getInitialMessage();

  /// Store a pending navigation route (used for terminated-state taps).
  void setPendingRoute(String? route) {
    final trimmed = (route ?? '').trim();
    _pendingRoute = trimmed.isEmpty ? null : trimmed;
  }

  /// Returns and clears any pending route.
  String? consumePendingRoute() {
    final v = _pendingRoute;
    _pendingRoute = null;
    return v;
  }

  /// Returns the pending route without clearing it.
  String? peekPendingRoute() => _pendingRoute;

  static String? routeFromMessage(RemoteMessage message) {
    final raw = message.data[dataRouteKey];
    if (raw is String) return raw.trim();
    return raw?.toString().trim();
  }

  /// Convenience: whether the incoming message was tapped from system tray.
  static bool isNotificationTap(RemoteMessage message) {
    // When opened from tray, message contains a notification or data.
    return message.notification != null || message.data.isNotEmpty;
  }

  /// Optional: subscribe to a topic (deferred per your request).
  Future<void> subscribeToTopic(String topic) async {
    if (topic == 'reminder') {
      _lastSyncedReminderTopicSubscribed = null;
    }
    await _messaging.subscribeToTopic(topic);
    if (topic == 'reminder') {
      _reminderTopicSubscribed = true;
    }
  }

  /// Optional: unsubscribe from topic.
  Future<void> unsubscribeFromTopic(String topic) async {
    if (topic == 'reminder') {
      _lastSyncedReminderTopicSubscribed = null;
    }
    await _messaging.unsubscribeFromTopic(topic);
    if (topic == 'reminder') {
      _reminderTopicSubscribed = false;
    }
  }

  bool get isReminderTopicSubscribed => _reminderTopicSubscribed;

  /// Helpful for debugging auth state decisions during routing.
  User? get currentUser => _authService.currentUser;
}

