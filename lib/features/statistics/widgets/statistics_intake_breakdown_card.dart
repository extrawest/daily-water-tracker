import 'package:flutter/material.dart';
import 'package:flutter_bloc_project_starter/features/home/widgets/drink_type_svgs.dart';
import 'package:flutter_bloc_project_starter/features/home/widgets/water_sheet_shared.dart';
import 'package:flutter_bloc_project_starter/features/statistics/models/statistics_presentation.dart';
import 'package:flutter_bloc_project_starter/features/statistics/widgets/statistics_summary_metric_card.dart';
import 'package:flutter_svg/flutter_svg.dart';

const double _kBreakdownIcon = 24;
const double _kBarHeight = 6;

/// “Intake Breakdown” — horizontal share bars by drink type (last 7 days).
class StatisticsIntakeBreakdownCard extends StatelessWidget {
  const StatisticsIntakeBreakdownCard({
    super.key,
    required this.rows,
  });

  final List<IntakeBreakdownRowVm> rows;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final titleStyle = theme.textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.w800,
      letterSpacing: -0.2,
    );
    final captionStyle = theme.textTheme.labelSmall?.copyWith(
      fontWeight: FontWeight.w500,
      fontSize: 11,
      height: 1.25,
      color: theme.colorScheme.onSurface.withValues(alpha: 0.36),
    );
    final nameStyle = theme.textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.15,
        ) ??
        const TextStyle(fontWeight: FontWeight.w700, fontSize: 14);
    final pctStyle = theme.textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.2,
          color: theme.colorScheme.onSurface.withValues(alpha: 0.45),
        ) ??
        TextStyle(
          fontWeight: FontWeight.w800,
          fontSize: 14,
          color: theme.colorScheme.onSurface.withValues(alpha: 0.45),
        );

    return Container(
      width: double.infinity,
      padding: StatisticsSummaryMetricCard.tilePadding,
      decoration: StatisticsSummaryMetricCard.tileDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Intake Breakdown', style: titleStyle),
          const SizedBox(height: 4),
          Text('Last 7 days · effective hydration', style: captionStyle),
          const SizedBox(height: 12),
          if (rows.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'Log drinks to see how your intake splits across types.',
                style: theme.textTheme.bodySmall?.copyWith(
                  height: 1.4,
                  fontWeight: FontWeight.w500,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.42),
                ),
              ),
            )
          else
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0) const SizedBox(height: 11),
              _BreakdownRow(
                row: rows[i],
                nameStyle: nameStyle,
                pctStyle: pctStyle,
              ),
            ],
        ],
      ),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({
    required this.row,
    required this.nameStyle,
    required this.pctStyle,
  });

  final IntakeBreakdownRowVm row;
  final TextStyle nameStyle;
  final TextStyle pctStyle;

  @override
  Widget build(BuildContext context) {
    final lineColor = waterSheetHydrationLineColor(row.drinkType);
    final track = Color.lerp(
          Theme.of(context).colorScheme.surfaceContainerHighest,
          Colors.white,
          0.35,
        ) ??
        const Color(0xFFE8ECF0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            SvgPicture.asset(
              drinkTypeRowSvgAsset(row.drinkType),
              width: _kBreakdownIcon,
              height: _kBreakdownIcon,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                row.drinkType.displayLabel,
                style: nameStyle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 10),
            Text('${row.percent}%', style: pctStyle),
          ],
        ),
        const SizedBox(height: 7),
        LayoutBuilder(
          builder: (context, c) {
            final w = (c.maxWidth * row.share01).clamp(0.0, c.maxWidth);
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  height: _kBarHeight,
                  width: c.maxWidth,
                  decoration: BoxDecoration(
                    color: track,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  height: _kBarHeight,
                  width: w,
                  decoration: BoxDecoration(
                    color: lineColor,
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: [
                      BoxShadow(
                        color: lineColor.withValues(alpha: 0.28),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
