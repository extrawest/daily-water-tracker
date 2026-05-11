import 'package:flutter/material.dart';
import 'package:flutter_bloc_project_starter/features/statistics/widgets/statistics_summary_metric_card.dart';

/// Days with goal reached in the rolling window — layout-matched to [StatisticsWeeklyAvgCard].
class StatisticsGoalsMetCard extends StatelessWidget {
  const StatisticsGoalsMetCard({
    super.key,
    required this.goalsMetDays,
    required this.periodDays,
  });

  final int goalsMetDays;
  final int periodDays;

  static const Color _mint = Color(0xFF3BA87A);

  static const double _iconCircle = 32;
  static const double _iconSize = 18;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final heroPrimary = theme.textTheme.displaySmall?.copyWith(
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
        color: _mint.withValues(alpha: 0.12),
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.emoji_events_rounded,
        color: _mint.withValues(alpha: 0.98),
        size: _iconSize,
      ),
    );

    final safeGoals = goalsMetDays.clamp(0, 9999);
    final safePeriod = periodDays.clamp(1, 9999);

    return StatisticsSummaryMetricCard(
      leading: leading,
      title: 'Goals Met',
      hero: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.bottomLeft,
        child: Text.rich(
          TextSpan(
            style: heroPrimary,
            children: [
              TextSpan(text: '$safeGoals'),
              TextSpan(
                text: ' of ',
                style: heroPrimary.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.34),
                ),
              ),
              TextSpan(text: '$safePeriod'),
            ],
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
