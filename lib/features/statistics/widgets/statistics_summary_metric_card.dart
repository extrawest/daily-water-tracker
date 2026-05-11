import 'package:flutter/material.dart';

/// Shared shell for the two top statistics tiles — identical padding, shadow, and vertical rhythm.
class StatisticsSummaryMetricCard extends StatelessWidget {
  const StatisticsSummaryMetricCard({
    super.key,
    required this.leading,
    required this.title,
    required this.hero,
  });

  final Widget leading;
  final String title;
  final Widget hero;

  /// Soft “floating” shadow (blur 15, ~4% black).
  static BoxDecoration tileDecoration = BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(24),
    boxShadow: [
      BoxShadow(
        color: const Color(0xFF000000).withValues(alpha: 0.04),
        blurRadius: 15,
        offset: const Offset(0, 5),
      ),
    ],
  );

  static const EdgeInsets tilePadding = EdgeInsets.all(20);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final titleStyle = theme.textTheme.labelMedium?.copyWith(
      fontWeight: FontWeight.w600,
      letterSpacing: 0.15,
      height: 1.25,
      color: theme.colorScheme.onSurface.withValues(alpha: 0.44),
    );
    final periodStyle = theme.textTheme.labelSmall?.copyWith(
      fontWeight: FontWeight.w500,
      fontSize: 11,
      height: 1.25,
      color: theme.colorScheme.onSurface.withValues(alpha: 0.32),
    );

    return Container(
      padding: tilePadding,
      decoration: tileDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              leading,
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: titleStyle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text('Last 7 days', style: periodStyle),
          const Spacer(),
          Align(
            alignment: Alignment.bottomLeft,
            child: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: hero,
            ),
          ),
        ],
      ),
    );
  }
}
