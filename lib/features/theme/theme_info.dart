import 'package:flutter/material.dart';
import 'package:flutter_bloc_project_starter/common/utils/system_ui_overlay.dart';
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

ThemeData darkTheme = ThemeData(
  useMaterial3: true,
  appBarTheme: const AppBarTheme(
    systemOverlayStyle: AppSystemUiOverlay.dark,
  ),
  colorScheme: ColorScheme.dark(
    primary: Colors.grey.shade200,
    secondary: Colors.deepPurple,
    onSecondary: Colors.white,
    surface: blackShade,
    surfaceContainerLowest: blackShade,
    error: cherryRed,
  ),
  scaffoldBackgroundColor: blackShade,
  textTheme: GoogleFonts.plusJakartaSansTextTheme(),
  floatingActionButtonTheme: const FloatingActionButtonThemeData(
    backgroundColor: Colors.deepPurple,
    foregroundColor: Colors.white,
  ),
  dividerTheme: DividerThemeData(
    color: Colors.grey.shade800,
  ),
);

ThemeData lightTheme = ThemeData(
  useMaterial3: true,
  appBarTheme: const AppBarTheme(
    systemOverlayStyle: AppSystemUiOverlay.light,
  ),
  colorScheme: const ColorScheme.light(
    primary: brandBlue,
    secondary: brandBlue,
    onSecondary: Colors.white,
    error: cherryRed,
    surface: appBackground,
    surfaceContainerLowest: appBackground,
  ),
  scaffoldBackgroundColor: appBackground,
  textTheme: GoogleFonts.plusJakartaSansTextTheme(),
  floatingActionButtonTheme: const FloatingActionButtonThemeData(
    backgroundColor: brandBlue,
    foregroundColor: Colors.white,
  ),
  dividerTheme: DividerThemeData(
    color: Colors.grey.shade300,
  ),
);
