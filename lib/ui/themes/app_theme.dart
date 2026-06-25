import 'package:flutter/material.dart';

class AppTheme {
  // Theme Colors
  static const Color darkBackground = Color(0xFF0F172A); // Slate 900
  static const Color cardBg = Color(0xFF1E293B); // Slate 800
  static const Color accentNeonGreen = Color(0xFF10B981); // Emerald 500
  static const Color accentNeonCyan = Color(0xFF06B6D4); // Cyan 500
  static const Color activeOrange = Color(0xFFF97316); // Orange 500
  
  static const Color textMain = Colors.white;
  static const Color textMuted = Color(0xFF94A3B8); // Slate 400

  // Gradient definitions
  static const LinearGradient neonGreenCyan = LinearGradient(
    colors: [accentNeonGreen, accentNeonCyan],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cyberPunk = LinearGradient(
    colors: [Color(0xFFEC4899), Color(0xFF8B5CF6)], // Pink 500 to Violet 500
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static ThemeData get darkTheme {
    return ThemeData.dark().copyWith(
      scaffoldBackgroundColor: darkBackground,
      cardColor: cardBg,
      primaryColor: accentNeonGreen,
      colorScheme: const ColorScheme.dark().copyWith(
        primary: accentNeonGreen,
        secondary: accentNeonCyan,
        background: darkBackground,
        surface: cardBg,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      buttonTheme: const ButtonThemeData(
        buttonColor: accentNeonGreen,
        textTheme: ButtonTextTheme.primary,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accentNeonGreen,
          foregroundColor: Colors.white,
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        ),
      ),
    );
  }
}
