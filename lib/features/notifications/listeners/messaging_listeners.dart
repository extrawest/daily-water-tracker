import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc_project_starter/common/di/injector_module.dart';
import 'package:flutter_bloc_project_starter/common/router.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_bloc_project_starter/firebase/services/messaging_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/auth_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/local_notifications_service.dart';

/// Wires Firebase Messaging to app-level side effects:
/// - ask notification permission (best-effort)
/// - persist FCM token to Firestore user profile
/// - route to Account tab on notification tap (background/terminated)
class MessagingListeners extends StatefulWidget {
  const MessagingListeners({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  State<MessagingListeners> createState() => _MessagingListenersState();
}

class _MessagingListenersState extends State<MessagingListeners> {
  final MessagingService _messaging = InjectorModule.locator<MessagingService>();
  final AuthService _auth = InjectorModule.locator<AuthService>();
  final LocalNotificationsService _localNotifications = InjectorModule.locator<LocalNotificationsService>();

  StreamSubscription<RemoteMessage>? _openedSub;
  StreamSubscription<User?>? _authSub;
  StreamSubscription<RemoteMessage>? _foregroundSub;

  @override
  void initState() {
    super.initState();

    final localInit = _localNotifications.initialize(onNotificationTap: (route) async {
      if (!mounted) return;
      _routeByName(route);
    });

    // When user taps a notification while app is in background.
    _openedSub = _messaging.onMessageOpenedApp.listen((message) {
      _routeFromMessage(message);
    });

    // Permission + token sync is best-effort. Token is persisted only when user is signed in.
    _messaging.requestPermission().then((_) => _messaging.startTokenSync());

    // Foreground: show a local notification so the user still sees it.
    _foregroundSub = _messaging.onForegroundMessage.listen((message) async {
      await localInit;
      final title = message.notification?.title;
      final body = message.notification?.body;
      if ((title ?? '').trim().isEmpty && (body ?? '').trim().isEmpty && message.data.isEmpty) {
        return;
      }
      final id = DateTime.now().millisecondsSinceEpoch.remainder(1 << 31);
      await _localNotifications.showForegroundNotification(
        id: id,
        title: title,
        body: body,
        data: message.data,
      );
    });

    _authSub = _auth.authStateChanges().listen((user) async {
      if (user == null) return;
      await _messaging.requestPermission();
      await _messaging.startTokenSync();
      await _messaging.syncTokenNow();

      // Task: subscribe a test user to topic `reminder`.
      // Safe to call multiple times; Firebase handles duplicates.
      await _messaging.subscribeToTopic('reminder');
    });
  }

  void _routeFromMessage(RemoteMessage message) {
    final isSignedIn = _messaging.currentUser != null;
    if (!isSignedIn) {
      // Keep the pending route so post-login can forward the user.
      _messaging.setPendingRoute(MessagingService.routeFromMessage(message));
      goRouter.go(loginRoute);
      return;
    }
    final route = MessagingService.routeFromMessage(message);
    _routeByName(route);
  }

  void _routeByName(String? route) {
    switch ((route ?? '').trim()) {
      case 'account':
      case '':
        goRouter.go(accountRoute);
        return;
      default:
        // Unknown route: fall back to Account (training requirement).
        goRouter.go(accountRoute);
        return;
    }
  }

  @override
  void dispose() {
    _openedSub?.cancel();
    _authSub?.cancel();
    _foregroundSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

