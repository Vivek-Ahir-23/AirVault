
import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData industrialTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: const Color(0xFFF2F3F4),
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF37474F),
      brightness: Brightness.light,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF263238),
      foregroundColor: Colors.white,
    ),
  );
}
