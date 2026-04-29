import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc_project_starter/firebase/models/user_model.dart';
import 'package:flutter_bloc_project_starter/firebase/models/water_record_model.dart';

class FirestoreService {
  FirestoreService({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>> get _usersCollection => _firestore.collection('users');

  String get _uid {
    final user = _auth.currentUser;
    if (user == null) throw StateError('User must be authenticated.');
    return user.uid;
  }

  DocumentReference<Map<String, dynamic>> get _userDoc => _usersCollection.doc(_uid);

  CollectionReference<Map<String, dynamic>> get _daysCollection => _userDoc.collection('days');

  Future<void> saveUserProfile(UserModel user) async {
    await _usersCollection.doc(user.id).set(user.toFirestore(), SetOptions(merge: true));
  }

  Future<UserModel?> getUserProfile() async {
    final snapshot = await _userDoc.get();
    if (!snapshot.exists) return null;

    final data = snapshot.data();
    if (data == null) return null;

    return UserModel.fromFirestore(id: snapshot.id, data: data);
  }

  Stream<UserModel?> watchUserProfile() {
    return _userDoc.snapshots().map((snapshot) {
      final data = snapshot.data();
      if (!snapshot.exists || data == null) return null;
      return UserModel.fromFirestore(id: snapshot.id, data: data);
    });
  }

  Future<void> updateUserProfile({
    String? userName,
    String? email,
    String? photoId,
    bool clearPhotoId = false,
    int? dailyWaterLimit,
  }) async {
    final payload = <String, dynamic>{};

    if (userName != null) payload['user_name'] = userName;
    if (email != null) payload['email'] = email;
    if (dailyWaterLimit != null) payload['daily_water_limit'] = dailyWaterLimit;
    if (photoId != null) payload['photo_id'] = photoId;
    if (clearPhotoId) payload['photo_id'] = FieldValue.delete();

    if (payload.isEmpty) return;
    await _userDoc.set(payload, SetOptions(merge: true));
  }

  Future<void> addWaterRecord(int milliliters) async {
    if (milliliters <= 0) {
      throw ArgumentError.value(milliliters, 'milliliters', 'Value must be > 0');
    }

    final now = DateTime.now();
    final dayDocId = _dayDocId(now);
    final timeKey = now.millisecondsSinceEpoch.toString();

    await _daysCollection.doc(dayDocId).set(
      <String, dynamic>{timeKey: milliliters},
      SetOptions(merge: true),
    );
  }

  Stream<List<WaterRecordModel>> getTodayRecords() {
    final now = DateTime.now();
    final dayDocId = _dayDocId(now);

    return _daysCollection.doc(dayDocId).snapshots().map((snapshot) {
      final data = snapshot.data();
      if (data == null || data.isEmpty) return const <WaterRecordModel>[];

      final records = <WaterRecordModel>[];
      data.forEach((key, value) {
        if (value is! int) return;
        final timestamp = _parseTimeKeyForToday(key, now);
        if (timestamp == null) return;
        records.add(WaterRecordModel(timestamp: timestamp, milliliters: value));
      });

      records.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return records;
    });
  }

  DateTime? _parseTimeKeyForToday(String key, DateTime today) {
    final millis = int.tryParse(key);
    if (millis != null) {
      return DateTime.fromMillisecondsSinceEpoch(millis);
    }

    final parts = key.split(':');
    if (parts.length != 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;

    return DateTime(today.year, today.month, today.day, hour, minute);
  }

  String _dayDocId(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}

