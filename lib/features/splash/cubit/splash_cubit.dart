import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc_project_starter/common/di/injector_module.dart';
import 'package:flutter_bloc_project_starter/firebase/services/auth_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/firestore_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/messaging_service.dart';

import 'splash_state.dart';

class SplashCubit extends Cubit<SplashState> {
  SplashCubit({required FirestoreService firestoreService}) : _firestoreService = firestoreService, super(const SplashInitial());

  final FirestoreService _firestoreService;

  /// Temporary UX delay so the splash -> login Hero transition is noticeable.
  /// Set to `Duration.zero` (or remove) once startup work is heavy enough.
  static const Duration _minSplashDurationIos = Duration(milliseconds: 1500);
  static const Duration _networkOpTimeout = Duration(seconds: 3);

  Future<void> initializeApp() async {
    emit(const SplashLoading());
    final start = DateTime.now();

    try {
      // 1) Remote Config checks
      // TODO: implement in sub-task #11 (Firebase Remote Config).
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        await Future<void>.delayed(const Duration(milliseconds: 500));
      }

      // 2) Permission checks
      // TODO: implement in sub-task #10 (Firebase Cloud Messaging / notifications permission).

      // 3) User validation checks (Firebase Auth)
      final authService = InjectorModule.locator<AuthService>();
      final currentUser = authService.currentUser;
      final messaging = InjectorModule.locator<MessagingService>();
      final pendingRoute = messaging.peekPendingRoute();

      if (currentUser != null) {
        // Materialize `users/{uid}` fields when only sub-collections existed (Firestore “virtual” parent).
        // Never block app start on network/app-check/DNS issues.
        await _firestoreService.syncUserRootFromAuth().timeout(_networkOpTimeout, onTimeout: () => null);
      }

      final elapsed = DateTime.now().difference(start);
      final min = defaultTargetPlatform == TargetPlatform.iOS ? _minSplashDurationIos : Duration.zero;
      final remaining = min - elapsed;
      if (!remaining.isNegative) {
        await Future<void>.delayed(remaining);
      }

      if (currentUser != null) {
        // Only consume the pending route when we can act on it immediately.
        // If signed out, keep it so post-login can forward the user.
        messaging.consumePendingRoute();
        if ((pendingRoute ?? '').trim() == 'account') {
          emit(const SplashNavigateToAccount());
        } else {
          emit(const SplashNavigateToHome());
        }
      } else {
        emit(const SplashNavigateToLogin());
      }
    } catch (_) {
      final elapsed = DateTime.now().difference(start);
      final min = defaultTargetPlatform == TargetPlatform.iOS ? _minSplashDurationIos : Duration.zero;
      final remaining = min - elapsed;
      if (!remaining.isNegative) {
        await Future<void>.delayed(remaining);
      }
      emit(const SplashNavigateToLogin());
    }
  }
}
