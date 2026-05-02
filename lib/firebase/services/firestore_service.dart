import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc_project_starter/firebase/models/drink_type.dart';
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

  String? get _uidOrNull => _auth.currentUser?.uid;

  DocumentReference<Map<String, dynamic>>? get _userDocOrNull {
    final uid = _uidOrNull;
    if (uid == null) return null;
    return _usersCollection.doc(uid);
  }

  CollectionReference<Map<String, dynamic>>? get _daysCollectionOrNull => _userDocOrNull?.collection('days');

  Future<void> saveUserProfile(UserModel user) async {
    await _usersCollection.doc(user.id).set(user.toFirestore(), SetOptions(merge: true));
  }

  Future<UserModel?> getUserProfile() async {
    final doc = _userDocOrNull;
    if (doc == null) return null;

    final snapshot = await doc.get();
    if (!snapshot.exists) return null;

    final data = snapshot.data();
    if (data == null) return null;

    return UserModel.fromFirestore(id: snapshot.id, data: data);
  }

  Stream<UserModel?> watchUserProfile() {
    final doc = _userDocOrNull;
    if (doc == null) return Stream<UserModel?>.value(null);

    return doc.snapshots().map((snapshot) {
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
    final doc = _userDocOrNull;
    if (doc == null) return;

    final payload = <String, dynamic>{};

    if (userName != null) payload['user_name'] = userName;
    if (email != null) payload['email'] = email;
    if (dailyWaterLimit != null) payload['daily_water_limit'] = dailyWaterLimit;
    if (photoId != null) payload['photo_id'] = photoId;
    if (clearPhotoId) payload['photo_id'] = FieldValue.delete();

    if (payload.isEmpty) return;
    await doc.set(payload, SetOptions(merge: true));
  }

  /// Persists one intake under the day doc as `<msKey>: { amount, type, coefficient }`.
  Future<void> addWaterRecord({
    required int volumeMl,
    required DrinkType drinkType,
  }) async {
    if (volumeMl <= 0) {
      throw ArgumentError.value(volumeMl, 'volumeMl', 'Value must be > 0');
    }

    final days = _daysCollectionOrNull;
    if (days == null) {
      throw StateError('User must be authenticated.');
    }

    final now = DateTime.now();
    final dayDocId = _dayDocId(now);
    final timeKey = now.millisecondsSinceEpoch.toString();

    final entry = WaterRecordModel.fromInput(
      timestamp: now,
      volumeMl: volumeMl,
      drinkType: drinkType,
    );

    await days.doc(dayDocId).set(
      <String, dynamic>{timeKey: entry.toFirestoreEntryMap()},
      SetOptions(merge: true),
    );
  }

  /// Real-time updates for a single calendar day (local date parts of [day]).
  Stream<List<WaterRecordModel>> watchDayRecords(DateTime day) {
    final days = _daysCollectionOrNull;
    if (days == null) return Stream<List<WaterRecordModel>>.value(const <WaterRecordModel>[]);

    final calendarDay = DateTime(day.year, day.month, day.day);
    final dayDocId = _dayDocId(calendarDay);

    return days.doc(dayDocId).snapshots().map((snapshot) {
      final data = snapshot.data();
      if (data == null || data.isEmpty) return const <WaterRecordModel>[];

      final records = <WaterRecordModel>[];
      data.forEach((key, value) {
        final record = WaterRecordModel.parseDayField(
          key: key,
          value: value,
          calendarDay: calendarDay,
          parseTimeKey: _parseTimeKeyForDay,
        );
        if (record != null) records.add(record);
      });

      records.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return records;
    });
  }

  DateTime? _parseTimeKeyForDay(String key, DateTime calendarDay) {
    final millis = int.tryParse(key);
    if (millis != null) {
      return DateTime.fromMillisecondsSinceEpoch(millis);
    }

    final parts = key.split(':');
    if (parts.length != 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;

    return DateTime(calendarDay.year, calendarDay.month, calendarDay.day, hour, minute);
  }

  String _dayDocId(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}
