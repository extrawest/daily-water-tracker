import 'package:equatable/equatable.dart';
import 'package:flutter_bloc_project_starter/firebase/models/week_hydration_summary.dart';

/// One calendar day in the rolling statistics window (for charts / breakdown).
class StatisticsDayBar extends Equatable {
  const StatisticsDayBar({
    required this.date,
    required this.axisLabel,
    required this.totalMl,
    required this.goalMl,
  });

  final DateTime date;

  /// Short letter for the bottom axis (e.g. M, T, W).
  final String axisLabel;

  /// Effective hydration total (ml), same rules as the home ring.
  final int totalMl;

  /// Daily goal (ml) at load time; applied for each day in the window.
  final int goalMl;

  bool get goalMetOrExceeded => goalMl > 0 && totalMl >= goalMl;

  @override
  List<Object?> get props => [date, axisLabel, totalMl, goalMl];
}

/// Summary tiles + per-day series for the statistics screen.
class StatisticsWeekData extends Equatable {
  const StatisticsWeekData({
    required this.summary,
    required this.dayBars,
    required this.weeklyAverageGoalPercent,
  });

  final WeekHydrationSummary summary;

  /// Oldest → newest (left → right on the bar chart), length = [summary.periodDays].
  final List<StatisticsDayBar> dayBars;

  /// Average intake vs daily goal for this window (0–100), for motivational copy.
  final int weeklyAverageGoalPercent;

  /// Footer line under the weekly chart (English product copy).
  String get motivationFooterLine {
    if (summary.dailyGoalMl <= 0) {
      return 'Set a daily goal in preferences to track how close you get each week.';
    }
    return "You've reached $weeklyAverageGoalPercent% of your weekly goal on average. Keep going! 🚀";
  }

  @override
  List<Object?> get props => [summary, dayBars, weeklyAverageGoalPercent];
}
