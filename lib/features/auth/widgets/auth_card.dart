import 'package:flutter/material.dart';
import 'package:flutter_bloc_project_starter/features/theme/app_theme_extensions.dart';

class AuthCard extends StatelessWidget {
  final Widget child;

  const AuthCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.authCardSurface,
        borderRadius: BorderRadius.circular(28),
        boxShadow: colors.authCardShadow,
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: child,
      ),
    );
  }
}
