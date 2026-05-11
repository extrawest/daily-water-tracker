import 'package:equatable/equatable.dart';

/// Result of aggregating day documents for a fixed calendar window (e.g. last 7 days).
class WeekHydrationSummary extends Equatable {
  const WeekHydrationSummary({
    required this.weeklyAverageMl,
    required this.goalsMetDays,
    required this.periodDays,
    required this.dailyGoalMl,
  });

  /// Mean effective hydration per day over [periodDays] (rounded).
  final int weeklyAverageMl;

  /// Days in the window where effective total ≥ [dailyGoalMl] (only counted when goal > 0).
  final int goalsMetDays;

  /// Window length (e.g. 7).
  final int periodDays;

  /// User daily goal at query time (ml).
  final int dailyGoalMl;

  @override
  List<Object?> get props => [weeklyAverageMl, goalsMetDays, periodDays, dailyGoalMl];
}
