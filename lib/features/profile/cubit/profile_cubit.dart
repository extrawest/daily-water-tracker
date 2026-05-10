import 'dart:async';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_bloc_project_starter/common/utils/crashlytics.dart';
import 'package:flutter_bloc_project_starter/features/profile/models/profile_gender.dart';
import 'package:flutter_bloc_project_starter/firebase/models/user_model.dart';
import 'package:flutter_bloc_project_starter/firebase/services/auth_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/firestore_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/storage_service.dart';
import 'package:image_picker/image_picker.dart';

import 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit({
    required AuthService authService,
    required FirestoreService firestoreService,
    required StorageService storageService,
    ImagePicker? imagePicker,
  }) : _authService = authService,
       _firestoreService = firestoreService,
       _storageService = storageService,
       _imagePicker = imagePicker ?? ImagePicker(),
       super(const ProfileLoading());

  final AuthService _authService;
  final FirestoreService _firestoreService;
  final StorageService _storageService;
  final ImagePicker _imagePicker;

  StreamSubscription<UserModel?>? _profileSub;

  User? get _authUser => _authService.currentUser;

  Future<void> initialize() async {
    await _profileSub?.cancel();
    _profileSub = _firestoreService.watchUserProfile().listen((profile) {
      final authUser = _authUser;
      if (authUser == null || profile == null) return;

      final authPhotoUrl = (authUser.photoURL ?? '').trim();
      final profilePhotoId = (profile.photoId ?? '').trim();
      final profilePhotoUrl = (profile.photoUrl ?? '').trim();
      final hasAnyPhoto = authPhotoUrl.isNotEmpty || profilePhotoUrl.isNotEmpty;
      final hasCustomPhoto = profilePhotoId.isNotEmpty;
      final isEditable = !hasAnyPhoto || hasCustomPhoto;

      final prev = state;
      if (prev is ProfileLoaded) {
        emit(
          prev.copyWith(
            profile: profile,
            isPhotoEditable: isEditable,
            errorMessage: null,
          ),
        );
      } else {
        emit(
          ProfileLoaded(
            profile: profile,
            isPhotoEditable: isEditable,
            isSaving: false,
            isPhotoLoading: false,
          ),
        );
      }
    });
  }

  Future<void> saveProfile({
    required String firstName,
    required String lastName,
    required int? weightKg,
    required bool clearWeightKg,
    required ProfileGender? gender,
  }) async {
    final current = state;
    if (current is! ProfileLoaded) return;
    final user = _authUser;
    if (user == null) return;

    emit(current.copyWith(isSaving: true, errorMessage: null));
    try {
      final fn = firstName.trim();
      final ln = lastName.trim();
      final fullName = [fn, ln].where((s) => s.isNotEmpty).join(' ').trim();

      await _firestoreService.updateUserProfile(
        userName: fullName.isEmpty ? null : fullName,
        firstName: fn.isEmpty ? null : fn,
        lastName: ln.isEmpty ? null : ln,
        weightKg: weightKg,
        clearWeightKg: clearWeightKg,
        gender: gender?.wire,
      );

      emit(current.copyWith(isSaving: false));
    } catch (e, st) {
      await recordCrashlyticsError(
        e,
        StackTrace.current,
        st,
        reason: 'ProfileCubit.saveProfile',
      );
      emit(
        current.copyWith(
          isSaving: false,
          errorMessage: 'Failed to save profile. Please try again.',
        ),
      );
    }
  }

  Future<void> pickAndUploadPhoto() async {
    final current = state;
    if (current is! ProfileLoaded) return;
    final user = _authUser;
    if (user == null) return;

    emit(current.copyWith(isPhotoLoading: true, errorMessage: null));
    try {
      final picked = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 80,
      );
      if (picked == null) {
        emit(current.copyWith(isPhotoLoading: false));
        return;
      }

      final upload = await _storageService.uploadProfilePhoto(
        uid: user.uid,
        file: File(picked.path),
      );
      await _firestoreService.updateUserProfile(
        photoId: upload.objectPath,
        photoUrl: upload.downloadUrl,
      );
      emit(current.copyWith(isPhotoLoading: false));
    } catch (e, st) {
      await recordCrashlyticsError(
        e,
        StackTrace.current,
        st,
        reason: 'ProfileCubit.pickAndUploadPhoto',
      );
      emit(
        current.copyWith(
          isPhotoLoading: false,
          errorMessage: 'Failed to upload photo.',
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
