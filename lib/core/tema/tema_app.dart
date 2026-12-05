// Compatibilidad con F0: material_ui aun no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'colores.dart';

/// Tokens explicitos: no generar tonos Material ajenos al DERCAS 19.
class TemaEventa {
  TemaEventa._();

  static ThemeData get claro {
    const esquema = ColorScheme(
      brightness: Brightness.light,
      primary: ColoresEventa.primario,
      onPrimary: ColoresEventa.superficie,
      primaryContainer: ColoresEventa.secundario,
      onPrimaryContainer: ColoresEventa.primario,
      primaryFixed: ColoresEventa.secundario,
      primaryFixedDim: ColoresEventa.secundario,
      onPrimaryFixed: ColoresEventa.primario,
      onPrimaryFixedVariant: ColoresEventa.primario,
      secondary: ColoresEventa.secundario,
      onSecondary: ColoresEventa.primario,
      secondaryContainer: ColoresEventa.secundario,
      onSecondaryContainer: ColoresEventa.primario,
      secondaryFixed: ColoresEventa.secundario,
      secondaryFixedDim: ColoresEventa.secundario,
      onSecondaryFixed: ColoresEventa.primario,
      onSecondaryFixedVariant: ColoresEventa.primario,
      tertiary: ColoresEventa.terciario,
      onTertiary: ColoresEventa.primario,
      tertiaryContainer: ColoresEventa.terciario,
      onTertiaryContainer: ColoresEventa.primario,
      tertiaryFixed: ColoresEventa.terciario,
      tertiaryFixedDim: ColoresEventa.terciario,
      onTertiaryFixed: ColoresEventa.primario,
      onTertiaryFixedVariant: ColoresEventa.primario,
      error: ColoresEventa.coral,
      onError: ColoresEventa.primario,
      errorContainer: ColoresEventa.coral,
      onErrorContainer: ColoresEventa.primario,
      surface: ColoresEventa.superficie,
      onSurface: ColoresEventa.primario,
      surfaceDim: ColoresEventa.fondo,
      surfaceBright: ColoresEventa.superficie,
      surfaceContainerLowest: ColoresEventa.superficie,
      surfaceContainerLow: ColoresEventa.fondo,
      surfaceContainer: ColoresEventa.fondo,
      surfaceContainerHigh: ColoresEventa.fondo,
      surfaceContainerHighest: ColoresEventa.fondo,
      onSurfaceVariant: ColoresEventa.primario,
      outline: ColoresEventa.primario,
      outlineVariant: ColoresEventa.secundario,
      shadow: ColoresEventa.primario,
      scrim: ColoresEventa.primario,
      inverseSurface: ColoresEventa.primario,
      onInverseSurface: ColoresEventa.superficie,
      inversePrimary: ColoresEventa.secundario,
      surfaceTint: ColoresEventa.superficie,
    );
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: esquema,
      scaffoldBackgroundColor: ColoresEventa.fondo,
      fontFamily: 'Montserrat',
    );
    const textoBoton = TextStyle(
      fontFamily: 'Montserrat',
      fontSize: 16,
      fontWeight: FontWeight.w600,
    );
    final borde = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: ColoresEventa.primario),
    );
    return base.copyWith(
      textTheme: base.textTheme.copyWith(
        headlineSmall: const TextStyle(
          fontFamily: 'Montserrat',
          fontSize: 28,
          fontWeight: FontWeight.w700,
          color: ColoresEventa.primario,
        ),
        bodyLarge: const TextStyle(
          fontFamily: 'Montserrat',
          fontSize: 16,
          height: 1.5,
          color: ColoresEventa.primario,
        ),
        bodyMedium: const TextStyle(
          fontFamily: 'Montserrat',
          fontSize: 14,
          height: 1.5,
          color: ColoresEventa.primario,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(48, 52),
          elevation: 0,
          backgroundColor: ColoresEventa.primario,
          foregroundColor: ColoresEventa.superficie,
          disabledBackgroundColor: ColoresEventa.fondo,
          disabledForegroundColor: ColoresEventa.primario,
          textStyle: textoBoton,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          foregroundColor: ColoresEventa.primario,
          textStyle: textoBoton,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(48, 48),
          foregroundColor: ColoresEventa.primario,
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (estados) => estados.contains(WidgetState.selected)
              ? ColoresEventa.secundario
              : ColoresEventa.superficie,
        ),
        checkColor: const WidgetStatePropertyAll(ColoresEventa.primario),
        side: const BorderSide(color: ColoresEventa.primario, width: 2),
        materialTapTargetSize: MaterialTapTargetSize.padded,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ColoresEventa.superficie,
        border: borde,
        enabledBorder: borde,
        focusedBorder: borde.copyWith(
          borderSide: const BorderSide(color: ColoresEventa.primario, width: 2),
        ),
        errorBorder: borde.copyWith(
          borderSide: const BorderSide(color: ColoresEventa.coral, width: 2),
        ),
        focusedErrorBorder: borde.copyWith(
          borderSide: const BorderSide(color: ColoresEventa.coral, width: 2),
        ),
        labelStyle: const TextStyle(
          fontSize: 16,
          color: ColoresEventa.primario,
        ),
        floatingLabelStyle: const TextStyle(
          // InputDecorator escala la etiqueta flotante a 0,75: queda en 15 sp.
          fontSize: 20,
          color: ColoresEventa.primario,
        ),
        errorStyle: const TextStyle(
          fontSize: 14,
          color: ColoresEventa.primario,
        ),
        errorMaxLines: 4,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 20,
        ),
      ),
    );
  }
}
