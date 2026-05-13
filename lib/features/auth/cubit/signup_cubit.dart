import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_bloc_project_starter/firebase/models/user_model.dart';
import 'package:flutter_bloc_project_starter/common/utils/crashlytics.dart';
import 'package:flutter_bloc_project_starter/firebase/services/auth_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/firestore_service.dart';

import 'signup_state.dart';

class SignUpCubit extends Cubit<SignUpState> {
  final AuthService _authService;
  final FirestoreService _firestoreService;
  static const Duration _postSignUpSyncTimeout = Duration(seconds: 3);

  SignUpCubit({
    required AuthService authService,
    required FirestoreService firestoreService,
  }) : _authService = authService,
       _firestoreService = firestoreService,
       super(const SignUpInitial());

  Future<void> signUp({
    required String email,
    required String password,
  }) async {
    emit(const SignUpLoading());

    try {
      await _authService.signUpWithEmailPassword(
        email: email,
        password: password,
      );
      await _saveDefaultProfile().timeout(
        _postSignUpSyncTimeout,
        onTimeout: () => null,
      );
      emit(const SignUpSuccess());
    } on FirebaseAuthException catch (e, st) {
      recordCrashlyticsError(
        e,
        st,
        st,
        reason: 'SignUpCubit.signUp: FirebaseAuthException',
      );
      emit(SignUpFailure(_mapAuthError(e)));
    } catch (e, st) {
      recordCrashlyticsError(
        e,
        st,
        st,
        reason: 'SignUpCubit.signUp: unknown error',
      );
      emit(const SignUpFailure('Something went wrong. Please try again.'));
    }
  }

