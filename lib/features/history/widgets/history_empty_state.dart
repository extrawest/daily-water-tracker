import 'package:flutter/material.dart';
import 'package:flutter_bloc_project_starter/features/theme/theme_info.dart';

class HistoryEmptyState extends StatelessWidget {
  const HistoryEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final body = theme.textTheme.bodyLarge?.copyWith(
          height: 1.45,
          fontWeight: FontWeight.w600,
          color: theme.colorScheme.onSurface.withValues(alpha: 0.52),
        ) ??
        TextStyle(
          height: 1.45,
          fontWeight: FontWeight.w600,
          color: theme.colorScheme.onSurface.withValues(alpha: 0.52),
        );

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 36),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Icon(
                Icons.local_drink_outlined,
                size: 44,
                color: brandBlue.withValues(alpha: 0.85),
              ),
            ),
            const SizedBox(height: 28),
            Text(
              'No drinks logged yet',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.35,
                  ),
            ),
            const SizedBox(height: 12),
            Text(
              'Start sipping — every glass counts.\nYour hydration story will appear here.',
              textAlign: TextAlign.center,
              style: body,
            ),
          ],
        ),
      ),
    );
  }
}
