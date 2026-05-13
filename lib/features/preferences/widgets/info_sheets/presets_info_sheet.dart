import 'package:flutter/material.dart';
import 'package:flutter_bloc_project_starter/features/home/widgets/water_progress_indicator.dart';
import 'package:flutter_bloc_project_starter/features/theme/theme_info.dart';

class PresetsInfoSheet extends StatelessWidget {
  const PresetsInfoSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    const graphite = WaterProgressIndicator.valueGraphite;
    const muted = WaterProgressIndicator.labelMuted;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.local_drink_outlined,
              size: 28,
              color: brandBlue.withValues(alpha: 0.9),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                'Drink presets',
                textAlign: TextAlign.center,
                style: theme.titleLarge?.copyWith(
                  color: graphite,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.35,
                  height: 1.15,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          'Quick-add buttons',
          style: theme.titleSmall?.copyWith(
            color: graphite,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Presets are your three favorite volumes for logging water fast — the same chips you see when you add a drink from the home flow.',
          style: theme.bodyMedium?.copyWith(
            color: graphite,
            height: 1.45,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 18),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.emoji_food_beverage_outlined,
              size: 22,
              color: brandBlue.withValues(alpha: 0.9),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text.rich(
                TextSpan(
                  style: theme.bodyMedium?.copyWith(
                    color: graphite,
                    height: 1.45,
                  ),
                  children: [
                    const TextSpan(text: 'Tune them to '),
                    TextSpan(
                      text: 'your real cups and bottles',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    const TextSpan(
                      text:
                          '. For example, set one preset to 250 ml for your tea mug, or 750 ml for your gym bottle — then logging is one tap instead of typing every time.',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.touch_app_outlined,
              size: 22,
              color: muted.withValues(alpha: 0.95),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Tip: pick round numbers you actually pour in real life. Small tweaks here make your day-to-day tracking feel effortless.',
                style: theme.bodySmall?.copyWith(
                  color: muted,
                  height: 1.4,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
