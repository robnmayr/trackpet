import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

Color primary = Colors.orangeAccent;

// Light-Mode
Color lightText = Colors.grey.shade600;
Color lightBackground = Colors.grey.shade200;
Color lightForeground = Colors.grey.shade50;
Color lightContainer = Colors.grey.shade300;
Color lightLightContainer = Colors.grey.shade200;
Color lightSurface = Colors.grey.shade500;

// DarkMode
Color darkText = const Color(0xfff1f1f0);
Color darkBackground = const Color(0xff201e2c);
Color darkForeground = const Color(0xff272736);
Color darkContainer = const Color(0xff393a4b);
Color darkLightContainer = const Color(0xff46485d);
Color darkSurface = Colors.grey.shade400;

ThemeData lightMode = ThemeData(
  useMaterial3: false,
  brightness: Brightness.light,
  colorScheme: ColorScheme.light(
    primary: primary,
    tertiary: lightText,
    background: lightBackground,
    onSurface: lightForeground,
    primaryContainer: lightContainer,
    secondaryContainer: lightLightContainer,
    surface: lightSurface,
  ),
  textTheme: TextTheme(
    titleSmall: GoogleFonts.nunito(fontSize: 20, fontWeight: FontWeight.bold, color: lightText),
    titleMedium: GoogleFonts.nunito(fontSize: 25, fontWeight: FontWeight.bold, color: lightText),
    titleLarge: GoogleFonts.nunito(fontSize: 35, fontWeight: FontWeight.bold, color: lightText),
    displaySmall: GoogleFonts.nunito(fontSize: 15, fontWeight: FontWeight.normal, color: lightText),
    displayMedium: GoogleFonts.nunito(fontSize: 15, fontWeight: FontWeight.bold, color: lightText),
    labelSmall: GoogleFonts.nunito(fontSize: 18, fontWeight: FontWeight.normal, color: lightText),
    labelMedium: GoogleFonts.nunito(fontSize: 20, fontWeight: FontWeight.normal, color: lightText)
  )
);

ThemeData darkMode = ThemeData(
  useMaterial3: false,
  brightness: Brightness.dark,
  colorScheme: ColorScheme.dark(
    primary: primary,
    tertiary: darkText,
    background: darkBackground,
    onSurface: darkForeground,
    primaryContainer: darkContainer,
    secondaryContainer: darkLightContainer,
    surface: darkSurface,
  ),
  textTheme: TextTheme(
    titleSmall: GoogleFonts.nunito(fontSize: 20, fontWeight: FontWeight.bold, color: darkText),
    titleMedium: GoogleFonts.nunito(fontSize: 25, fontWeight: FontWeight.bold, color: darkText),
    titleLarge: GoogleFonts.nunito(fontSize: 35, fontWeight: FontWeight.bold, color: darkText),
    displaySmall: GoogleFonts.nunito(fontSize: 15, fontWeight: FontWeight.normal, color: darkText),
    displayMedium: GoogleFonts.nunito(fontSize: 15, fontWeight: FontWeight.bold, color: darkText),
    labelSmall: GoogleFonts.nunito(fontSize: 18, fontWeight: FontWeight.normal, color: darkText),
    labelMedium: GoogleFonts.nunito(fontSize: 20, fontWeight: FontWeight.normal, color: darkText),
  )
);