import 'package:flutter/material.dart';
import 'package:flutter_bloc_project_starter/features/statistics/widgets/statistics_summary_metric_card.dart';
import 'package:flutter_bloc_project_starter/features/theme/theme_info.dart';

/// Rolling 7-day average effective hydration (ml).
class StatisticsWeeklyAvgCard extends StatelessWidget {
  const StatisticsWeeklyAvgCard({
    super.key,
    required this.weeklyAverageMl,
  });

  final int weeklyAverageMl;

  static const double _iconCircle = 32;
  static const double _iconSize = 18;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final heroStyle = theme.textTheme.displaySmall?.copyWith(
          fontWeight: FontWeight.w800,
          height: 1.0,
          letterSpacing: -0.9,
        ) ??
        theme.textTheme.headlineMedium!.copyWith(
          fontWeight: FontWeight.w800,
          height: 1.0,
        );

    final leading = Container(
      width: _iconCircle,
      height: _iconCircle,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: brandBlue.withValues(alpha: 0.11),
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.water_drop_rounded,
        color: brandBlue.withValues(alpha: 0.98),
        size: _iconSize,
      ),
    );

    return StatisticsSummaryMetricCard(
      leading: leading,
      title: 'Weekly Average',
      hero: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.bottomLeft,
        child: Text(
          '${weeklyAverageMl.clamp(0, 999999)} ml',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: heroStyle,
        ),
      ),
    );
  }
}
