import 'package:flutter/material.dart';

class DivineTheme {
  static const blue = Color(0xFF0E2A47);
  static const deepBlue = Color(0xFF071728);
  static const gold = Color(0xFFFFC857);
  static const saffron = Color(0xFFE88D2A);
  static const ivory = Color(0xFFFFF9E8);

  static ThemeData theme() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: gold,
        brightness: Brightness.dark,
        primary: gold,
        secondary: saffron,
        surface: blue,
      ),
      scaffoldBackgroundColor: deepBlue,
      fontFamily: 'Roboto',
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: blue.withValues(alpha: 0.82),
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}
