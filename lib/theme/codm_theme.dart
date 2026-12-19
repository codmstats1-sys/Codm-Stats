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
  // Cores-base dos indicadores gerais, preservadas para os demais componentes.
  static const indicatorBad = Color(0xFFC62828);
  static const indicatorMedium = Color(0xFFFFD600);
  static const indicatorGood = Color(0xFF00CB53);
  // Tons clareados exclusivos dos três anéis do Perfil (KD, KD de Impacto e vitórias).
  static const profileRingBad = Color(0xFFEF5350);
  static const profileRingMedium = Color(0xFFFFE066);
  static const profileRingGood = Color(0xFF39D98A);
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
      cardTheme: const CardThemeData(
        color: CodmColors.panel,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: CodmColors.panel,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      popupMenuTheme: const PopupMenuThemeData(
        color: CodmColors.panel2,
        surfaceTintColor: Colors.transparent,
      ),
      expansionTileTheme: const ExpansionTileThemeData(
        backgroundColor: Colors.transparent,
        collapsedBackgroundColor: Colors.transparent,
        iconColor: CodmColors.accent,
        collapsedIconColor: CodmColors.muted,
        textColor: CodmColors.text,
        collapsedTextColor: CodmColors.text,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: CodmColors.panel2,
        labelStyle: const TextStyle(color: CodmColors.muted),
        hintStyle: const TextStyle(color: CodmColors.muted),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
          borderSide: BorderSide(color: CodmColors.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
          borderSide: BorderSide(color: CodmColors.accent, width: 1.2),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
          borderSide: BorderSide(color: CodmColors.line),
        ),
      ),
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
