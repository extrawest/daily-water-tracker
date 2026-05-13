import 'package:flutter/material.dart';
import 'package:flutter_bloc_project_starter/features/home/widgets/water_progress_indicator.dart';
import 'package:flutter_bloc_project_starter/features/theme/theme_info.dart';

class RemindersInfoSheet extends StatelessWidget {
  const RemindersInfoSheet({super.key});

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
              Icons.notifications_active_outlined,
              size: 28,
              color: brandBlue.withValues(alpha: 0.9),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                'Reminders',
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
          'Gentle nudges, not nagging',
          style: theme.titleSmall?.copyWith(
            color: graphite,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Reminders help you spread sips across the day so you don’t play catch-up at bedtime. Pick an interval that matches your routine, or turn them off whenever you need a quiet day.',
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
            color: brandBlue.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.bedtime_outlined,
                    size: 22,
                    color: brandBlue.withValues(alpha: 0.95),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Quiet hours (Do not disturb)',
                      style: theme.titleSmall?.copyWith(
                        color: graphite,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'Set a window when the app should stay silent — for example overnight while you sleep. Outside those hours, reminders can resume on your chosen interval.',
                style: theme.bodyMedium?.copyWith(
                  color: graphite,
                  height: 1.45,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.schedule_outlined,
              size: 22,
              color: muted.withValues(alpha: 0.95),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Quiet hours only apply when reminders are turned on. If you pick “Off”, we won’t send interval reminders at all.',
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
