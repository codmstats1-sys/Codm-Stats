import 'package:flutter/material.dart';

/// Tokens extraídos da camada global FINAL do HTML oficial.
abstract final class CodmColors {
  static const background = Color(0xFF030A11);
  static const panel = Color(0xFF071522);
  static const panel2 = Color(0xFF0B2030);
  static const line = Color(0xFF15506A);
  static const ringTrack = Color(0xFF17364A);
  static const goalTrack = Color(0xFF15384A);
  static const text = Color(0xFFEFFAFF);
  static const muted = Color(0xFF9BB8C8);
  static const accent = Color(0xFF00DFFF);
  static const blue = Color(0xFF00BCE9);
  static const bad = Color(0xFFFF294F);
  static const medium = Color(0xFFFFD52A);
  static const good = Color(0xFF00EF83);
  // Cores literais usadas pelos três anéis de desempenho no HTML oficial.
  static const indicatorBad = Color(0xFFC62828);
  static const indicatorMedium = Color(0xFFFFD600);
  static const indicatorGood = Color(0xFF00CB53);
  static const loss = Color(0xFFFF416C);
  static const noData = Color(0xFF64748B);
}

abstract final class CodmTheme {
  static ThemeData get dark {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: CodmColors.accent,
      onPrimary: CodmColors.background,
      secondary: CodmColors.blue,
      onSecondary: CodmColors.background,
      error: CodmColors.bad,
      onError: CodmColors.text,
      surface: CodmColors.panel,
      onSurface: CodmColors.text,
    );
    return ThemeData(
      useMaterial3: false,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: CodmColors.background,
      canvasColor: CodmColors.background,
      dividerColor: CodmColors.line,
      cardColor: CodmColors.panel,
      appBarTheme: const AppBarTheme(
        backgroundColor: CodmColors.background,
        foregroundColor: CodmColors.text,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(color: CodmColors.text, fontSize: 18,
          fontWeight: FontWeight.w800, letterSpacing: 1.1),
      ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: CodmColors.text),
        bodyMedium: TextStyle(color: CodmColors.text),
        bodySmall: TextStyle(color: CodmColors.muted),
        titleLarge: TextStyle(color: CodmColors.text, fontWeight: FontWeight.w800),
        titleMedium: TextStyle(color: CodmColors.text, fontWeight: FontWeight.w700),
      ),
      iconTheme: const IconThemeData(color: CodmColors.muted),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: CodmColors.background,
        selectedItemColor: CodmColors.accent,
        unselectedItemColor: CodmColors.text,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
    );
  }
}
