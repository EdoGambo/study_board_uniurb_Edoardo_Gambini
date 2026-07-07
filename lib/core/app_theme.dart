import 'package:flutter/material.dart';

import 'app_colors.dart';

// Definisce il tema grafico globale dell'app.
class AppTheme {
  static final light = ThemeData(
    // Abilita i componenti Material 3.
    useMaterial3: true,

    // Imposta il colore di sfondo principale.
    scaffoldBackgroundColor: AppColors.bg,

    // Genera lo schema colori a partire dal colore primario.
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
    ),

    // Personalizza l'aspetto delle AppBar.
    appBarTheme: const AppBarTheme(
      elevation: 0,
      centerTitle: false,
      backgroundColor: AppColors.bg,
      foregroundColor: AppColors.text,
    ),

    // Applica uno stile comune ai campi di input.
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: _inputBorder(),
      enabledBorder: _inputBorder(),
      focusedBorder: _inputBorder(AppColors.primary, 1.6),
    ),
  );

  // Crea il bordo riutilizzato nei campi di input.
  static OutlineInputBorder _inputBorder([
    Color color = AppColors.border,
    double width = 1,
  ]) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}