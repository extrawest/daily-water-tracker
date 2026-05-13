import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_bloc_project_starter/common/utils/crashlytics.dart';
import 'package:flutter_bloc_project_starter/firebase/services/auth_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/firestore_service.dart';

import 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit({
    required AuthService authService,
    required FirestoreService firestoreService,
  }) : _authService = authService,
       _firestoreService = firestoreService,
       super(const LoginInitial());

  final AuthService _authService;
  final FirestoreService _firestoreService;
  static const Duration _postLoginSyncTimeout = Duration(seconds: 3);

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    emit(const LoginLoading());

    try {
      await _authService.signInWithEmailPassword(
        email: email,
        password: password,
      );
      await _firestoreService.syncUserRootFromAuth().timeout(
        _postLoginSyncTimeout,
        onTimeout: () => null,
      );
      emit(const LoginSuccess());
    } on FirebaseAuthException catch (e, st) {
      recordCrashlyticsError(
        e,
        st,
        st,
        reason: 'LoginCubit.signIn: FirebaseAuthException',
      );
      emit(LoginFailure(_mapAuthError(e)));
    } catch (e, st) {
      recordCrashlyticsError(
        e,
        st,
        st,
        reason: 'LoginCubit.signIn: unknown error',
      );
      emit(const LoginFailure('Something went wrong. Please try again.'));
    }
  }

  Future<void> signInWithGoogle() async {
    emit(const LoginLoading());
    try {
      await _authService.signInWithGoogle();
      await _firestoreService.syncUserRootFromAuth().timeout(
        _postLoginSyncTimeout,
        onTimeout: () => null,
      );
      emit(const LoginSuccess());
    } on FirebaseAuthException catch (e, st) {
      if (kDebugMode) {
        // ignore: avoid_print
        print(
          'Google sign-in FirebaseAuthException: code=${e.code} message=${e.message}',
        );
      }
      if (e.code == 'sign-in-cancelled') {
        emit(const LoginInitial());
        return;
      }
      recordCrashlyticsError(
        e,
        st,
        st,
        reason: 'LoginCubit.signInWithGoogle: FirebaseAuthException',
      );
      emit(LoginFailure(_mapAuthError(e)));
    } on PlatformException catch (e, st) {
      if (kDebugMode) {
        // ignore: avoid_print
        print(
          'Google sign-in PlatformException: code=${e.code} message=${e.message}',
        );
      }
      recordCrashlyticsError(
        e,
        st,
        st,
        reason: 'LoginCubit.signInWithGoogle: PlatformException',
      );
      emit(LoginFailure(_mapPlatformError(e)));
    } catch (e, st) {
      if (kDebugMode) {
        // ignore: avoid_print
        print('Google sign-in unknown error: $e');
      }
      recordCrashlyticsError(
        e,
        st,
        st,
        reason: 'LoginCubit.signInWithGoogle: unknown error',
      );
      emit(LoginFailure('Google sign-in failed: $e'));
    }
  }

  Future<void> signInWithFacebook() async {
    emit(const LoginLoading());
    try {
      await _authService.signInWithFacebook();
      await _firestoreService.syncUserRootFromAuth().timeout(
        _postLoginSyncTimeout,
        onTimeout: () => null,
      );
      emit(const LoginSuccess());
    } on FirebaseAuthException catch (e, st) {
      if (kDebugMode) {
        // ignore: avoid_print
        print(
          'Facebook sign-in FirebaseAuthException: code=${e.code} message=${e.message}',
        );
      }
      if (e.code == 'sign-in-cancelled') {
        emit(const LoginInitial());
        return;
      }
      recordCrashlyticsError(
        e,
        st,
        st,
        reason: 'LoginCubit.signInWithFacebook: FirebaseAuthException',
      );
      emit(LoginFailure(_mapAuthError(e)));
    } on PlatformException catch (e, st) {
      if (kDebugMode) {
        // ignore: avoid_print
        print(
          'Facebook sign-in PlatformException: code=${e.code} message=${e.message}',
        );
      }
      recordCrashlyticsError(
        e,
        st,
        st,
        reason: 'LoginCubit.signInWithFacebook: PlatformException',
      );
      emit(LoginFailure('Facebook sign-in failed: ${e.message ?? e.code}'));
    } catch (e, st) {
      if (kDebugMode) {
        // ignore: avoid_print
        print('Facebook sign-in unknown error: $e');
      }
      recordCrashlyticsError(
        e,
        st,
        st,
        reason: 'LoginCubit.signInWithFacebook: unknown error',
      );
      emit(LoginFailure('Facebook sign-in failed: $e'));
    }
  }

  Future<void> signInWithApple() async {
    emit(const LoginLoading());
    try {
      await _authService.signInWithApple();
      await _firestoreService.syncUserRootFromAuth().timeout(
        _postLoginSyncTimeout,
        onTimeout: () => null,
      );
      emit(const LoginSuccess());
    } on FirebaseAuthException catch (e, st) {
      if (kDebugMode) {
        // ignore: avoid_print
        print(
          'Apple sign-in FirebaseAuthException: code=${e.code} message=${e.message}',
        );
      }
      if (e.code == 'sign-in-cancelled') {
        emit(const LoginInitial());
        return;
      }
      recordCrashlyticsError(
        e,
        st,
        st,
        reason: 'LoginCubit.signInWithApple: FirebaseAuthException',
      );
      emit(LoginFailure(_mapAuthError(e)));
    } on PlatformException catch (e, st) {
      if (kDebugMode) {
        // ignore: avoid_print
        print(
          'Apple sign-in PlatformException: code=${e.code} message=${e.message}',
        );
      }
      recordCrashlyticsError(
        e,
        st,
        st,
        reason: 'LoginCubit.signInWithApple: PlatformException',
      );
      emit(LoginFailure('Apple sign-in failed: ${e.message ?? e.code}'));
    } catch (e, st) {
      if (kDebugMode) {
        // ignore: avoid_print
        print('Apple sign-in unknown error: $e');
      }
      recordCrashlyticsError(
        e,
        st,
        st,
        reason: 'LoginCubit.signInWithApple: unknown error',
      );
      emit(LoginFailure('Apple sign-in failed: $e'));
    }
  }

  String _mapAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'sign-in-cancelled':
        return 'Sign-in cancelled.';
      case 'invalid-email':
        return 'Invalid email format.';
      case 'invalid-credential':
      case 'user-not-found':
      case 'wrong-password':
        return 'Invalid email or password.';
      case 'user-disabled':
        return 'Your account is disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Try again later.';
      case 'network-request-failed':
        return 'Network error. Check your connection.';
      case 'account-exists-with-different-credential':
        return 'This email is already used with another sign-in method.';
      case 'missing-google-id-token':
        return 'Google Sign-In misconfigured: missing ID token. Recheck SHA-1/SHA-256 and downloaded config files.';
      case 'facebook-login-failed':
        return 'Facebook sign-in failed. Please try again.';
      case 'missing-apple-identity-token':
        return 'Apple Sign-In misconfigured: missing identity token. Ensure Sign in with Apple capability is enabled and Apple provider is configured in Firebase.';
      case 'apple-sign-in-not-supported':
        return 'Apple Sign-In is only available on iOS.';
      default:
        return e.message ?? 'Authentication failed.';
    }
  }

  String _mapPlatformError(PlatformException e) {
    final message = e.message ?? e.code;

    if (message.contains('ApiException: 10') || message.contains('10:')) {
      return 'Google Sign-In misconfigured (ApiException: 10). Check SHA-1/SHA-256 in Firebase + google-services.json.';
    }

    if (message.toLowerCase().contains('sign_in_failed')) {
      return 'Google sign-in failed. On emulator, ensure Google Play services and a Google account are available.';
    }

    return 'Google sign-in error: $message';
  }
}
