import 'package:equatable/equatable.dart';
import 'package:flutter_bloc_project_starter/firebase/models/drink_type.dart';
import 'package:flutter_bloc_project_starter/firebase/models/statistics_week_data.dart';
import 'package:intl/intl.dart';

/// One row for the “Intake Breakdown” card (shares of effective hydration by drink).
final class IntakeBreakdownRowVm extends Equatable {
  const IntakeBreakdownRowVm({
    required this.drinkType,
    required this.percent,
    required this.share01,
  });

  final DrinkType drinkType;
  final int percent;

  /// Width fraction for the bar track (0–1).
  final double share01;

  @override
  List<Object?> get props => [drinkType, percent, share01];
}

/// Copy for the “Weekly Insights” tiles (best day + goal streak).
final class WeeklyInsightsVm extends Equatable {
  const WeeklyInsightsVm({
    required this.bestDayName,
    required this.streakDays,
    required this.hasDailyGoal,
  });

  /// Full English weekday, e.g. `Monday`, or em dash when there is no meaningful peak.
  final String bestDayName;

  /// Consecutive calendar days ending today where intake met the daily goal.
  final int streakDays;

  final bool hasDailyGoal;

  @override
  List<Object?> get props => [bestDayName, streakDays, hasDailyGoal];
}

List<IntakeBreakdownRowVm> buildIntakeBreakdown(StatisticsWeekData weekData) {
  final buckets = weekData.drinkEffectiveTotals;
  final total = buckets.fold<int>(0, (s, b) => s + b.effectiveMl);
  if (total <= 0) return const <IntakeBreakdownRowVm>[];

  var assigned = 0;
  final rows = <IntakeBreakdownRowVm>[];
  for (var i = 0; i < buckets.length; i++) {
    final b = buckets[i];
    final isLast = i == buckets.length - 1;
    final raw = (b.effectiveMl * 100) / total;
    final pct = isLast ? (100 - assigned).clamp(0, 100) : raw.floor().clamp(0, 100);
    if (!isLast) assigned += pct;
    rows.add(
      IntakeBreakdownRowVm(
        drinkType: b.drinkType,
        percent: pct,
        share01: (b.effectiveMl / total).clamp(0.0, 1.0),
      ),
    );
  }
  return rows;
}

WeeklyInsightsVm buildWeeklyInsights(StatisticsWeekData weekData) {
  final bars = weekData.dayBars;
  final goalMl = weekData.dailyGoalMl;
  final hasGoal = goalMl > 0;

  final bestDay = _bestDayName(bars);
  final streak = hasGoal ? _goalStreakFromToday(bars) : 0;

  return WeeklyInsightsVm(
    bestDayName: bestDay,
    streakDays: streak,
    hasDailyGoal: hasGoal,
  );
}

String _bestDayName(List<StatisticsDayBar> bars) {
  if (bars.isEmpty) return '—';
  var maxMl = 0;
  for (final b in bars) {
    if (b.totalMl > maxMl) maxMl = b.totalMl;
  }
  if (maxMl <= 0) return '—';

  StatisticsDayBar? pick;
  for (var i = bars.length - 1; i >= 0; i--) {
    if (bars[i].totalMl == maxMl) {
      pick = bars[i];
      break;
    }
  }
  if (pick == null) return '—';
  return DateFormat('EEEE', 'en').format(pick.date);
}

int _goalStreakFromToday(List<StatisticsDayBar> bars) {
  if (bars.isEmpty) return 0;
  var streak = 0;
  for (var i = bars.length - 1; i >= 0; i--) {
    if (bars[i].goalMetOrExceeded) {
      streak++;
    } else {
      break;
    }
  }
  return streak;
}
