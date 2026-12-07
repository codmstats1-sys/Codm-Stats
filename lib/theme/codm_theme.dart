import 'package:flutter/material.dart';

/// Paleta extraída da camada global final do index.html oficial.
/// Não substituir por verde nem por cores presumidas.
abstract final class CodmColors {
  // Paleta oficial extraída do tema final do HTML enviado pelo usuário.
  static const background = Color(0xFF020805);
  static const panel = Color(0xFF06110A);
  static const panel2 = Color(0xFF09170D);
  static const line = Color(0xFF124D27);
  static const ringTrack = Color(0xFF20362A);
  static const goalTrack = Color(0xFF1B3527);
  static const text = Color(0xFFF2FFF5);
  static const muted = Color(0xFFA0B8A7);
  static const accent = Color(0xFF00F044);
  static const blue = Color(0xFF58A6FF);

  // Faixas oficiais dos indicadores do Perfil.
  static const bad = Color(0xFFC62828);
  static const medium = Color(0xFFFFD600);
  static const good = Color(0xFF00CB53);
  static const loss = Color(0xFFFF5264);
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
