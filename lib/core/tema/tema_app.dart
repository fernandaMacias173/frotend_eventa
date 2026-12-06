// Compatibilidad con F0: material_ui aun no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'colores.dart';
import 'medidas.dart';

/// Tokens explícitos: no se generan tonos Material ajenos al DERCAS 19.
/// El modo oscuro (v2.14) usa la misma paleta: fondo y tarjetas en Azul
/// noche, texto blanco y acentos en Lila suave; Menta, Ámbar y Coral
/// conservan su significado con texto Azul noche encima.
class TemaEventa {
  TemaEventa._();

  static ThemeData get claro => _construir(Brightness.light);
  static ThemeData get oscuro => _construir(Brightness.dark);

  static ThemeData _construir(Brightness brillo) {
    final o = brillo == Brightness.dark;
    const p = ColoresEventa.primario;
    const l = ColoresEventa.secundario;
    const m = ColoresEventa.terciario;
    const b = ColoresEventa.superficie;
    const f = ColoresEventa.fondo;
    final texto = o ? b : p;
    final acento = o ? l : p; // botones principales y foco
    final fondo = o ? p : f;
    final tarjeta = o ? p : b;
    final bordeSuave = o ? l.withValues(alpha: 0.4) : f;

    final esquema = ColorScheme(
      brightness: brillo,
      primary: acento,
      onPrimary: o ? p : b,
      primaryContainer: l,
      onPrimaryContainer: p,
      primaryFixed: l,
      primaryFixedDim: l,
      onPrimaryFixed: p,
      onPrimaryFixedVariant: p,
      secondary: l,
      onSecondary: p,
      secondaryContainer: l,
      onSecondaryContainer: p,
      secondaryFixed: l,
      secondaryFixedDim: l,
      onSecondaryFixed: p,
      onSecondaryFixedVariant: p,
      tertiary: m,
      onTertiary: p,
      tertiaryContainer: m,
      onTertiaryContainer: p,
      tertiaryFixed: m,
      tertiaryFixedDim: m,
      onTertiaryFixed: p,
      onTertiaryFixedVariant: p,
      error: ColoresEventa.coral,
      onError: p,
      errorContainer: ColoresEventa.coral,
      onErrorContainer: p,
      surface: tarjeta,
      onSurface: texto,
      surfaceDim: fondo,
      surfaceBright: tarjeta,
      surfaceContainerLowest: tarjeta,
      surfaceContainerLow: fondo,
      surfaceContainer: fondo,
      surfaceContainerHigh: fondo,
      surfaceContainerHighest: fondo,
      onSurfaceVariant: texto,
      outline: o ? l : p,
      outlineVariant: o ? bordeSuave : l,
      shadow: p,
      scrim: p,
      inverseSurface: o ? b : p,
      onInverseSurface: o ? p : b,
      inversePrimary: o ? p : l,
      surfaceTint: tarjeta,
    );
    final base = ThemeData(
      useMaterial3: true,
      brightness: brillo,
      colorScheme: esquema,
      scaffoldBackgroundColor: fondo,
      fontFamily: 'Montserrat',
    );
    const textoBoton = TextStyle(fontFamily: 'Montserrat', fontSize: 16, fontWeight: FontWeight.w600);
    final borde = OutlineInputBorder(
      borderRadius: BorderRadius.circular(Medidas.radioControl),
      borderSide: BorderSide(color: o ? l : p),
    );
    return base.copyWith(
      textTheme: base.textTheme
          .apply(bodyColor: texto, displayColor: texto)
          .copyWith(
            headlineSmall: TextStyle(fontFamily: 'Montserrat', fontSize: 28, fontWeight: FontWeight.w700, color: texto),
            bodyLarge: TextStyle(fontFamily: 'Montserrat', fontSize: 16, height: 1.5, color: texto),
            bodyMedium: TextStyle(fontFamily: 'Montserrat', fontSize: 14, height: 1.5, color: texto),
          ),
      iconTheme: IconThemeData(color: texto),
      cardTheme: CardThemeData(
        color: tarjeta,
        surfaceTintColor: tarjeta,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Medidas.radioTarjeta),
          side: BorderSide(color: bordeSuave),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Medidas.radioChip)),
        side: BorderSide(color: o ? l.withValues(alpha: 0.6) : l),
        selectedColor: l,
        checkmarkColor: p,
        // Sobre Lila (seleccionado) el texto es Azul noche; si no, el del tema.
        labelStyle: TextStyle(
          fontFamily: 'Montserrat',
          color: WidgetStateColor.resolveWith((s) => s.contains(WidgetState.selected) ? p : texto),
        ),
      ),
      dividerTheme: DividerThemeData(color: o ? l.withValues(alpha: 0.4) : l),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: tarjeta,
        surfaceTintColor: tarjeta,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(Medidas.radioHoja))),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: tarjeta,
        surfaceTintColor: tarjeta,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Medidas.radioHoja)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(48, 52),
          elevation: 0,
          backgroundColor: acento,
          foregroundColor: o ? p : b,
          disabledBackgroundColor: o ? l.withValues(alpha: 0.25) : f,
          disabledForegroundColor: texto,
          textStyle: textoBoton,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Medidas.radioControl)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Medidas.radioControl)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          foregroundColor: texto,
          side: BorderSide(color: o ? l : p),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Medidas.radioControl)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          foregroundColor: o ? l : p,
          textStyle: textoBoton,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(minimumSize: const Size(48, 48), foregroundColor: texto),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (estados) => estados.contains(WidgetState.selected) ? l : tarjeta,
        ),
        checkColor: const WidgetStatePropertyAll(p),
        side: BorderSide(color: texto, width: 2),
        materialTapTargetSize: MaterialTapTargetSize.padded,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? p : (o ? l : p)),
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? m : tarjeta),
        trackOutlineColor: WidgetStatePropertyAll(o ? l : p),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: tarjeta,
        border: borde,
        enabledBorder: borde,
        focusedBorder: borde.copyWith(borderSide: BorderSide(color: acento, width: 2)),
        errorBorder: borde.copyWith(borderSide: const BorderSide(color: ColoresEventa.coral, width: 2)),
        focusedErrorBorder: borde.copyWith(borderSide: const BorderSide(color: ColoresEventa.coral, width: 2)),
        labelStyle: TextStyle(fontSize: 16, color: texto),
        // InputDecorator escala la etiqueta flotante a 0,75: queda en 15 sp.
        floatingLabelStyle: TextStyle(fontSize: 20, color: texto),
        hintStyle: TextStyle(color: texto.withValues(alpha: 0.7)),
        helperStyle: TextStyle(color: texto),
        counterStyle: TextStyle(color: texto),
        errorStyle: TextStyle(fontSize: 14, color: texto),
        errorMaxLines: 4,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      ),
    );
  }
}
