import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_bloc_project_starter/firebase/services/auth_service.dart';

import 'signup_state.dart';

class SignUpCubit extends Cubit<SignUpState> {
  final AuthService _authService;

  SignUpCubit({required AuthService authService})
      : _authService = authService,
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
      emit(const SignUpSuccess());
    } on FirebaseAuthException catch (e) {
      emit(SignUpFailure(_mapAuthError(e)));
    } catch (_) {
      emit(const SignUpFailure('Something went wrong. Please try again.'));
    }
  }

  String _mapAuthError(FirebaseAuthException e) {
    switch (e.code) {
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
      default:
        return e.message ?? 'Sign up failed.';
    }
  }
}

