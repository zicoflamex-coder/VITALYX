import 'package:flutter/material.dart';

class AppTheme {
  static const Color navy = Color(0xFF142A43);
  static const Color panel = Color(0xFFFFFFFF);
  static const Color cyan = Color(0xFF42B9EE);
  static const Color blue = Color(0xFF398DE0);
  static const Color canvas = Color(0xFFF3F8FD);
  static const Color ink = Color(0xFF17324D);
  static const Color muted = Color(0xFF71869A);

  static ThemeData get light => ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: canvas,
    colorScheme: ColorScheme.fromSeed(
      seedColor: blue,
      brightness: Brightness.light,
      primary: blue,
      secondary: cyan,
      surface: Colors.white,
      onSurface: ink,
    ),
    textTheme: const TextTheme(
      headlineMedium: TextStyle(color: ink, fontWeight: FontWeight.w800),
      titleLarge: TextStyle(color: ink, fontWeight: FontWeight.w700),
      titleMedium: TextStyle(color: ink, fontWeight: FontWeight.w700),
      bodyLarge: TextStyle(color: ink),
      bodyMedium: TextStyle(color: muted),
      bodySmall: TextStyle(color: muted),
    ),
    cardTheme: CardThemeData(
      color: Colors.white.withValues(alpha: .82),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: blue.withValues(alpha: .09)),
      ),
      margin: EdgeInsets.zero,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: canvas,
      foregroundColor: ink,
      centerTitle: false,
      elevation: 0,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white.withValues(alpha: .94),
      indicatorColor: cyan.withValues(alpha: .18),
      labelTextStyle: WidgetStateProperty.all(
        const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: ink),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFFF7FAFD),
      hintStyle: const TextStyle(color: muted),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: blue.withValues(alpha: .12)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: blue.withValues(alpha: .12)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: blue, width: 1.4),
      ),
    ),
  );

  static ThemeData get dark => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: const Color(0xFF0D1827),
    colorScheme: const ColorScheme.dark(
      primary: cyan,
      secondary: blue,
      surface: Color(0xFF17283D),
    ),
    cardTheme: CardThemeData(
      color: const Color(0xFF17283D).withValues(alpha: .92),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      margin: EdgeInsets.zero,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF0D1827),
      foregroundColor: Colors.white,
      centerTitle: false,
    ),
  );
}
