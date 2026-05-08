import 'dart:async';
import 'dart:developer' as developer;
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';

import 'application.dart';
import 'common/assets.dart';
import 'common/services/services.dart';
import 'common/utils/crashlytics.dart';
import 'common/widgets/global_bloc_provider.dart';
import 'common/widgets/repository_holder.dart';
import 'features/auth/listeners/analytics_listeners.dart';
import 'features/notifications/listeners/messaging_listeners.dart';
import 'firebase/messaging_background_handler.dart';
import 'firebase/services/messaging_service.dart';
import 'common/di/injector_module.dart';

Future<void> main() async {
  // Beacon: proves Dart main started in release builds (shows in logcat).
  // ignore: avoid_print
  print('DART_MAIN_STARTED');
  developer.log('DART_MAIN_STARTED', name: 'app');

  await runZonedGuarded<Future<void>>(() async {
    final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
    FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

    // Failsafe: never keep native splash forever in release builds.
    // If something hangs during bootstrap on some devices/CI builds,
    // we'd rather show the app (even with an error screen) than a dead splash.
    Timer(const Duration(seconds: 8), () {
      // ignore: avoid_print
      print('!!! SPLASH_FAILSAFE_REMOVE !!!');
      FlutterNativeSplash.remove();
    });

    // ignore: avoid_print
    print('!!! MAIN: calling AppBootstrapper.bootstrap()');
    await AppBootstrapper().bootstrap();
    // ignore: avoid_print
    print('!!! MAIN: AppBootstrapper.bootstrap() done');

    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    // Read the initial message BEFORE `runApp` so a pending route is available during Splash.
    try {
      // ignore: avoid_print
      print('!!! MAIN: FirebaseMessaging.getInitialMessage()...');
      final initialMessage = await FirebaseMessaging.instance
          .getInitialMessage()
          .timeout(const Duration(seconds: 3), onTimeout: () => null);
      // ignore: avoid_print
      print('!!! MAIN: FirebaseMessaging.getInitialMessage() done, hasMessage=${initialMessage != null}');

      if (initialMessage != null) {
        final route = MessagingService.routeFromMessage(initialMessage);
        InjectorModule.locator<MessagingService>().setPendingRoute(route);
      }
    } catch (e) {
      // ignore: avoid_print
      print('!!! MAIN: FirebaseMessaging.getInitialMessage() failed: $e');
    }

    FlutterError.onError = (details) {
      recordCrashlyticsError(
        details.exception,
        StackTrace.current,
        details.stack,
        reason: 'FlutterError.onError',
        message: details.exceptionAsString(),
      );
    };

    PlatformDispatcher.instance.onError = (error, stack) {
      recordCrashlyticsError(
        error,
        StackTrace.current,
        stack,
        reason: 'PlatformDispatcher.instance.onError',
        message: error.toString(),
      );
      return true;
    };

    runApp(
      EasyLocalization(
        supportedLocales: LocalizationService.supportedLocales,
        path: translationsFolderPath,
        fallbackLocale: LocalizationService.englishLocale,
        child: const RepositoriesHolder(
          child: GlobalBlocProvider(
            child: MessagingListeners(
              child: AnalyticsListeners(
                child: Application(),
              ),
            ),
          ),
        ),
      ),
    );

    // Remove native splash as soon as the first Flutter frame is scheduled.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FlutterNativeSplash.remove();
    });
  }, (e, st) {
    basicRecordCrashlyticsError(e, st, reason: 'runZonedGuarded');
  });
}
