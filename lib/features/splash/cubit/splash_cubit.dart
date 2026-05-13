import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc_project_starter/common/di/injector_module.dart';
import 'package:flutter_bloc_project_starter/firebase/services/auth_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/firestore_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/messaging_service.dart';

import 'splash_state.dart';

class SplashCubit extends Cubit<SplashState> {
  SplashCubit({required FirestoreService firestoreService})
    : _firestoreService = firestoreService,
      super(const SplashInitial());

  final FirestoreService _firestoreService;

  static const Duration _minSplashDurationIos = Duration(milliseconds: 1500);
  static const Duration _networkOpTimeout = Duration(seconds: 3);

  Future<void> initializeApp() async {
    emit(const SplashLoading());
    final start = DateTime.now();

    try {
      // TODO: Remote Config (#11), FCM permission (#10).
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        await Future<void>.delayed(const Duration(milliseconds: 500));
      }

      final authService = InjectorModule.locator<AuthService>();
      final currentUser = authService.currentUser;
      final messaging = InjectorModule.locator<MessagingService>();
      final pendingRoute = messaging.peekPendingRoute();

      if (currentUser != null) {
        await _firestoreService.syncUserRootFromAuth().timeout(
          _networkOpTimeout,
          onTimeout: () => null,
        );
      }

      final elapsed = DateTime.now().difference(start);
      final min = defaultTargetPlatform == TargetPlatform.iOS
          ? _minSplashDurationIos
          : Duration.zero;
      final remaining = min - elapsed;
      if (!remaining.isNegative) {
        await Future<void>.delayed(remaining);
      }

      if (currentUser != null) {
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
      final min = defaultTargetPlatform == TargetPlatform.iOS
          ? _minSplashDurationIos
          : Duration.zero;
      final remaining = min - elapsed;
      if (!remaining.isNegative) {
        await Future<void>.delayed(remaining);
      }
      emit(const SplashNavigateToLogin());
    }
  }
}
