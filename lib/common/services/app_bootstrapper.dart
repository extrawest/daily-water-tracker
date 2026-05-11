import 'dart:async';

import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc_project_starter/common/di/injector_module.dart';
import 'package:flutter_bloc_project_starter/common/utils/crashlytics.dart';
import 'package:flutter_bloc_project_starter/common/utils/utils.dart';
import 'package:flutter_bloc_project_starter/firebase/services/auth_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/reminder_scheduler_service.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_strategy/url_strategy.dart';

import 'localization_service.dart';
import 'logger.dart';
import 'theme_box.dart';

AppFlavor flutterFlavor = AppFlavor.dev;

class AppBootstrapper {
  Future<void> bootstrap() async {
    flutterFlavor = await AppFlavor.fromAppFlavor();

    // Always initialize with explicit options to avoid relying on platform-specific
    // config file discovery (e.g., google-services.json placement per flavor in CI).
    await Firebase.initializeApp(
      options: flutterFlavor.getFirebaseOptions,
    );

    // AppCheck should not brick the app on startup.
    try {
      await FirebaseAppCheck.instance.activate(
        providerAndroid: kDebugMode ? const AndroidDebugProvider() : const AndroidPlayIntegrityProvider(),
        providerApple: kDebugMode ? const AppleDebugProvider() : const AppleDeviceCheckProvider(),
      );
    } catch (e, st) {
      await basicRecordCrashlyticsError(e, st, reason: 'FirebaseAppCheck.activate failed');
    }

    await InjectorModule.inject();

    await ReminderSchedulerService.ensureTimeZonesInitialized();
    if (InjectorModule.locator<AuthService>().currentUser != null) {
      unawaited(InjectorModule.locator<ReminderSchedulerService>().rescheduleReminders());
    }

    // Android: draw behind status/navigation bars so Flutter scaffold color is continuous
    // (avoids OEM default scrim differing from Material scaffold background on devices).
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
    await LocalizationService().initialize();
    await ThemeBox().initialize();
    await LoggerBootstrapper().setupLogger();

    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitDown,
      DeviceOrientation.portraitUp,
    ]);

    AppBlocObserver().observe();
    setPathUrlStrategy();
  }
}

Future<String?> getApplicationVersion() async {
  final packageInfo = await PackageInfo.fromPlatform();
  return packageInfo.version;
}
