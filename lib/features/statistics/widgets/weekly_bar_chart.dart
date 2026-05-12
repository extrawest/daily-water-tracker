import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc_project_starter/features/home/widgets/water_progress_indicator.dart';
import 'package:flutter_bloc_project_starter/firebase/models/statistics_week_data.dart';

/// Premium rolling 7-day bar chart.
/// - Centered layout (no empty right margin).
/// - Goal line has a floating label.
/// - Today's bar pops with full opacity, past days are slightly muted.
class WeeklyBarChart extends StatelessWidget {
  const WeeklyBarChart({
    super.key,
    required this.dayBars,
    required this.goalMl,
  });

  final List<StatisticsDayBar> dayBars;
  final int goalMl;

  // Colors based on your Home Screen indicator
  static const List<Color> _barGradientColors = [
    WaterProgressIndicator.gradientTailSoft,
    WaterProgressIndicator.gradientMid,
    WaterProgressIndicator.gradientHeadDeep,
  ];

  static const Color _stubGrey = Color(0x229E9E9E); // Very subtle grey for 0ml days
  static const double _barWidth = 18; // Slightly wider for a premium look
  static const BorderRadius _radius = BorderRadius.vertical(top: Radius.circular(8));

  int? _todayBarIndex() {
    final now = DateTime.now();
    for (var i = 0; i < dayBars.length; i++) {
      final d = dayBars[i].date;
      if (d.year == now.year && d.month == now.month && d.day == now.day) {
        return i;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    if (dayBars.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final todayIdx = _todayBarIndex();

    // Dynamic Y-axis calculation for breathing room
    final maxBarMl = dayBars.map((e) => e.totalMl).fold<int>(0, math.max);
    final actualGoal = goalMl > 0 ? goalMl : 3000;
    final maxData = math.max(maxBarMl.toDouble(), actualGoal.toDouble());
    // Give 20% breathing room at the top so tooltips and labels don't clip
    final maxY = math.max(maxData * 1.2, 500.0);

    // Stub height for days with 0 ml (just a tiny visual bump)
    final stubY = maxY * 0.03;

    return BarChart(
      duration: const Duration(milliseconds: 600), // Smooth fluid animation
      curve: Curves.easeOutQuart,
      BarChartData(
        minY: 0,
        maxY: maxY,
        alignment: BarChartAlignment.spaceAround,
        barTouchData: _buildTouchData(),
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          show: true,
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)), // NO RIGHT MARGIN!
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 32,
              getTitlesWidget: (value, meta) => _buildBottomTitle(value, meta, todayIdx, theme),
            ),
          ),
        ),
        extraLinesData: _buildGoalLine(actualGoal, maxY, theme),
        barGroups: List.generate(
          dayBars.length,
              (i) => _buildBarGroup(i, dayBars[i], i == todayIdx, stubY),
        ),
      ),
    );
  }

  /// Tooltip configuration
  BarTouchData _buildTouchData() {
    return BarTouchData(
      enabled: true,
      touchTooltipData: BarTouchTooltipData(
        getTooltipColor: (_) => const Color(0xFF2C2C2E).withValues(alpha: 0.95),
        tooltipPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        tooltipMargin: 8,
        tooltipBorderRadius: BorderRadius.circular(12),
        getTooltipItem: (group, groupIndex, rod, rodIndex) {
          final ml = rod.toY.round();
          final day = dayBars[group.x];
          final remain = day.goalMl > 0 ? math.max(0, day.goalMl - ml) : 0;

          return BarTooltipItem(
            '$ml ml\n',
            const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14),
            children: [
              if (remain > 0)
                TextSpan(
                  text: '$remain ml left',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontWeight: FontWeight.w500,
                    fontSize: 11,
                  ),
                ),
              if (remain == 0)
                const TextSpan(
                  text: 'Goal reached! 🎉',
                  style: TextStyle(
                    color: Color(0xFF4ADE80), // Soft green
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  /// Draws the Goal line and floats the text "Goal" above it on the right
  ExtraLinesData _buildGoalLine(int goal, double maxY, ThemeData theme) {
    if (goal <= 0 || goal > maxY) return const ExtraLinesData();

    final lineMuted = theme.colorScheme.onSurface.withValues(alpha: 0.15);
    final textMuted = theme.colorScheme.onSurface.withValues(alpha: 0.4);

    return ExtraLinesData(
      extraLinesOnTop: false,
      horizontalLines: [
        HorizontalLine(
          y: goal.toDouble(),
          color: lineMuted,
          strokeWidth: 1.5,
          dashArray: const [6, 6],
          label: HorizontalLineLabel(
            show: true,
            alignment: Alignment.topRight,
            padding: const EdgeInsets.only(right: 4, bottom: 6), // Floats exactly above the line
            style: theme.textTheme.labelSmall?.copyWith(
              color: textMuted,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
            labelResolver: (_) => 'GOAL',
          ),
        ),
      ],
    );
  }

  /// Renders the Day letters (M, T, W...) perfectly aligned
  Widget _buildBottomTitle(double value, TitleMeta meta, int? todayIdx, ThemeData theme) {
    final i = value.toInt();
    if (i < 0 || i >= dayBars.length) return const SizedBox.shrink();

    final isToday = i == todayIdx;
    final letter = dayBars[i].axisLabel;

    // We use the top gradient color as the brand accent
    const accentColor = WaterProgressIndicator.gradientHeadDeep;
    final mutedColor = theme.colorScheme.onSurface.withValues(alpha: 0.35);

    return SideTitleWidget(
      meta: meta,
      space: 10,
      child: Container(
        width: 28,
        height: 28,
        alignment: Alignment.center,
        decoration: isToday
            ? BoxDecoration(
          color: accentColor.withValues(alpha: 0.1), // Soft blue circle background
          shape: BoxShape.circle,
        )
            : null,
        child: Text(
          letter,
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
            fontSize: 13,
            color: isToday ? accentColor : mutedColor,
          ),
        ),
      ),
    );
  }

  /// Builds individual bars
  BarChartGroupData _buildBarGroup(int index, StatisticsDayBar bar, bool isToday, double stubY) {
    final ml = bar.totalMl.toDouble();

    // Past days are slightly transparent, Today is fully vibrant
    final opacity = isToday ? 1.0 : 0.75;

    final gradient = LinearGradient(
      begin: Alignment.bottomCenter,
      end: Alignment.topCenter,
      colors: _barGradientColors.map((c) => c.withValues(alpha: opacity)).toList(),
    );

    if (ml <= 0) {
      // Empty day stub
      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            fromY: 0,
            toY: stubY,
            width: _barWidth,
            color: _stubGrey,
            borderRadius: _radius,
          ),
        ],
      );
    }

    return BarChartGroupData(
      x: index,
      barRods: [
        BarChartRodData(
          fromY: 0,
          toY: ml,
          width: _barWidth,
          gradient: gradient,
          borderRadius: _radius,
          backDrawRodData: BackgroundBarChartRodData(show: false),
        ),
      ],
    );
  }
}