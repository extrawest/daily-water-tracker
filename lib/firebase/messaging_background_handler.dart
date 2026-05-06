import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

/// Background push handler (Android).
///
/// Must be a top-level function and annotated as an entry-point.
/// Keep it lightweight: no UI, no navigation.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
  } catch (_) {
    // Best-effort: if Firebase is already initialized, ignore.
  }
}

