import 'package:flutter/material.dart';
import 'package:flutter_bloc_project_starter/features/home/widgets/water_progress_indicator.dart';
import 'package:flutter_bloc_project_starter/features/theme/theme_info.dart';

class GoalInfoSheet extends StatelessWidget {
  const GoalInfoSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    const graphite = WaterProgressIndicator.valueGraphite;
    const muted = WaterProgressIndicator.labelMuted;
    final tint = brandBlue.withValues(alpha: 0.14);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.water_drop_outlined,
              size: 28,
              color: brandBlue.withValues(alpha: 0.9),
            ),
            const SizedBox(width: 8),
            Text(
              'Daily hydration goal',
              textAlign: TextAlign.center,
              style: theme.titleLarge?.copyWith(
                color: graphite,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.35,
                height: 1.15,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Why it matters',
          style: theme.titleSmall?.copyWith(
            color: graphite,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Staying hydrated supports energy, focus, and overall wellbeing. Your daily goal is a friendly target to help you build a consistent habit — not a medical prescription.',
          style: theme.bodyMedium?.copyWith(
            color: graphite,
            height: 1.45,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: BoxDecoration(
            color: tint,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.monitor_weight_outlined,
                    size: 22,
                    color: brandBlue.withValues(alpha: 0.95),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Auto-calculate from weight',
                      style: theme.titleSmall?.copyWith(
                        color: graphite,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text.rich(
                TextSpan(
                  style: theme.bodyMedium?.copyWith(
                    color: graphite,
                    height: 1.45,
                  ),
                  children: [
                    const TextSpan(
                      text: 'When enabled, we estimate your goal as ',
                    ),
                    TextSpan(
                      text: 'body weight (kg) × 35 ml',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: brandBlue,
                      ),
                    ),
                    const TextSpan(
                      text:
                          ', then round to the nearest 50 ml so it fits the slider nicely. This follows a common guideline many apps use as a starting point.',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.tune_rounded,
              size: 22,
              color: muted.withValues(alpha: 0.95),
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
                    TextSpan(
                      text: 'You’re in control: ',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: graphite,
                      ),
                    ),
                    TextSpan(
                      text:
                          'turn auto-calculate off anytime and nudge the slider until the number feels right for you.',
                      style: TextStyle(
                        color: graphite,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
