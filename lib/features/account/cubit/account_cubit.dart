import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_bloc_project_starter/common/utils/crashlytics.dart';
import 'package:flutter_bloc_project_starter/firebase/services/auth_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/firestore_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/storage_service.dart';
import 'package:image_picker/image_picker.dart';

import 'account_state.dart';

class AccountCubit extends Cubit<AccountState> {
  final AuthService _authService;
  final FirestoreService _firestoreService;
  final StorageService _storageService;
  final ImagePicker _imagePicker;

  AccountCubit({
    required AuthService authService,
    required FirestoreService firestoreService,
    required StorageService storageService,
    ImagePicker? imagePicker,
  })  : _authService = authService,
        _firestoreService = firestoreService,
        _storageService = storageService,
        _imagePicker = imagePicker ?? ImagePicker(),
        super(const AccountInitial());

  Future<void> pickAndUploadPhoto({required ImageSource source}) async {
    emit(const AccountLoading());
    try {
      final user = _authService.currentUser;
      if (user == null) {
        emit(const AccountError('User not authenticated'));
        return;
      }

      final XFile? pickedFile = await _imagePicker.pickImage(
        source: source,
        maxWidth: 512, // Resize image to reduce size
        maxHeight: 512, // Resize image to reduce size
        imageQuality: 80, // Compress image (0-100)
      );

      if (pickedFile == null) {
        emit(const AccountInitial());
        return;
      }

      final file = File(pickedFile.path);

      // Upload to Firebase Storage
      final upload = await _storageService.uploadProfilePhoto(
        uid: user.uid,
        file: file,
      );

      // Update Firestore user document with the new photo URL
      await _firestoreService.updateUserProfile(
        photoId: upload.objectPath,
        photoUrl: upload.downloadUrl,
      );

      emit(const AccountSuccess('Profile photo updated successfully'));
    } catch (e, st) {
      await recordCrashlyticsError(e, StackTrace.current, st, reason: 'pickAndUploadPhoto');
      emit(const AccountError('Failed to upload photo. Please try again later.'));
    }
  }

  Future<void> removePhoto() async {
    emit(const AccountLoading());
    try {
      final user = _authService.currentUser;
      if (user == null) {
        emit(const AccountError('User not authenticated'));
        return;
      }

      // Remove from Firebase Storage
      const objectPathTemplate = 'users/{uid}/profile_{uid}.jpg';
      final objectPath = objectPathTemplate.replaceAll('{uid}', user.uid);
      await _storageService.removeProfilePhoto(objectPath: objectPath);

      // Update Firestore user document to clear photo URL
      await _firestoreService.updateUserProfile(
        clearPhotoId: true,
        clearPhotoUrl: true,
      );

      emit(const AccountSuccess('Profile photo removed successfully'));
    } catch (e, st) {
      await recordCrashlyticsError(e, StackTrace.current, st, reason: 'removePhoto');
      emit(const AccountError('Failed to remove photo. Please try again later.'));
    }
  }
}
