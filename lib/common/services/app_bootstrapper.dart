// import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_strategy/url_strategy.dart';

// import '../../firebase_options.dart';
import '../di/injector_module.dart';
import '../utils/utils.dart';
import 'localization_service.dart';
import 'logger.dart';
import 'theme_box.dart';

AppFlavor flutterFlavor = AppFlavor.dev;

class AppBootstrapper {
  Future<void> bootstrap() async {
    flutterFlavor = await AppFlavor.fromAppFlavor();

    await InjectorModule.inject();
    // Allow running the app before Firebase is fully configured.
    // (Useful for early UI work and emulator smoke-runs.)
    try {
      // On mobile platforms rely on the native config files:
      // - Android: `google-services.json` (supports flavors via `android/app/src/<flavor>/`)
      // - iOS: `GoogleService-Info.plist`
      //
      // Web still requires explicit options.
      if (kIsWeb) {
        await Firebase.initializeApp(options: flutterFlavor.getFirebaseOptions);
      } else {
        await Firebase.initializeApp();
      }

      // Firebase App Check (debug providers for emulator/simulator).
      if (!kIsWeb) {
        await FirebaseAppCheck.instance.activate(
          androidProvider: kDebugMode ? AndroidProvider.debug : AndroidProvider.playIntegrity,
          appleProvider: kDebugMode ? AppleProvider.debug : AppleProvider.deviceCheck,
        );
      }
    } catch (e, st) {
      if (kDebugMode) {
        // ignore: avoid_print
        print('Firebase initialization skipped (debug): $e\n$st');
      } else {
        rethrow;
      }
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
