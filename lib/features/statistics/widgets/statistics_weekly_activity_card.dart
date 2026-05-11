import 'package:flutter/material.dart';
import 'package:flutter_bloc_project_starter/features/statistics/widgets/statistics_summary_metric_card.dart';
import 'package:flutter_bloc_project_starter/features/statistics/widgets/weekly_bar_chart.dart';
import 'package:flutter_bloc_project_starter/firebase/models/statistics_week_data.dart';

/// White card wrapping the weekly bar chart, guide labels, and footer line.
class StatisticsWeeklyActivityCard extends StatelessWidget {
  const StatisticsWeeklyActivityCard({
    super.key,
    required this.weekData,
  });

  final StatisticsWeekData weekData;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final footerStyle = theme.textTheme.bodySmall?.copyWith(
          fontSize: 12,
          height: 1.35,
          letterSpacing: -0.05,
          fontWeight: FontWeight.w500,
          color: theme.colorScheme.onSurface.withValues(alpha: 0.52),
        ) ??
        TextStyle(
          fontSize: 12,
          height: 1.35,
          fontWeight: FontWeight.w500,
          color: theme.colorScheme.onSurface.withValues(alpha: 0.52),
        );

    return Container(
      width: double.infinity,
      padding: StatisticsSummaryMetricCard.tilePadding,
      decoration: StatisticsSummaryMetricCard.tileDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Weekly Activity',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 236,
            child: WeeklyBarChart(
              dayBars: weekData.dayBars,
              goalMl: weekData.summary.dailyGoalMl,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            weekData.motivationFooterLine,
            style: footerStyle,
            textAlign: TextAlign.start,
          ),
        ],
      ),
    );
  }
}
