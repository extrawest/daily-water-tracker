import 'package:equatable/equatable.dart';
import 'package:flutter_bloc_project_starter/features/statistics/models/statistics_presentation.dart';
import 'package:flutter_bloc_project_starter/firebase/models/statistics_week_data.dart';

sealed class StatisticsState extends Equatable {
  const StatisticsState();

  @override
  List<Object?> get props => [];
}

final class StatisticsInitial extends StatisticsState {
  const StatisticsInitial();
}

final class StatisticsLoading extends StatisticsState {
  const StatisticsLoading();
}

final class StatisticsLoaded extends StatisticsState {
  const StatisticsLoaded({
    required this.weekData,
    required this.intakeBreakdown,
    required this.weeklyInsights,
  });

  final StatisticsWeekData weekData;

  /// Last-7-days drink mix (effective hydration shares), derived in [StatisticsCubit].
  final List<IntakeBreakdownRowVm> intakeBreakdown;

  /// Best intake weekday + current goal streak, derived in [StatisticsCubit].
  final WeeklyInsightsVm weeklyInsights;

  @override
  List<Object?> get props => [weekData, intakeBreakdown, weeklyInsights];
}

final class StatisticsFailure extends StatisticsState {
  const StatisticsFailure({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}
