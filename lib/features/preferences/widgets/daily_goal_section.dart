import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc_project_starter/features/preferences/preferences_constants.dart';
import 'package:flutter_bloc_project_starter/features/preferences/widgets/info_sheets/goal_info_sheet.dart';
import 'package:flutter_bloc_project_starter/features/preferences/widgets/preferences_info_bottom_sheet.dart';
import 'package:flutter_bloc_project_starter/features/preferences/widgets/preferences_section_shell.dart';
import 'package:flutter_bloc_project_starter/features/theme/theme_info.dart';

/// Daily hydration goal: prominent value, slider (500–5000 ml, step 50), weight-based toggle.
class DailyGoalSection extends StatelessWidget {
  const DailyGoalSection({
    super.key,
    required this.dailyGoalMl,
    required this.isAutoGoalDraft,
    required this.onGoalMlChanged,
    required this.onAutoGoalChanged,
  });

  final int dailyGoalMl;
  final bool isAutoGoalDraft;
  final ValueChanged<int> onGoalMlChanged;
  final ValueChanged<bool> onAutoGoalChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final clamped = dailyGoalMl.clamp(kDailyGoalMinMl, kDailyGoalMaxMl);
    const divisions = (kDailyGoalMaxMl - kDailyGoalMinMl) ~/ kDailyGoalStepMl;

    return PreferencesSectionShell(
      title: 'Daily hydration goal',
      onInfoTap: () => showPreferencesInfoSheet(
        context,
        body: const GoalInfoSheet(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '$clamped ml',
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Drag to set your target intake',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
          const SizedBox(height: 18),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 5,
              activeTrackColor: brandBlue,
              inactiveTrackColor: brandBlue.withValues(alpha: 0.22),
              thumbColor: Colors.white,
              overlayColor: brandBlue.withValues(alpha: 0.16),
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 13),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 22),
            ),
            child: Slider(
              min: kDailyGoalMinMl.toDouble(),
              max: kDailyGoalMaxMl.toDouble(),
              divisions: divisions,
              value: clamped.toDouble(),
              label: '$clamped ml',
              onChanged: isAutoGoalDraft
                  ? null
                  : (v) {
                      onGoalMlChanged(v.round());
                    },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$kDailyGoalMinMl ml',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.45),
                  ),
                ),
                Text(
                  '$kDailyGoalMaxMl ml',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.45),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Calculate based on my weight (~$kMlPerKgEstimate ml per kg)',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      height: 1.25,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                CupertinoSwitch(
                  value: isAutoGoalDraft,
                  activeTrackColor: brandBlue,
                  onChanged: onAutoGoalChanged,
                ),
              ],
            ),
          ),
          if (isAutoGoalDraft) ...[
            const SizedBox(height: 10),
            Text(
              'Goal follows your profile weight. Turn off to adjust manually.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.52),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
