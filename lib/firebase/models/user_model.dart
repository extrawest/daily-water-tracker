import 'package:cloud_firestore/cloud_firestore.dart';

/// User root document: `users/{uid}` (sub-collection [days] hangs here).
///
/// Firestore fields: `user_name`, `email`, `daily_water_limit`,
/// `photo_id` (Storage object id), `photo_url` (optional HTTPS avatar, e.g. OAuth),
/// `fcm_token`, `last_login` ([Timestamp]).
class UserModel {
  const UserModel({
    required this.id,
    required this.userName,
    required this.email,
    required this.dailyWaterLimit,
    this.firstName,
    this.lastName,
    this.weightKg,
    this.gender,
    this.photoId,
    this.photoUrl,
    this.fcmToken,
    this.lastLogin,
  });

  final String id;
  final String userName;
  final String email;

  /// Optional split name fields (for profile editing UI).
  final String? firstName;
  final String? lastName;

  /// Optional physical params.
  final int? weightKg;

  /// `male` | `female` | `other`
  final String? gender;

  /// Storage path / object id after Firebase Storage upload (see training schema).
  final String? photoId;

  /// Optional profile image URL (e.g. Google/Facebook `photoURL`) until replaced by Storage.
  final String? photoUrl;

  /// FCM device token; set when Cloud Messaging is integrated.
  final String? fcmToken;

  /// Last successful auth/session sync from server [Timestamp].
  final DateTime? lastLogin;

  final int dailyWaterLimit;

  Map<String, dynamic> toFirestore() {
    return <String, dynamic>{
      'user_name': userName,
      'email': email,
      'daily_water_limit': dailyWaterLimit,
      if (firstName != null) 'first_name': firstName,
      if (lastName != null) 'last_name': lastName,
      if (weightKg != null) 'weight_kg': weightKg,
      if (gender != null) 'gender': gender,
      if (photoId != null) 'photo_id': photoId,
      if (photoUrl != null) 'photo_url': photoUrl,
      if (fcmToken != null) 'fcm_token': fcmToken,
    };
  }

  UserModel copyWith({
    String? id,
    String? userName,
    String? email,
    String? firstName,
    String? lastName,
    int? weightKg,
    String? gender,
    String? photoId,
    String? photoUrl,
    String? fcmToken,
    DateTime? lastLogin,
    int? dailyWaterLimit,
  }) {
    return UserModel(
      id: id ?? this.id,
      userName: userName ?? this.userName,
      email: email ?? this.email,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      weightKg: weightKg ?? this.weightKg,
      gender: gender ?? this.gender,
      photoId: photoId ?? this.photoId,
      photoUrl: photoUrl ?? this.photoUrl,
      fcmToken: fcmToken ?? this.fcmToken,
      lastLogin: lastLogin ?? this.lastLogin,
      dailyWaterLimit: dailyWaterLimit ?? this.dailyWaterLimit,
    );
  }

  factory UserModel.fromFirestore({
    required String id,
    required Map<String, dynamic> data,
  }) {
    return UserModel(
      id: id,
      userName: (data['user_name'] as String?)?.trim().isNotEmpty == true ? data['user_name'] as String : 'User',
      email: (data['email'] as String?) ?? '',
      firstName: (data['first_name'] as String?)?.trim().isNotEmpty == true ? (data['first_name'] as String).trim() : null,
      lastName: (data['last_name'] as String?)?.trim().isNotEmpty == true ? (data['last_name'] as String).trim() : null,
      weightKg: data['weight_kg'] as int?,
      gender: (data['gender'] as String?)?.trim().isNotEmpty == true ? (data['gender'] as String).trim() : null,
      photoId: data['photo_id'] as String?,
      photoUrl: data['photo_url'] as String?,
      fcmToken: data['fcm_token'] as String?,
      lastLogin: _readDateTime(data['last_login']),
      dailyWaterLimit: (data['daily_water_limit'] as int?) ?? 3000,
    );
  }

  static DateTime? _readDateTime(Object? value) {
    if (value is Timestamp) return value.toDate();
    return null;
  }
}
