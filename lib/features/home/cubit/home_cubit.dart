import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_bloc_project_starter/firebase/services/firestore_service.dart';

import '../../../firebase/models/user_model.dart';
import '../../../firebase/models/water_record_model.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit({
    required FirestoreService firestoreService,
  })  : _firestoreService = firestoreService,
        super(HomeState.initial()) {
    _recordsSub = _firestoreService.getTodayRecords().listen(
      (records) {
        emit(state.copyWith(records: records, isLoading: false, errorCode: null));
      },
      onError: (Object error, StackTrace st) {
        final code = (error is FirebaseException) ? error.code : 'unknown';
        emit(state.copyWith(isLoading: false, errorCode: code));
      },
    );

    _profileSub = _firestoreService.watchUserProfile().listen(
      (profile) {
        if (profile == null) return;
        emit(state.copyWith(dailyLimitMl: profile.dailyWaterLimit, errorCode: state.errorCode));
      },
      onError: (Object error, StackTrace st) {
        final code = (error is FirebaseException) ? error.code : 'unknown';
        emit(state.copyWith(isLoading: false, errorCode: code));
      },
    );
  }

  final FirestoreService _firestoreService;
  StreamSubscription<List<WaterRecordModel>>? _recordsSub;
  StreamSubscription<UserModel?>? _profileSub;

  Future<void> addWaterRecord(int milliliters) async {
    await _firestoreService.addWaterRecord(milliliters);
  }

  @override
  Future<void> close() async {
    await _recordsSub?.cancel();
    await _profileSub?.cancel();
    return super.close();
  }
}

