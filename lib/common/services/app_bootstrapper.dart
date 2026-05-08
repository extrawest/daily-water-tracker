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
  static const Duration _firebaseInitTimeout = Duration(seconds: 5);
  static const Duration _appCheckTimeout = Duration(seconds: 3);
  static const Duration _genericInitTimeout = Duration(seconds: 5);

  static void _bootLog(String message) {
    // Visible in release `adb logcat` as `I/flutter`.
    // ignore: avoid_print
    print('!!! BOOTSTRAP: $message');
  }

  Future<void> bootstrap() async {
    _bootLog('start');
    flutterFlavor = await AppFlavor.fromAppFlavor();
    _bootLog('flavor=$flutterFlavor');

    // Always initialize with explicit options to avoid relying on platform-specific
    // config file discovery (e.g., google-services.json placement per flavor in CI).
    try {
      _bootLog('Firebase.initializeApp...');
      await Firebase.initializeApp(
        options: flutterFlavor.getFirebaseOptions,
      ).timeout(_firebaseInitTimeout);
      _bootLog('Firebase.initializeApp done');
    } catch (e, st) {
      // Do not block app startup forever. We will surface the error in Crashlytics.
      // Some OEM devices / Play services issues can hang init in release builds.
      _bootLog('Firebase.initializeApp failed/timeout: $e');
      await basicRecordCrashlyticsError(e, st, reason: 'Firebase.initializeApp timeout/failure');
    }

    if (!kIsWeb) {
      try {
        _bootLog('FirebaseAppCheck.activate...');
        await FirebaseAppCheck.instance.activate(
          providerAndroid: kDebugMode ? const AndroidDebugProvider() : const AndroidPlayIntegrityProvider(),
          providerApple: kDebugMode ? const AppleDebugProvider() : const AppleDeviceCheckProvider(),
        ).timeout(_appCheckTimeout);
        _bootLog('FirebaseAppCheck.activate done');
      } catch (e, st) {
        // AppCheck shouldn't brick the app; keep running with best-effort protection.
        _bootLog('FirebaseAppCheck.activate failed/timeout: $e');
        await basicRecordCrashlyticsError(e, st, reason: 'FirebaseAppCheck.activate timeout/failure');
      }
    }

    try {
      _bootLog('InjectorModule.inject...');
      await InjectorModule.inject().timeout(_genericInitTimeout);
      _bootLog('InjectorModule.inject done');
    } catch (e, st) {
      _bootLog('InjectorModule.inject failed/timeout: $e');
      await basicRecordCrashlyticsError(e, st, reason: 'InjectorModule.inject timeout/failure');
    }

    try {
      _bootLog('LocalizationService.initialize...');
      await LocalizationService().initialize().timeout(_genericInitTimeout);
      _bootLog('LocalizationService.initialize done');
    } catch (e, st) {
      _bootLog('LocalizationService.initialize failed/timeout: $e');
      await basicRecordCrashlyticsError(e, st, reason: 'LocalizationService.initialize timeout/failure');
    }

    try {
      _bootLog('ThemeBox.initialize...');
      await ThemeBox().initialize().timeout(_genericInitTimeout);
      _bootLog('ThemeBox.initialize done');
    } catch (e, st) {
      _bootLog('ThemeBox.initialize failed/timeout: $e');
      await basicRecordCrashlyticsError(e, st, reason: 'ThemeBox.initialize timeout/failure');
    }

    try {
      _bootLog('LoggerBootstrapper.setupLogger...');
      await LoggerBootstrapper().setupLogger().timeout(_genericInitTimeout);
      _bootLog('LoggerBootstrapper.setupLogger done');
    } catch (e, st) {
      _bootLog('LoggerBootstrapper.setupLogger failed/timeout: $e');
      await basicRecordCrashlyticsError(e, st, reason: 'LoggerBootstrapper.setupLogger timeout/failure');
    }

    try {
      _bootLog('SystemChrome.setPreferredOrientations...');
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitDown,
        DeviceOrientation.portraitUp,
      ]).timeout(_genericInitTimeout);
      _bootLog('SystemChrome.setPreferredOrientations done');
    } catch (e, st) {
      _bootLog('SystemChrome.setPreferredOrientations failed/timeout: $e');
      await basicRecordCrashlyticsError(e, st, reason: 'SystemChrome.setPreferredOrientations timeout/failure');
    }

    AppBlocObserver().observe();
    setPathUrlStrategy();
    _bootLog('done');
  }
}

Future<String?> getApplicationVersion() async {
  final packageInfo = await PackageInfo.fromPlatform();
  return packageInfo.version;
}
