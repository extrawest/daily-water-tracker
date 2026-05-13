import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_bloc_project_starter/common/utils/crashlytics.dart';
import 'package:flutter_bloc_project_starter/features/statistics/cubit/statistics_state.dart';
import 'package:flutter_bloc_project_starter/features/statistics/models/statistics_presentation.dart';
import 'package:flutter_bloc_project_starter/firebase/models/statistics_week_data.dart';
import 'package:flutter_bloc_project_starter/firebase/services/firestore_service.dart';

class StatisticsCubit extends Cubit<StatisticsState> {
  StatisticsCubit({required FirestoreService firestoreService})
    : _firestore = firestoreService,
      super(const StatisticsLoading()) {
    _subscription = _firestore.watchStatisticsWeekData().listen(
      (weekData) => emit(_loaded(weekData)),
      onError: _onStreamError,
    );
  }

  final FirestoreService _firestore;
  StreamSubscription<dynamic>? _subscription;

  StatisticsLoaded _loaded(StatisticsWeekData weekData) {
    return StatisticsLoaded(
      weekData: weekData,
      intakeBreakdown: buildIntakeBreakdown(weekData),
      weeklyInsights: buildWeeklyInsights(weekData),
    );
  }

  void _onStreamError(Object e, StackTrace st) {
    unawaited(
      recordCrashlyticsError(
        e,
        StackTrace.current,
        st,
        reason: 'StatisticsCubit.watchStatisticsWeekData',
      ),
    );
    emit(
      const StatisticsFailure(
        message: 'Could not load statistics. Pull to try again.',
      ),
    );
  }

  Future<void> refresh() async {
    try {
      final weekData = await _firestore.fetchStatisticsWeekData();
      emit(_loaded(weekData));
    } catch (e, st) {
      await recordCrashlyticsError(
        e,
        StackTrace.current,
        st,
        reason: 'StatisticsCubit.refresh',
      );
      emit(
        const StatisticsFailure(
          message: 'Could not load statistics. Pull to try again.',
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
