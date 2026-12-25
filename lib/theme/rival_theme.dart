import 'package:flutter/material.dart';

/// Tokens extraídos da camada global FINAL do HTML oficial.
abstract final class RivalColors {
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
  static const loss = Color(0xFFFF416C);
  static const noData = Color(0xFF64748B);
}

abstract final class RivalTheme {
  static ThemeData get dark {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: RivalColors.accent,
      onPrimary: RivalColors.background,
      secondary: RivalColors.blue,
      onSecondary: RivalColors.background,
      error: RivalColors.bad,
      onError: RivalColors.text,
      surface: RivalColors.panel,
      onSurface: RivalColors.text,
    );
    return ThemeData(
      useMaterial3: false,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: RivalColors.background,
      canvasColor: RivalColors.background,
      dividerColor: RivalColors.line,
      cardColor: RivalColors.panel,
      appBarTheme: const AppBarTheme(
        backgroundColor: RivalColors.background,
        foregroundColor: RivalColors.text,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(color: RivalColors.text, fontSize: 18,
          fontWeight: FontWeight.w800, letterSpacing: 1.1),
      ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: RivalColors.text),
        bodyMedium: TextStyle(color: RivalColors.text),
        bodySmall: TextStyle(color: RivalColors.muted),
        titleLarge: TextStyle(color: RivalColors.text, fontWeight: FontWeight.w800),
        titleMedium: TextStyle(color: RivalColors.text, fontWeight: FontWeight.w700),
      ),
      iconTheme: const IconThemeData(color: RivalColors.muted),
      cardTheme: const CardThemeData(
        color: RivalColors.panel,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: RivalColors.panel,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      popupMenuTheme: const PopupMenuThemeData(
        color: RivalColors.panel2,
        surfaceTintColor: Colors.transparent,
      ),
      expansionTileTheme: const ExpansionTileThemeData(
        backgroundColor: Colors.transparent,
        collapsedBackgroundColor: Colors.transparent,
        iconColor: RivalColors.accent,
        collapsedIconColor: RivalColors.muted,
        textColor: RivalColors.text,
        collapsedTextColor: RivalColors.text,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: RivalColors.panel2,
        labelStyle: const TextStyle(color: RivalColors.muted),
        hintStyle: const TextStyle(color: RivalColors.muted),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
          borderSide: BorderSide(color: RivalColors.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
          borderSide: BorderSide(color: RivalColors.accent, width: 1.2),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
          borderSide: BorderSide(color: RivalColors.line),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: RivalColors.background,
        selectedItemColor: RivalColors.accent,
        unselectedItemColor: RivalColors.text,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
    );
  }
}
