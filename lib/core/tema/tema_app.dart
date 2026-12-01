// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import 'colores.dart';

/// Tema de la app EventaFlex (DERCAS 19).
class TemaEventa {
  TemaEventa._();

  static ThemeData get claro {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: ColoresEventa.primario,
        primary: ColoresEventa.primario,
        secondary: ColoresEventa.secundario,
        tertiary: ColoresEventa.terciario,
        surface: ColoresEventa.superficie,
        error: ColoresEventa.coral,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: ColoresEventa.fondo,
      fontFamily: 'Montserrat',
    );

    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: ColoresEventa.primario,
        foregroundColor: ColoresEventa.superficie,
        centerTitle: true,
        elevation: 0,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: ColoresEventa.primario,
          foregroundColor: ColoresEventa.superficie,
          textStyle: const TextStyle(
            fontFamily: 'Montserrat',
            fontWeight: FontWeight.w600,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ColoresEventa.primario,
          side: const BorderSide(color: ColoresEventa.primario),
          textStyle: const TextStyle(
            fontFamily: 'Montserrat',
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: ColoresEventa.primario,
          textStyle: const TextStyle(fontFamily: 'Montserrat'),
        ),
      ),
      cardTheme: CardThemeData(
        color: ColoresEventa.superficie,
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ColoresEventa.superficie,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: ColoresEventa.secundario),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: ColoresEventa.primario, width: 2),
        ),
      ),
    );
  }
}
