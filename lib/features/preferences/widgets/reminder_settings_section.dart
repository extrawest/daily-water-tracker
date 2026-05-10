import 'package:flutter/material.dart';
import 'package:flutter_bloc_project_starter/features/profile/widgets/profile_section_card.dart';
import 'package:flutter_bloc_project_starter/features/theme/theme_info.dart';

/// Placeholder for reminder / FCM settings (Step 3).
class ReminderSettingsSection extends StatelessWidget {
  const ReminderSettingsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ProfileSectionCard(
      title: 'Reminders',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Stay on track with hydration reminders',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: Icon(
              Icons.notifications_outlined,
              size: 44,
              color: brandBlue.withValues(alpha: 0.35),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Coming soon',
            textAlign: TextAlign.center,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.38),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
