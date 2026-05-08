import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_strategy/url_strategy.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_app_check/firebase_app_check.dart';

import '../di/injector_module.dart';
import '../utils/crashlytics.dart';
import '../utils/utils.dart';
import 'localization_service.dart';
import 'logger.dart';
import 'theme_box.dart';

AppFlavor flutterFlavor = AppFlavor.dev;

class AppBootstrapper {
  static const Duration _firebaseInitTimeout = Duration(seconds: 12);
  static const Duration _appCheckTimeout = Duration(seconds: 8);

  Future<void> bootstrap() async {
    flutterFlavor = await AppFlavor.fromAppFlavor();

    // Always initialize with explicit options to avoid relying on platform-specific
    // config file discovery (e.g., google-services.json placement per flavor in CI).
    try {
      await Firebase.initializeApp(
        options: flutterFlavor.getFirebaseOptions,
      ).timeout(_firebaseInitTimeout);
    } catch (e, st) {
      // Do not block app startup forever. We will surface the error in Crashlytics.
      // Some OEM devices / Play services issues can hang init in release builds.
      await basicRecordCrashlyticsError(e, st, reason: 'Firebase.initializeApp timeout/failure');
    }

    if (!kIsWeb) {
      try {
        await FirebaseAppCheck.instance.activate(
          providerAndroid: kDebugMode ? const AndroidDebugProvider() : const AndroidPlayIntegrityProvider(),
          providerApple: kDebugMode ? const AppleDebugProvider() : const AppleDeviceCheckProvider(),
        ).timeout(_appCheckTimeout);
      } catch (e, st) {
        // AppCheck shouldn't brick the app; keep running with best-effort protection.
        await basicRecordCrashlyticsError(e, st, reason: 'FirebaseAppCheck.activate timeout/failure');
      }
    }

    await InjectorModule.inject();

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
