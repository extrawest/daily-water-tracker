import 'package:flutter/material.dart';
import 'package:flutter_bloc_project_starter/features/profile/widgets/profile_section_card.dart';
import 'package:flutter_bloc_project_starter/features/theme/theme_info.dart';

/// Placeholder for future drink preset customization (Step 2).
class DrinkPresetsSection extends StatelessWidget {
  const DrinkPresetsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ProfileSectionCard(
      title: 'Drink presets',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Configure your quick-add buttons',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: Icon(
              Icons.local_drink_outlined,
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
