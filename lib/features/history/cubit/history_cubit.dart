import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:daily_water_tracker/common/utils/crashlytics.dart';
import 'package:daily_water_tracker/generated/locale_keys.g.dart';
import 'package:daily_water_tracker/features/history/cubit/history_state.dart';
import 'package:daily_water_tracker/firebase/models/hydration_log_entry.dart';
import 'package:daily_water_tracker/firebase/models/user_model.dart';
import 'package:daily_water_tracker/data/repositories/firestore_repository.dart';

class HistoryCubit extends Cubit<HistoryState> {
  HistoryCubit({required FirestoreRepository firestoreRepository})
    : _firestore = firestoreRepository,
      super(const HistoryLoading()) {
    _logSub = _firestore.watchHydrationLog().listen(
      _onLog,
      onError: _onLogError,
    );
    _profileSub = _firestore.watchUserProfile().listen(
      _onProfile,
      onError: _onProfileError,
    );
  }

  final FirestoreRepository _firestore;

  StreamSubscription<List<HydrationLogEntry>>? _logSub;
  StreamSubscription<UserModel?>? _profileSub;

  List<HydrationLogEntry> _entries = const [];
  UserModel? _profile;
  bool _hasLogSnapshot = false;

  void _onLog(List<HydrationLogEntry> list) {
    _entries = list;
    _hasLogSnapshot = true;
    _emit();
  }

  void _onProfile(UserModel? profile) {
    _profile = profile;
    if (_hasLogSnapshot) {
      _emit();
    }
  }

  void _onLogError(Object e, StackTrace st) {
    unawaited(
      recordCrashlyticsError(
        e,
        StackTrace.current,
        st,
        reason: 'HistoryCubit.watchHydrationLog',
      ),
    );
    emit(const HistoryError(LocaleKeys.history_error_load_failed));
  }

  void _onProfileError(Object e, StackTrace st) {
    unawaited(
      recordCrashlyticsError(
        e,
        StackTrace.current,
        st,
        reason: 'HistoryCubit.watchUserProfile',
      ),
    );
  }

  void _emit() {
    final goal = _profile?.dailyGoalMl ?? 0;
    if (_entries.isEmpty) {
      emit(HistoryEmpty(dailyGoalMl: goal));
      return;
    }
    final sections = _groupByCalendarDay(_entries);
    emit(HistoryReady(sections: sections, dailyGoalMl: goal));
  }

  static List<HistoryDaySection> _groupByCalendarDay(
    List<HydrationLogEntry> flat,
  ) {
    final map = <DateTime, List<HydrationLogEntry>>{};
    for (final e in flat) {
      final d = DateTime(
        e.calendarDay.year,
        e.calendarDay.month,
        e.calendarDay.day,
      );
      map.putIfAbsent(d, () => <HydrationLogEntry>[]).add(e);
    }
    final keys = map.keys.toList()..sort((a, b) => b.compareTo(a));
    return [
      for (final k in keys)
        HistoryDaySection(
          calendarDay: k,
          entries: map[k]!.toList()
            ..sort((a, b) => b.record.timestamp.compareTo(a.record.timestamp)),
        ),
    ];
  }

  @override
  Future<void> close() async {
    await _logSub?.cancel();
    await _profileSub?.cancel();
    return super.close();
  }
}
