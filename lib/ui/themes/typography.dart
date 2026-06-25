import 'package:flutter/material.dart';
import 'app_theme.dart';

class AppTypography {
  // Headings
  static const TextStyle titleHuge = TextStyle(
    fontFamily: 'Roboto', // standard sans-serif in Android/iOS/Web
    fontSize: 32,
    fontWeight: FontWeight.black,
    letterSpacing: 1.5,
    color: AppTheme.textMain,
  );

  static const TextStyle titleMedium = TextStyle(
    fontFamily: 'Roboto',
    fontSize: 22,
    fontWeight: FontWeight.bold,
    letterSpacing: 1.0,
    color: AppTheme.textMain,
  );

  static const TextStyle headerSport = TextStyle(
    fontFamily: 'Roboto',
    fontSize: 18,
    fontWeight: FontWeight.w900,
    fontStyle: FontStyle.italic,
    letterSpacing: 0.8,
    color: AppTheme.textMain,
  );

  // Body
  static const TextStyle bodyMain = TextStyle(
    fontFamily: 'Roboto',
    fontSize: 15,
    fontWeight: FontWeight.normal,
    color: AppTheme.textMain,
  );

  static const TextStyle bodyMuted = TextStyle(
    fontFamily: 'Roboto',
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: AppTheme.textMuted,
  );

  // Stats / Numbers
  static const TextStyle digitLarge = TextStyle(
    fontFamily: 'Courier', // Monospace for numbers like match timers or scores
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: AppTheme.textMain,
  );

  static const TextStyle digitMedium = TextStyle(
    fontFamily: 'Courier',
    fontSize: 20,
    fontWeight: FontWeight.bold,
    color: AppTheme.textMain,
  );
}
