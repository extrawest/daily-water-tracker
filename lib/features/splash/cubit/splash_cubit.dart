import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_bloc_project_starter/common/di/injector_module.dart';
import 'package:flutter_bloc_project_starter/firebase/services/auth_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/firestore_service.dart';

import 'splash_state.dart';

class SplashCubit extends Cubit<SplashState> {
  SplashCubit({required FirestoreService firestoreService}) : _firestoreService = firestoreService, super(const SplashInitial());

  final FirestoreService _firestoreService;

  /// Temporary UX delay so the splash -> login Hero transition is noticeable.
  /// Set to `Duration.zero` (or remove) once startup work is heavy enough.
  static const Duration _minSplashDuration = Duration(milliseconds: 1500);

  Future<void> initializeApp() async {
    emit(const SplashLoading());
    final start = DateTime.now();

    try {
      // 1) Remote Config checks
      // TODO: implement in sub-task #11 (Firebase Remote Config).
      await Future<void>.delayed(const Duration(milliseconds: 500));

      // 2) Permission checks
      // TODO: implement in sub-task #10 (Firebase Cloud Messaging / notifications permission).

      // 3) User validation checks (Firebase Auth)
      final authService = InjectorModule.locator<AuthService>();
      final currentUser = authService.currentUser;

      if (currentUser != null) {
        // Materialize `users/{uid}` fields when only sub-collections existed (Firestore “virtual” parent).
        await _firestoreService.syncUserRootFromAuth();
      }

      final elapsed = DateTime.now().difference(start);
      final remaining = _minSplashDuration - elapsed;
      if (!remaining.isNegative) {
        await Future<void>.delayed(remaining);
      }

      if (currentUser != null) {
        emit(const SplashNavigateToHome());
      } else {
        emit(const SplashNavigateToLogin());
      }
    } catch (_) {
      final elapsed = DateTime.now().difference(start);
      final remaining = _minSplashDuration - elapsed;
      if (!remaining.isNegative) {
        await Future<void>.delayed(remaining);
      }
      emit(const SplashNavigateToLogin());
    }
  }
}
