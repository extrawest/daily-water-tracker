import 'package:flutter/material.dart';
import 'package:flutter_bloc_project_starter/features/theme/ext.dart';
import 'package:flutter_bloc_project_starter/features/theme/shadow.dart';
import 'package:flutter_bloc_project_starter/features/theme/theme_colors.dart';

/// Shared decorations, gradients, and modal chrome defaults.
abstract final class AppDecorations {
  static const Color transparent = Colors.transparent;

  static Color modalBarrier([double alpha = 0.45]) =>
      Colors.black.withValues(alpha: alpha);

  static Color loaderScrim([double alpha = 0.38]) =>
      Colors.black.withValues(alpha: alpha);

  static const LinearGradient primaryButton = LinearGradient(
    colors: AppPalette.primaryButtonGradientColors,
  );

  static const LinearGradient navFab = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: AppPalette.navFabGradientColors,
  );

  static const LinearGradient avatar = LinearGradient(
    colors: AppPalette.avatarGradientColors,
  );

  static const LinearGradient authLogo = LinearGradient(
    colors: AppPalette.authLogoGradientColors,
  );

  static List<BoxShadow> primaryButtonShadow() =>
      AppShadows.primaryButton(AppPalette.progressGradientHead);

  static const AppBarTheme clearAppBarOverlay = AppBarTheme(
    surfaceTintColor: Colors.transparent,
    shadowColor: Colors.transparent,
  );
}

BoxDecoration appCardDecoration(
  BuildContext context, {
  double radius = 22,
  Color? color,
}) {
  final colors = context.appColors;
  return BoxDecoration(
    color: color ?? colors.cardSurface,
    borderRadius: BorderRadius.circular(radius),
    boxShadow: colors.cardShadow,
  );
}
