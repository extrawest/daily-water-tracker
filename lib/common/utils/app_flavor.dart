import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc_project_starter/firebase_options.dart' as generated_options;

const _flavorKey = 'FLAVOR';

enum AppFlavor {
  dev,
  prod;

  bool get isDev => this == AppFlavor.dev;
  bool get isProd => this == AppFlavor.prod;

  static Future<AppFlavor> fromAppFlavor() async {
    const flavor = kIsWeb ? String.fromEnvironment(_flavorKey) : appFlavor;
    return _fromString(flavor);
  }

  static AppFlavor _fromString(String? flavor) {
    switch (flavor) {
      case 'dev':
        return AppFlavor.dev;
      case 'prod':
        return AppFlavor.prod;
      default:
        // Default to dev to keep local runs convenient.
        // In CI/release you should always provide the proper flavor explicitly.
        return AppFlavor.dev;
    }
  }

  FirebaseOptions get getFirebaseOptions {
    // For now we reuse the single Firebase project configured via FlutterFire CLI.
    // If you later decide to have separate Firebase projects per flavor,
    // wire dev/prod options here.
    return generated_options.DefaultFirebaseOptions.currentPlatform;
  }
}
