import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc_project_starter/firebase/services/auth_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/firestore_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/messaging_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/reminder_scheduler_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/storage_service.dart';

/// Permanently removes the signed-in user's cloud data and Firebase Auth account.
class UserAccountDeletionService {
  UserAccountDeletionService({
    required AuthService authService,
    required FirestoreService firestoreService,
    required StorageService storageService,
    required MessagingService messagingService,
    required ReminderSchedulerService reminderScheduler,
  }) : _authService = authService,
       _firestoreService = firestoreService,
       _storageService = storageService,
       _messagingService = messagingService,
       _reminderScheduler = reminderScheduler;

  final AuthService _authService;
  final FirestoreService _firestoreService;
  final StorageService _storageService;
  final MessagingService _messagingService;
  final ReminderSchedulerService _reminderScheduler;

  Future<void> deleteCurrentUserAccount() async {
    final user = _authService.currentUser;
    if (user == null) {
      throw const UserAccountDeletionException(
        'You are not signed in.',
        code: UserAccountDeletionException.notSignedIn,
      );
    }

    final uid = user.uid;

    await _reminderScheduler.cancelAllReminders();
    await _messagingService.teardownPushForSignedOutUser();

    await _firestoreService.deleteUserAccountData(uid: uid);
    await _storageService.deleteUserStorage(uid: uid);

    try {
      await _authService.deleteCurrentUser();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        throw const UserAccountDeletionException(
          'For security, sign in again and retry deleting your account.',
          code: UserAccountDeletionException.requiresRecentLogin,
        );
      }
      rethrow;
    }

    await _authService.signOut();
  }
}

class UserAccountDeletionException implements Exception {
  const UserAccountDeletionException(this.message, {this.code});

  final String message;
  final String? code;

  static const notSignedIn = 'not-signed-in';
  static const requiresRecentLogin = 'requires-recent-login';

  @override
  String toString() => message;
}
