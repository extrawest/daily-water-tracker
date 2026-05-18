import 'package:flutter/material.dart';
import 'package:flutter_bloc_project_starter/features/statistics/models/statistics_presentation.dart';
import 'package:flutter_bloc_project_starter/features/theme/app_theme_extensions.dart';
import 'package:flutter_bloc_project_starter/features/theme/theme_colors.dart';
import 'package:flutter_bloc_project_starter/features/statistics/widgets/statistics_summary_metric_card.dart';

class StatisticsWeeklyInsightsCard extends StatelessWidget {
  const StatisticsWeeklyInsightsCard({
    super.key,
    required this.insights,
  });

  final WeeklyInsightsVm insights;

  static const Color _gold = AppPalette.statisticsGold;
  static const Color _ember = AppPalette.statisticsEmber;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final titleStyle = theme.textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.w800,
      letterSpacing: -0.2,
    );

    return Container(
      width: double.infinity,
      padding: StatisticsSummaryMetricCard.tilePadding,
      decoration: StatisticsSummaryMetricCard.tileDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Weekly Insights', style: titleStyle),
          const SizedBox(height: 10),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _InsightTile(
                    icon: Icons.emoji_events_rounded,
                    iconTint: _gold,
                    title: 'Best day',
                    primary: insights.bestDayName == '—'
                        ? '—'
                        : insights.bestDayName,
                    secondary: 'Most hydration logged',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _InsightTile(
                    icon: Icons.local_fire_department_rounded,
                    iconTint: _ember,
                    title: 'Current streak',
                    primary: _streakPrimary(insights),
                    secondary: _streakSecondary(insights),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _streakPrimary(WeeklyInsightsVm i) {
    if (!i.hasDailyGoal) return '—';
    if (i.streakDays <= 0) return '0 days';
    return '${i.streakDays} day${i.streakDays == 1 ? '' : 's'} 🔥';
  }

  static String _streakSecondary(WeeklyInsightsVm i) {
    if (!i.hasDailyGoal) {
      return 'Set a daily goal to track streaks';
    }
    if (i.streakDays <= 0) {
      return 'Hit your goal to start';
    }
    return 'Goal met, counting today';
  }
}

class _InsightTile extends StatelessWidget {
  const _InsightTile({
    required this.icon,
    required this.iconTint,
    required this.title,
    required this.primary,
    required this.secondary,
  });

  final IconData icon;
  final Color iconTint;
  final String title;
  final String primary;
  final String secondary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final softBg = Color.lerp(
      iconTint,
      context.appColors.cardSurface,
      0.88,
    )!;
    final titleStyle = theme.textTheme.labelSmall?.copyWith(
      fontWeight: FontWeight.w700,
      letterSpacing: 0.2,
      color: theme.colorScheme.onSurface.withValues(alpha: 0.38),
    );
    final primaryStyle = theme.textTheme.titleSmall?.copyWith(
      fontWeight: FontWeight.w900,
      letterSpacing: -0.35,
      height: 1.15,
    );
    final secondaryStyle = theme.textTheme.labelSmall?.copyWith(
      fontWeight: FontWeight.w500,
      height: 1.35,
      fontSize: 10.5,
      color: theme.colorScheme.onSurface.withValues(alpha: 0.36),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: softBg,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(11, 11, 11, 9),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: context.appColors.cardSurface.withValues(alpha: 0.72),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    size: 17,
                    color: iconTint.withValues(alpha: 0.95),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    title.toUpperCase(),
                    style: titleStyle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              primary,
              style: primaryStyle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              secondary,
              style: secondaryStyle,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
