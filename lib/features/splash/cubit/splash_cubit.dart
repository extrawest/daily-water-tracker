import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'splash_state.dart';

class SplashCubit extends Cubit<SplashState> {
  SplashCubit() : super(const SplashInitial());

  Future<void> initializeApp() async {
    emit(const SplashLoading());

    try {
      // 1) Remote Config checks
      // TODO: implement in sub-task #11 (Firebase Remote Config).
      await Future<void>.delayed(const Duration(milliseconds: 500));

      // 2) Permission checks
      // TODO: implement in sub-task #10 (Firebase Cloud Messaging / notifications permission).

      // 3) User validation checks (Firebase Auth)
      final currentUser = FirebaseAuth.instance.currentUser;

      if (currentUser != null) {
        emit(const SplashNavigateToHome());
      } else {
        emit(const SplashNavigateToLogin());
      }
    } catch (_) {
      emit(const SplashNavigateToLogin());
    }
  }
}



