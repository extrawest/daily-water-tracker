import 'package:equatable/equatable.dart';
import 'package:flutter_bloc_project_starter/firebase/models/week_hydration_summary.dart';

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
  const StatisticsLoaded({required this.summary});

  final WeekHydrationSummary summary;

  @override
  List<Object?> get props => [summary];
}

final class StatisticsFailure extends StatisticsState {
  const StatisticsFailure({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}
