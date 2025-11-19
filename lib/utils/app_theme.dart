import 'package:flutter/material.dart';

// --- Theme Constants ---
const Color _primaryColor = Colors.orange;

// --- Dark Theme Colors ---
const Color _darkBackgroundColor = Color(0xFF121212);
const Color _darkCardColor = Color(0xFF1E1E1E);
const Color _darkTextColor = Colors.white;
const Color _darkSubTextColor = Colors.white70;

// --- Light Theme Colors ---
const Color _lightBackgroundColor = Color(0xFFF5F5F5);
const Color _lightCardColor = Colors.white;
const Color _lightTextColor = Colors.black87;
const Color _lightSubTextColor = Colors.black54;


/// Builds the dark theme for the application.
ThemeData buildDarkTheme() {
  return ThemeData(
    brightness: Brightness.dark,
    primaryColor: _primaryColor,
    scaffoldBackgroundColor: _darkBackgroundColor,
    cardColor: _darkCardColor,
    dialogBackgroundColor: _darkCardColor,
    canvasColor: _darkCardColor,
    fontFamily: 'Poppins',
    iconTheme: const IconThemeData(color: _darkSubTextColor),
    appBarTheme: const AppBarTheme(
        backgroundColor: _darkBackgroundColor,
        elevation: 0,
        iconTheme: IconThemeData(color: _darkTextColor),
        titleTextStyle: TextStyle(color: _darkTextColor, fontSize: 20, fontWeight: FontWeight.bold)
    ),
    textTheme: const TextTheme(
      displayLarge: TextStyle(color: _darkTextColor, fontSize: 57),
      displayMedium: TextStyle(color: _darkTextColor, fontSize: 45),
      displaySmall: TextStyle(color: _darkTextColor, fontSize: 36),
      headlineLarge: TextStyle(color: _darkTextColor, fontSize: 32, fontWeight: FontWeight.bold),
      headlineMedium: TextStyle(color: _darkTextColor, fontSize: 28, fontWeight: FontWeight.bold),
      headlineSmall: TextStyle(color: _darkTextColor, fontSize: 24, fontWeight: FontWeight.bold),
      titleLarge: TextStyle(color: _darkTextColor, fontWeight: FontWeight.bold, fontSize: 22),
      titleMedium: TextStyle(color: _darkTextColor, fontWeight: FontWeight.w500, fontSize: 18),
      titleSmall: TextStyle(color: _darkSubTextColor, fontWeight: FontWeight.w500, fontSize: 14),
      bodyLarge: TextStyle(color: _darkTextColor, fontSize: 16),
      bodyMedium: TextStyle(color: _darkSubTextColor, fontSize: 14),
      bodySmall: TextStyle(color: Colors.white54, fontSize: 12),
      labelLarge: TextStyle(color: _darkTextColor, fontSize: 14, fontWeight: FontWeight.w500),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: _darkCardColor,
      hintStyle: const TextStyle(color: Colors.white38),
      labelStyle: const TextStyle(color: _darkSubTextColor),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: _primaryColor, width: 2),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: _primaryColor,
        foregroundColor: _darkTextColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25),
        ),
        padding: const EdgeInsets.symmetric(vertical: 16),
        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    ),
  );
}

/// Builds the light theme for the application.
ThemeData buildLightTheme() {
  return ThemeData(
    brightness: Brightness.light,
    primaryColor: _primaryColor,
    scaffoldBackgroundColor: _lightBackgroundColor,
    cardColor: _lightCardColor,
    dialogBackgroundColor: _lightCardColor,
    canvasColor: _lightCardColor,
    fontFamily: 'Poppins',
    iconTheme: const IconThemeData(color: _lightSubTextColor),
    appBarTheme: const AppBarTheme(
        backgroundColor: _lightBackgroundColor,
        elevation: 0,
        iconTheme: IconThemeData(color: _lightTextColor),
        titleTextStyle: TextStyle(color: _lightTextColor, fontSize: 20, fontWeight: FontWeight.bold)
    ),
    textTheme: const TextTheme(
      displayLarge: TextStyle(color: _lightTextColor, fontSize: 57),
      displayMedium: TextStyle(color: _lightTextColor, fontSize: 45),
      displaySmall: TextStyle(color: _lightTextColor, fontSize: 36),
      headlineLarge: TextStyle(color: _lightTextColor, fontSize: 32, fontWeight: FontWeight.bold),
      headlineMedium: TextStyle(color: _lightTextColor, fontSize: 28, fontWeight: FontWeight.bold),
      headlineSmall: TextStyle(color: _lightTextColor, fontSize: 24, fontWeight: FontWeight.bold),
      titleLarge: TextStyle(color: _lightTextColor, fontWeight: FontWeight.bold, fontSize: 22),
      titleMedium: TextStyle(color: _lightTextColor, fontWeight: FontWeight.w500, fontSize: 18),
      titleSmall: TextStyle(color: _lightSubTextColor, fontWeight: FontWeight.w500, fontSize: 14),
      bodyLarge: TextStyle(color: _lightTextColor, fontSize: 16),
      bodyMedium: TextStyle(color: _lightSubTextColor, fontSize: 14),
      bodySmall: TextStyle(color: Colors.black54, fontSize: 12),
      labelLarge: TextStyle(color: _lightTextColor, fontSize: 14, fontWeight: FontWeight.w500),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: _lightCardColor,
      hintStyle: const TextStyle(color: Colors.black38),
      labelStyle: const TextStyle(color: _lightSubTextColor),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: _primaryColor, width: 2),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: _primaryColor,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25),
        ),
        padding: const EdgeInsets.symmetric(vertical: 16),
        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    ),
  );
}
