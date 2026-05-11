import 'package:equatable/equatable.dart';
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
  const StatisticsLoaded({required this.weekData});

  final StatisticsWeekData weekData;

  @override
  List<Object?> get props => [weekData];
}

final class StatisticsFailure extends StatisticsState {
  const StatisticsFailure({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}
