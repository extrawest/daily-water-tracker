import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc_project_starter/common/utils/system_ui_overlay.dart';
import 'package:flutter_bloc_project_starter/features/theme/app_theme_extensions.dart';
import 'package:google_fonts/google_fonts.dart';

const Color redLight = Color(0xFFE44125);
const Color blackShade = Color(0xFF222222);
const Color cherryRed = Color(0xffe8001d);
const Color greyShadeLight = Color(0xFFE5E5E5);
const Color greyLight = Color(0x0c000000);
const Color white = Color(0xffffffff);
const Color appBackground = Color(0xFFF1F1F1);
const Color brandBlue = Color(0xFF12A0E6);

class TextStyles {
  static const notifierTextLabel = TextStyle(
    fontSize: 26,
    fontStyle: FontStyle.normal,
    fontWeight: FontWeight.w300,
  );
}

ThemeData lightTheme = _buildAppTheme(
  brightness: Brightness.light,
  appColors: AppColors.light,
  overlay: AppSystemUiOverlay.light,
);

ThemeData darkTheme = _buildAppTheme(
  brightness: Brightness.dark,
  appColors: AppColors.dark,
  overlay: AppSystemUiOverlay.dark,
);

ThemeData _buildAppTheme({
  required Brightness brightness,
  required AppColors appColors,
  required SystemUiOverlayStyle overlay,
}) {
  final isDark = brightness == Brightness.dark;
  final baseText = GoogleFonts.plusJakartaSansTextTheme(
    ThemeData(brightness: brightness).textTheme,
  );

  final scheme = isDark
      ? const ColorScheme.dark(
          primary: brandBlue,
          onPrimary: Colors.white,
          secondary: brandBlue,
          onSecondary: Colors.white,
          surface: Color(0xFF121418),
          onSurface: Color(0xFFE8EDF3),
          surfaceContainerHighest: Color(0xFF2A3038),
          surfaceContainerHigh: Color(0xFF252A32),
          surfaceContainer: Color(0xFF1E2228),
          surfaceContainerLow: Color(0xFF1A1E24),
          surfaceContainerLowest: Color(0xFF161A20),
          outline: Color(0xFF4A5360),
          outlineVariant: Color(0xFF3A424D),
          error: cherryRed,
          onError: Colors.white,
        )
      : const ColorScheme.light(
          primary: brandBlue,
          onPrimary: Colors.white,
          secondary: brandBlue,
          onSecondary: Colors.white,
          surface: appBackground,
          onSurface: Color(0xFF1A1D21),
          surfaceContainerHighest: Color(0xFFE8ECF0),
          surfaceContainerHigh: Color(0xFFF4F6F8),
          surfaceContainer: Colors.white,
          surfaceContainerLow: Color(0xFFFAFBFC),
          surfaceContainerLowest: appBackground,
          outline: Color(0xFFB8C0CC),
          outlineVariant: Color(0xFFD8DEE6),
          error: cherryRed,
          onError: Colors.white,
        );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: appColors.screenBackground,
    extensions: [appColors],
    textTheme: baseText,
    appBarTheme: AppBarTheme(
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: appColors.screenBackground,
      foregroundColor: scheme.onSurface,
      surfaceTintColor: Colors.transparent,
      systemOverlayStyle: overlay,
      titleTextStyle: baseText.headlineSmall?.copyWith(
        fontWeight: FontWeight.w800,
        height: 1.05,
        color: scheme.onSurface,
      ),
    ),
    cardTheme: CardThemeData(
      color: appColors.cardSurface,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: appColors.cardSurface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: appColors.sheetSurface,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    dividerTheme: DividerThemeData(
      color: scheme.outlineVariant.withValues(alpha: isDark ? 0.55 : 0.85),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return brandBlue;
        return isDark ? const Color(0xFF6A7380) : const Color(0xFFE0E4EA);
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return brandBlue.withValues(alpha: 0.45);
        }
        return isDark ? const Color(0xFF3A424D) : const Color(0xFFD8DEE6);
      }),
    ),
    listTileTheme: ListTileThemeData(
      iconColor: scheme.onSurface.withValues(alpha: 0.72),
      textColor: scheme.onSurface,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.55),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: scheme.outlineVariant.withValues(alpha: 0.85),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: brandBlue, width: 1.4),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: isDark ? const Color(0xFF2A3038) : const Color(0xFF1A1D21),
      contentTextStyle: baseText.bodyMedium?.copyWith(color: Colors.white),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: brandBlue,
      foregroundColor: Colors.white,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: brandBlue,
    ),
    iconTheme: IconThemeData(
      color: scheme.onSurface.withValues(alpha: 0.85),
    ),
  );
}
