import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc_project_starter/common/di/injector_module.dart';
import 'package:flutter_bloc_project_starter/common/router.dart';
import 'package:flutter_bloc_project_starter/firebase/services/auth_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/local_notifications_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/messaging_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/reminder_scheduler_service.dart';

/// FCM wiring: permission/token after sign-in, routing from notification taps.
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

    final Future<void> localInit = () async {
      await _localNotifications.initialize(onNotificationTap: (route) async {
        if (!mounted) return;
        _routeByName(route);
      });
      final coldRoute = await _localNotifications.consumeLaunchNotificationRoute();
      if (!mounted || coldRoute == null) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _routeByName(coldRoute);
      });
    }();

    // When user taps a notification while app is in background.
    _openedSub = _messaging.onMessageOpenedApp.listen((message) {
      _routeFromMessage(message);
    });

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

    _authSub = _auth.authStateChanges().listen((user) {
      if (user == null) {
        unawaited(_messaging.teardownPushForSignedOutUser());
        unawaited(InjectorModule.locator<ReminderSchedulerService>().cancelAllScheduled());
        return;
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(_runPushSetupAfterUi());
      });
    });
  }

  /// Avoid prompting during route transitions; Android needs Activity ready for POST_NOTIFICATIONS.
  Future<void> _runPushSetupAfterUi() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    if (!mounted) return;
    await _messaging.setupPushNotificationsForSignedInUser();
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
      case ReminderSchedulerService.hydrationReminderRoute:
        unawaited(InjectorModule.locator<ReminderSchedulerService>().rescheduleReminders());
        goRouter.go(homeRoute);
        return;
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
