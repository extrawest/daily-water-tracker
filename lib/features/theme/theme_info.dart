import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const Color redLight = Color(0xFFE44125);
const Color blackShade = Color(0xFF222222);
const Color cherryRed = Color(0xffe8001d);
const Color greyShadeLight = Color(0xFFE5E5E5);
const Color greyLight = Color(0x0c000000);
const Color white = Color(0xffffffff);
const Color appBackground = Color(0xFFF1F1F1);

class TextStyles {
  static const notifierTextLabel = TextStyle(
    fontSize: 26,
    fontStyle: FontStyle.normal,
    fontWeight: FontWeight.w300,
  );
}

ThemeData darkTheme = ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.dark(
    primary: Colors.grey.shade200,
    secondary: Colors.deepPurple,
    onSecondary: Colors.white,
    surface: blackShade,
    surfaceContainerLowest: blackShade,
    error: cherryRed,
  ),
  scaffoldBackgroundColor: blackShade,
  textTheme: TextTheme(
    displayLarge: GoogleFonts.roboto(fontSize: 72.0, fontWeight: FontWeight.bold),
    titleMedium: GoogleFonts.roboto(fontSize: 22.0, fontStyle: FontStyle.italic),
    bodySmall: GoogleFonts.roboto(fontSize: 14.0),
  ),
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
  colorScheme: const ColorScheme.light(
    primary: Colors.blue,
    secondary: Colors.blueAccent,
    onSecondary: Colors.white,
    error: cherryRed,
    surface: appBackground,
    surfaceContainerLowest: appBackground,
  ),
  scaffoldBackgroundColor: appBackground,
  textTheme: TextTheme(
    displayLarge: GoogleFonts.roboto(fontSize: 72.0, fontWeight: FontWeight.bold),
    titleMedium: GoogleFonts.roboto(fontSize: 22.0, fontStyle: FontStyle.italic),
    bodySmall: GoogleFonts.roboto(fontSize: 14.0),
  ),
  floatingActionButtonTheme: const FloatingActionButtonThemeData(
    backgroundColor: Colors.blue,
    foregroundColor: Colors.white,
  ),
  dividerTheme: DividerThemeData(
    color: Colors.grey.shade300,
  ),
);
