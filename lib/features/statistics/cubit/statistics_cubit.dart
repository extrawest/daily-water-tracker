import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_bloc_project_starter/common/utils/crashlytics.dart';
import 'package:flutter_bloc_project_starter/features/statistics/cubit/statistics_state.dart';
import 'package:flutter_bloc_project_starter/firebase/services/firestore_service.dart';

class StatisticsCubit extends Cubit<StatisticsState> {
  StatisticsCubit({required FirestoreService firestoreService})
      : _firestore = firestoreService,
        super(const StatisticsInitial());

  final FirestoreService _firestore;

  Future<void> load() async {
    emit(const StatisticsLoading());
    try {
      final summary = await _firestore.fetchWeekHydrationSummary();
      emit(StatisticsLoaded(summary: summary));
    } catch (e, st) {
      await recordCrashlyticsError(e, StackTrace.current, st, reason: 'StatisticsCubit.load');
      emit(const StatisticsFailure(message: 'Could not load statistics. Pull to try again.'));
    }
  }
}