  Future<void> signInWithGoogle() async {
    emit(const SignUpLoading());
    try {
      await _authService.signInWithGoogle();
      await _saveDefaultProfile().timeout(
        _postSignUpSyncTimeout,
        onTimeout: () => null,
      );
      emit(const SignUpSuccess());
    } on FirebaseAuthException catch (e, st) {
      if (kDebugMode) {
        // ignore: avoid_print
        print(
          'Google sign-in FirebaseAuthException: code=${e.code} message=${e.message}',
        );
      }
      if (e.code == 'sign-in-cancelled') {
        emit(const SignUpInitial());
        return;
      }
      recordCrashlyticsError(
        e,
        st,
        st,
        reason: 'SignUpCubit.signInWithGoogle: FirebaseAuthException',
      );
      emit(SignUpFailure(_mapAuthError(e)));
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
        reason: 'SignUpCubit.signInWithGoogle: PlatformException',
      );
      emit(SignUpFailure('Google sign-in failed: ${e.message ?? e.code}'));
    } catch (e, st) {
      if (kDebugMode) {
        // ignore: avoid_print
        print('Google sign-in unknown error: $e');
      }
      recordCrashlyticsError(
        e,
        st,
        st,
        reason: 'SignUpCubit.signInWithGoogle: unknown error',
      );
      emit(SignUpFailure('Google sign-in failed: $e'));
    }
  }

  Future<void> signInWithFacebook() async {
    emit(const SignUpLoading());
    try {
      await _authService.signInWithFacebook();
      await _saveDefaultProfile().timeout(
        _postSignUpSyncTimeout,
        onTimeout: () => null,
      );
      emit(const SignUpSuccess());
    } on FirebaseAuthException catch (e, st) {
      if (kDebugMode) {
        // ignore: avoid_print
        print(
          'Facebook sign-in FirebaseAuthException: code=${e.code} message=${e.message}',
        );
      }
      if (e.code == 'sign-in-cancelled') {
        emit(const SignUpInitial());
        return;
      }
      recordCrashlyticsError(
        e,
        st,
        st,
        reason: 'SignUpCubit.signInWithFacebook: FirebaseAuthException',
      );
      emit(SignUpFailure(_mapAuthError(e)));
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
        reason: 'SignUpCubit.signInWithFacebook: PlatformException',
      );
      emit(SignUpFailure('Facebook sign-in failed: ${e.message ?? e.code}'));
    } catch (e, st) {
      if (kDebugMode) {
        // ignore: avoid_print
        print('Facebook sign-in unknown error: $e');
      }
      recordCrashlyticsError(
        e,
        st,
        st,
        reason: 'SignUpCubit.signInWithFacebook: unknown error',
      );
      emit(SignUpFailure('Facebook sign-in failed: $e'));
    }
  }

  Future<void> signInWithApple() async {
    emit(const SignUpLoading());
    try {
      await _authService.signInWithApple();
      await _saveDefaultProfile().timeout(
        _postSignUpSyncTimeout,
        onTimeout: () => null,
      );
      emit(const SignUpSuccess());
    } on FirebaseAuthException catch (e, st) {
      if (kDebugMode) {
        // ignore: avoid_print
        print(
          'Apple sign-in FirebaseAuthException: code=${e.code} message=${e.message}',
        );
      }
      if (e.code == 'sign-in-cancelled') {
        emit(const SignUpInitial());
        return;
      }
      recordCrashlyticsError(
        e,
        st,
        st,
        reason: 'SignUpCubit.signInWithApple: FirebaseAuthException',
      );
      emit(SignUpFailure(_mapAuthError(e)));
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
        reason: 'SignUpCubit.signInWithApple: PlatformException',
      );
      emit(SignUpFailure('Apple sign-in failed: ${e.message ?? e.code}'));
    } catch (e, st) {
      if (kDebugMode) {
        // ignore: avoid_print
        print('Apple sign-in unknown error: $e');
      }
      recordCrashlyticsError(
        e,
        st,
        st,
        reason: 'SignUpCubit.signInWithApple: unknown error',
      );
      emit(SignUpFailure('Apple sign-in failed: $e'));
    }
  }

  String _mapAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'sign-in-cancelled':
        return 'Sign-in cancelled.';
      case 'invalid-email':
        return 'Invalid email format.';
      case 'email-already-in-use':
        return 'This email is already in use.';
      case 'weak-password':
        return 'Password is too weak.';
      case 'operation-not-allowed':
        return 'Email/password sign up is not enabled.';
      case 'network-request-failed':
        return 'Network error. Check your connection.';
      case 'too-many-requests':
        return 'Too many attempts. Try again later.';
      case 'missing-google-id-token':
        return 'Google Sign-In misconfigured: missing ID token. Recheck SHA-1/SHA-256 and downloaded config files.';
      case 'facebook-login-failed':
        return 'Facebook sign-in failed. Please try again.';
      case 'missing-apple-identity-token':
        return 'Apple Sign-In misconfigured: missing identity token. Ensure Sign in with Apple capability is enabled and Apple provider is configured in Firebase.';
      case 'apple-sign-in-not-supported':
        return 'Apple Sign-In is only available on iOS.';
      default:
        return e.message ?? 'Sign up failed.';
    }
  }

  Future<void> _saveDefaultProfile() async {
    final authUser = _authService.currentUser;
    if (authUser == null) return;

    final email = (authUser.email ?? '').trim();
    final fallbackName = _nameFromEmail(email);
    final photoUrl = (authUser.photoURL ?? '').trim().isNotEmpty
        ? authUser.photoURL!.trim()
        : null;

    final profile = UserModel(
      id: authUser.uid,
      userName: (authUser.displayName ?? '').trim().isNotEmpty
          ? authUser.displayName!.trim()
          : fallbackName,
      email: email,
      photoUrl: photoUrl,
      dailyGoalMl: 3000,
    );

    await _firestoreService.saveUserProfile(profile);
  }

  String _nameFromEmail(String email) {
    if (email.isEmpty) return 'User';
    final at = email.indexOf('@');
    if (at <= 0) return email;
    return email.substring(0, at);
  }
}
