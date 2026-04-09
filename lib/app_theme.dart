import 'package:flutter/material.dart';

class AppTheme {
  static const Color primary = Color(0xFF5ABCB9);
  static const Color primaryLight = Color(0xFF8EDAD7);

  static const Color background = Color(0xFFF8F9FA);
  static const Color surface = Colors.white;

  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textMuted = Color(0xFF9CA3AF);

  static const Color error = Colors.red;
  static const Color errorContainer = Color(0xFFFFE5E5);

  static const Color outline = Color(0xFFE5E7EB);

  static const Color secondaryContainer = Color(0xFFE0F7F6);

  static List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Colors.black.withAlpha(20),
      blurRadius: 10,
      offset: Offset(0, 4),
    ),
  ];

  static ThemeData lightTheme = ThemeData(
    scaffoldBackgroundColor: background,
    colorScheme: ColorScheme.fromSeed(seedColor: primary),
    useMaterial3: true,
  );

  static ThemeData darkTheme = ThemeData.dark();
}