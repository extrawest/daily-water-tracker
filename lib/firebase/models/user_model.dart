class UserModel {
  const UserModel({
    required this.id,
    required this.userName,
    required this.email,
    required this.dailyWaterLimit,
    this.photoId,
  });

  final String id;
  final String userName;
  final String email;
  final String? photoId;
  final int dailyWaterLimit;

  Map<String, dynamic> toFirestore() {
    return <String, dynamic>{
      'user_name': userName,
      'email': email,
      'photo_id': photoId,
      'daily_water_limit': dailyWaterLimit,
    };
  }

  UserModel copyWith({
    String? id,
    String? userName,
    String? email,
    String? photoId,
    int? dailyWaterLimit,
  }) {
    return UserModel(
      id: id ?? this.id,
      userName: userName ?? this.userName,
      email: email ?? this.email,
      photoId: photoId ?? this.photoId,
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
      photoId: data['photo_id'] as String?,
      dailyWaterLimit: (data['daily_water_limit'] as int?) ?? 3000,
    );
  }
}

