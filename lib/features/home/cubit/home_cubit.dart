import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_bloc_project_starter/common/services/analytics_service.dart';
import 'package:flutter_bloc_project_starter/common/utils/crashlytics.dart';
import 'package:flutter_bloc_project_starter/common/utils/drink_presets_utils.dart';
import 'package:flutter_bloc_project_starter/firebase/services/firestore_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/reminder_scheduler_service.dart';

import '../../../firebase/models/drink_type.dart';
import '../../../firebase/models/user_model.dart';
import '../../../firebase/models/water_record_model.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit({
    required FirestoreService firestoreService,
    required AnalyticsService analytics,
    required ReminderSchedulerService reminderScheduler,
  })  : _firestoreService = firestoreService,
        _analytics = analytics,
        _reminderScheduler = reminderScheduler,
        super(HomeState.initial()) {
    _anchoredToLiveToday = true;
    _listenDayRecords(state.selectedDate);
    _dayRolloverTimer = Timer.periodic(
      const Duration(minutes: 1),
      (_) => syncAnchoredTodayIfNeeded(),
    );

    _profileSub = _firestoreService.watchUserProfile().listen(
      (profile) {
        if (profile == null) return;
        unawaited(_firestoreService.reconcileAutoDailyGoalIfNeeded(profile));
        emit(
          state.copyWith(
            dailyLimitMl: profile.dailyWaterLimit,
            drinkPresetsMl: normalizeDrinkPresetsMl(profile.drinkPresets),
            errorCode: state.errorCode,
          ),
        );
      },
      onError: (Object error, StackTrace st) {
        recordCrashlyticsError(error, st, st, reason: 'HomeCubit: watchUserProfile error');
        final code = (error is FirebaseException) ? error.code : 'unknown';
        emit(state.copyWith(isLoading: false, errorCode: code));
      },
    );
  }

  final FirestoreService _firestoreService;
  final AnalyticsService _analytics;
  final ReminderSchedulerService _reminderScheduler;
  StreamSubscription<List<WaterRecordModel>>? _recordsSub;
  StreamSubscription<UserModel?>? _profileSub;
  Timer? _dayRolloverTimer;

  bool _deferProgressUpdates = false;
  List<WaterRecordModel>? _pendingRecords;

  /// When true, [selectedDate] should track the calendar "today" across midnight.
  /// Set false when the user opens a past day (arrows or picker); set true when they land on today.
  bool _anchoredToLiveToday = true;

  static DateTime _calendarDay(DateTime d) => DateTime(d.year, d.month, d.day);

  static DateTime get _todayCalendar => _calendarDay(DateTime.now());

  static ({int raw, int effective}) _totalsFromRecords(List<WaterRecordModel> records) {
    var raw = 0;
    var effectiveSum = 0.0;
    for (final r in records) {
      raw += r.volumeMl;
      effectiveSum += r.effectiveHydrationMl;
    }
    return (raw: raw, effective: effectiveSum.round());
  }

  /// Selects a calendar day to load records for. Future days are ignored.
  void selectCalendarDay(DateTime day) {
    final next = _calendarDay(day);
    if (next.isAfter(_todayCalendar)) return;
    if (next == state.selectedDate) return;

    _anchoredToLiveToday = next == _todayCalendar;

    emit(
      state.copyWith(
        selectedDate: next,
        isLoading: true,
        records: const <WaterRecordModel>[],
        totalRawMl: 0,
        totalEffectiveMl: 0,
      ),
    );
    _listenDayRecords(next);
  }

  void goToPreviousCalendarDay() {
    selectCalendarDay(state.selectedDate.subtract(const Duration(days: 1)));
  }

  void goToNextCalendarDay() {
    final next = state.selectedDate.add(const Duration(days: 1));
    if (next.isAfter(_todayCalendar)) return;
    selectCalendarDay(next);
  }

  bool get canGoToNextCalendarDay {
    return state.selectedDate.isBefore(_todayCalendar);
  }

  /// Persists a drink intake; rethrows so UI can distinguish failure from success.
  Future<void> addWaterRecord({
    required int volumeMl,
    required DrinkType drinkType,
  }) async {
    try {
      await _firestoreService.addWaterRecord(volumeMl: volumeMl, drinkType: drinkType);
      unawaited(_reminderScheduler.rescheduleReminders(lastIntakeAnchor: DateTime.now()));
      unawaited(
        _analytics.logDrinkWater(
          volumeMl: volumeMl,
          drinkTypeWire: drinkType.wireName,
        ),
      );
    } catch (e, st) {
      recordCrashlyticsError(e, st, st, reason: 'HomeCubit: addWaterRecord failed');
      rethrow;
    }
  }

  /// Updates one existing intake for [calendarDay], or the currently selected day when omitted.
  Future<void> updateWaterRecord({
    required String recordKey,
    required int volumeMl,
    required DrinkType drinkType,
    required DateTime timestamp,
    DateTime? calendarDay,
  }) async {
    try {
      await _firestoreService.updateDayWaterEntry(
        calendarDay: calendarDay ?? state.selectedDate,
        recordKey: recordKey,
        volumeMl: volumeMl,
        drinkType: drinkType,
        timestamp: timestamp,
      );
      unawaited(
        _analytics.logWaterRecordUpdated(
          volumeMl: volumeMl,
          drinkTypeWire: drinkType.wireName,
        ),
      );
    } catch (e, st) {
      recordCrashlyticsError(e, st, st, reason: 'HomeCubit: updateWaterRecord failed');
      rethrow;
    }
  }

  /// Deletes one intake row for [calendarDay], or the currently selected day when omitted.
  Future<void> deleteWaterRecord(String recordKey, {DateTime? calendarDay}) async {
    try {
      await _firestoreService.deleteDayWaterEntry(
        calendarDay: calendarDay ?? state.selectedDate,
        recordKey: recordKey,
      );
      unawaited(_analytics.logWaterRecordDeleted());
    } catch (e, st) {
      recordCrashlyticsError(e, st, st, reason: 'HomeCubit: deleteWaterRecord failed');
      rethrow;
    }
  }

  /// Advances to the current calendar day when the user follows "today" and the date rolled over
  /// (e.g. app stayed open or cubit outlived midnight). Safe from a timer or app lifecycle.
  void syncAnchoredTodayIfNeeded() {
    if (!_anchoredToLiveToday) return;
    final today = _todayCalendar;
    if (state.selectedDate == today) return;
    selectCalendarDay(today);
  }

  void _listenDayRecords(DateTime day) {
    _recordsSub?.cancel();
    _recordsSub = _firestoreService.watchDayRecords(day).listen(
      (records) {
        final totals = _totalsFromRecords(records);
        if (_deferProgressUpdates) {
          _pendingRecords = records;
          return;
        }
        _emitRecords(records: records, totals: totals);
      },
      onError: (Object error, StackTrace st) {
        recordCrashlyticsError(error, st, st, reason: 'HomeCubit: watchDayRecords error');
        final code = (error is FirebaseException) ? error.code : 'unknown';
        emit(state.copyWith(isLoading: false, errorCode: code));
      },
    );
  }

  void _emitRecords({
    required List<WaterRecordModel> records,
    required ({int raw, int effective}) totals,
  }) {
    emit(
      state.copyWith(
        records: records,
        isLoading: false,
        totalRawMl: totals.raw,
        totalEffectiveMl: totals.effective,
      ),
    );
  }

  /// Prevents progress UI updates while a modal sheet is animating.
  /// When switching from `true` → `false`, emits the latest pending snapshot (if any).
  void deferProgressUpdates(bool defer) {
    if (_deferProgressUpdates == defer) return;
    _deferProgressUpdates = defer;

    if (!defer && _pendingRecords != null) {
      final records = _pendingRecords!;
      _pendingRecords = null;
      final totals = _totalsFromRecords(records);
      _emitRecords(records: records, totals: totals);
    }
  }

  @override
  Future<void> close() async {
    _dayRolloverTimer?.cancel();
    await _recordsSub?.cancel();
    await _profileSub?.cancel();
    return super.close();
  }
}
