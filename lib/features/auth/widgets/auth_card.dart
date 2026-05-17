import 'package:flutter/material.dart';
import 'package:flutter_bloc_project_starter/features/theme/decorations.dart';

class AuthCard extends StatelessWidget {
  final Widget child;

  const AuthCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppAuthStyle.cardSurface(context),
        borderRadius: BorderRadius.circular(28),
        boxShadow: AppAuthStyle.cardShadowLight,
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: child,
      ),
    );
  }
}
