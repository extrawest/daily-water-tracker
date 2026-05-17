import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';

class UploadProfilePhotoResult {
  final String objectPath;
  final String downloadUrl;

  const UploadProfilePhotoResult({
    required this.objectPath,
    required this.downloadUrl,
  });
}

class StorageService {
  final FirebaseStorage _storage;

  StorageService({required FirebaseStorage storage}) : _storage = storage;

  /// Uploads a profile photo to Firebase Storage.
  ///
  /// Returns:
  /// - [objectPath]: Storage object path to persist in Firestore as `photo_id`
  /// - [downloadUrl]: HTTPS URL to render the avatar
  Future<UploadProfilePhotoResult> uploadProfilePhoto({
    required String uid,
    required File file,
  }) async {
    final fileName = 'profile_$uid.jpg';
    final objectPath = 'users/$uid/$fileName';
    final ref = _storage.ref().child(objectPath);
    
    // Upload file
    final uploadTask = await ref.putFile(
      file,
      SettableMetadata(contentType: 'image/jpeg'),
    );
    
    final downloadUrl = await uploadTask.ref.getDownloadURL();
    return UploadProfilePhotoResult(
      objectPath: objectPath,
      downloadUrl: downloadUrl,
    );
  }

  /// Deletes all objects under `users/{uid}/` (profile photo, etc.).
  Future<void> deleteUserStorage({required String uid}) async {
    await _deleteReferenceTree(_storage.ref().child('users/$uid'));
  }

  Future<void> _deleteReferenceTree(Reference ref) async {
    try {
      final list = await ref.listAll();
      await Future.wait<void>([
        for (final item in list.items) _deleteItemBestEffort(item),
        for (final prefix in list.prefixes) _deleteReferenceTree(prefix),
      ]);
    } on FirebaseException catch (e) {
      if (e.code == 'object-not-found') return;
      rethrow;
    }
  }

  Future<void> _deleteItemBestEffort(Reference item) async {
    try {
      await item.delete();
    } on FirebaseException catch (e) {
      if (e.code == 'object-not-found') return;
      rethrow;
    }
  }

  /// Removes the profile photo from Firebase Storage.
  Future<void> removeProfilePhoto({required String objectPath}) async {
    final ref = _storage.ref().child(objectPath);
    
    try {
      await ref.delete();
    } on FirebaseException catch (e) {
      if (e.code == 'object-not-found') {
        // Ignored, file already deleted or never existed
        return;
      }
      rethrow;
    }
  }
}
