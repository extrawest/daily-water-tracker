import 'dart:async';
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:daily_water_tracker/generated/locale_keys.g.dart';
import 'package:daily_water_tracker/common/utils/crashlytics.dart';
import 'package:daily_water_tracker/firebase/models/user_model.dart';
import 'package:daily_water_tracker/firebase/services/auth_service.dart';
import 'package:daily_water_tracker/firebase/services/firestore_service.dart';
import 'package:daily_water_tracker/firebase/services/local_notifications_service.dart';
import 'package:daily_water_tracker/firebase/services/messaging_service.dart';
import 'package:daily_water_tracker/firebase/services/reminder_scheduler_service.dart';
import 'package:daily_water_tracker/firebase/services/storage_service.dart';
import 'package:image_picker/image_picker.dart';

import 'account_state.dart';

class AccountCubit extends Cubit<AccountState> {
  AccountCubit({
    required AuthService authService,
    required FirestoreService firestoreService,
    required StorageService storageService,
    required ReminderSchedulerService reminderScheduler,
    required MessagingService messagingService,
    required LocalNotificationsService localNotifications,
    ImagePicker? imagePicker,
  }) : _authService = authService,
       _firestoreService = firestoreService,
       _storageService = storageService,
       _reminderScheduler = reminderScheduler,
       _messagingService = messagingService,
       _localNotifications = localNotifications,
       _imagePicker = imagePicker ?? ImagePicker(),
       super(const AccountState()) {
    _profileSub = _firestoreService.watchUserProfile().listen(
      _onProfile,
      onError: (_) {},
    );
    unawaited(_recomputeNotifications(null));
  }

  final AuthService _authService;
  final FirestoreService _firestoreService;
  final StorageService _storageService;
  final ReminderSchedulerService _reminderScheduler;
  final MessagingService _messagingService;
  final LocalNotificationsService _localNotifications;
  final ImagePicker _imagePicker;

  StreamSubscription<UserModel?>? _profileSub;

  void clearFeedback() {
    if (state.feedback == AccountFeedback.none) return;
    emit(state.copyWith(clearFeedback: true));
  }

  void _onProfile(UserModel? profile) {
    unawaited(_recomputeNotifications(profile));
  }

  Future<void> _recomputeNotifications(UserModel? profile) async {
    final p = profile ?? await _firestoreService.getUserProfile();
    final os = await _localNotifications.areOsNotificationsEnabled();
    final pref = p?.notificationsEnabled ?? true;
    final effective = pref && os;
    emit(
      state.copyWith(
        isNotificationsEnabled: effective,
        isNotificationPermissionBusy: false,
      ),
    );
    unawaited(_messagingService.syncReminderTopicWithPreferences());
  }

  Future<void> refreshOsNotificationSync() async {
    emit(state.copyWith(isNotificationPermissionBusy: true));
    await _recomputeNotifications(null);
  }

  Future<bool> setAppNotificationsEnabled(bool enable) async {
    emit(state.copyWith(isNotificationPermissionBusy: true));

    try {
      if (!enable) {
        await _firestoreService.updateUserProfile(notificationsEnabled: false);
        await _reminderScheduler.cancelAllReminders();
        await _recomputeNotifications(null);
        return false;
      }

      var osGranted = await _localNotifications.areOsNotificationsEnabled();
      if (!osGranted) {
        osGranted = await _localNotifications.requestOsNotificationPermissions();
      }
      if (!osGranted && !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
        final settings = await _messagingService.requestPermission();
        osGranted = settings.authorizationStatus == AuthorizationStatus.authorized ||
            settings.authorizationStatus == AuthorizationStatus.provisional;
        if (osGranted) {
          osGranted = await _localNotifications.areOsNotificationsEnabled();
        }
      }

      if (osGranted) {
        await _firestoreService.updateUserProfile(notificationsEnabled: true);
        await _reminderScheduler.rescheduleReminders();
        await _messagingService.syncReminderTopicWithPreferences();
        await _recomputeNotifications(null);
        return false;
      }

      await _recomputeNotifications(null);
      return true;
    } catch (e, st) {
      await recordCrashlyticsError(
        e,
        StackTrace.current,
        st,
        reason: 'setAppNotificationsEnabled',
      );
      await _recomputeNotifications(null);
      return true;
    }
  }

  Future<void> pickAndUploadPhoto({required ImageSource source}) async {
    emit(state.copyWith(isPhotoBusy: true, clearFeedback: true));
    try {
      final user = _authService.currentUser;
      if (user == null) {
        emit(
          state.copyWith(
            isPhotoBusy: false,
            feedback: AccountFeedback.error,
            feedbackMessageKey: LocaleKeys.account_error_not_authenticated,
          ),
        );
        return;
      }

      final XFile? pickedFile = await _imagePicker.pickImage(
        source: source,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 80,
      );

      if (pickedFile == null) {
        emit(state.copyWith(isPhotoBusy: false));
        return;
      }

      final file = File(pickedFile.path);

      final upload = await _storageService.uploadProfilePhoto(
        uid: user.uid,
        file: file,
      );

      await _firestoreService.updateUserProfile(
        photoId: upload.objectPath,
        photoUrl: upload.downloadUrl,
      );

      emit(
        state.copyWith(
          isPhotoBusy: false,
          feedback: AccountFeedback.success,
          feedbackMessageKey: LocaleKeys.account_success_photo_updated,
        ),
      );
    } catch (e, st) {
      await recordCrashlyticsError(
        e,
        StackTrace.current,
        st,
        reason: 'pickAndUploadPhoto',
      );
      emit(
        state.copyWith(
          isPhotoBusy: false,
          feedback: AccountFeedback.error,
          feedbackMessageKey: LocaleKeys.account_error_photo_upload,
        ),
      );
    }
  }

  Future<void> removePhoto() async {
    emit(state.copyWith(isPhotoBusy: true, clearFeedback: true));
    try {
      final user = _authService.currentUser;
      if (user == null) {
        emit(
          state.copyWith(
            isPhotoBusy: false,
            feedback: AccountFeedback.error,
            feedbackMessageKey: LocaleKeys.account_error_not_authenticated,
          ),
        );
        return;
      }

      const objectPathTemplate = 'users/{uid}/profile_{uid}.jpg';
      final objectPath = objectPathTemplate.replaceAll('{uid}', user.uid);
      await _storageService.removeProfilePhoto(objectPath: objectPath);

      await _firestoreService.updateUserProfile(
        clearPhotoId: true,
        clearPhotoUrl: true,
      );

      emit(
        state.copyWith(
          isPhotoBusy: false,
          feedback: AccountFeedback.success,
          feedbackMessageKey: LocaleKeys.account_success_photo_removed,
        ),
      );
    } catch (e, st) {
      await recordCrashlyticsError(
        e,
        StackTrace.current,
        st,
        reason: 'removePhoto',
      );
      emit(
        state.copyWith(
          isPhotoBusy: false,
          feedback: AccountFeedback.error,
          feedbackMessageKey: LocaleKeys.account_error_photo_remove,
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    await _profileSub?.cancel();
    return super.close();
  }
}
