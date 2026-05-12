import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc_project_starter/common/di/injector_module.dart';
import 'package:flutter_bloc_project_starter/common/router.dart';
import 'package:flutter_bloc_project_starter/common/utils/local_notification_route_actions.dart';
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

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 400));
      if (!mounted) return;
      await ReminderSchedulerService.ensureTimeZonesInitialized();
      await _localNotifications.ensureAndroidSchedulingPermissions();
      await _localNotifications.requestIosNotificationPermissions();
      if (mounted && _auth.currentUser != null) {
        await InjectorModule.locator<ReminderSchedulerService>().rescheduleReminders();
      }

      final coldRoute = await _localNotifications.consumeLaunchNotificationRoute();
      if (!mounted || coldRoute == null) return;
      await routeFromLocalNotificationTap(coldRoute);
    });

    // When user taps a notification while app is in background.
    _openedSub = _messaging.onMessageOpenedApp.listen((message) {
      _routeFromMessage(message);
    });

    // Foreground: mirror as local notification only when user opted in + OS allows.
    _foregroundSub = _messaging.onForegroundMessage.listen((message) async {
      if (!await _messaging.remoteReminderNotificationsAllowed()) {
        return;
      }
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
        unawaited(InjectorModule.locator<ReminderSchedulerService>().rescheduleReminders());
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
    unawaited(routeFromLocalNotificationTap(route));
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
