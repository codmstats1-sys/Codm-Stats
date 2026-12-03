import 'package:flutter/material.dart';

/// Paleta extraída da camada global final do index.html oficial.
/// Não substituir por verde nem por cores presumidas.
abstract final class CodmColors {
  static const background = Color(0xFF030A11);
  static const panel = Color(0xFF071522);
  static const panel2 = Color(0xFF0B2030);
  static const line = Color(0xFF15506A);
  static const text = Color(0xFFEFFAFF);
  static const muted = Color(0xFF9BB8C8);
  static const accent = Color(0xFF00DFFF);
  static const blue = Color(0xFF00BCE9);

  // Cores semânticas usadas nos indicadores dos cartões de mapas.
  static const bad = Color(0xFFFF294F);
  static const medium = Color(0xFFFFD52A);
  static const good = Color(0xFF00EF83);
  static const noData = Color(0xFF64748B);
}

abstract final class CodmTheme {
  static ThemeData get dark {
    final scheme = const ColorScheme(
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
        titleTextStyle: TextStyle(
          color: CodmColors.text,
          fontSize: 18,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.1,
        ),
      ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: CodmColors.text),
        bodyMedium: TextStyle(color: CodmColors.text),
        bodySmall: TextStyle(color: CodmColors.muted),
        titleLarge: TextStyle(
          color: CodmColors.text,
          fontWeight: FontWeight.w800,
        ),
        titleMedium: TextStyle(
          color: CodmColors.text,
          fontWeight: FontWeight.w700,
        ),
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
