// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'colores.dart';

/// Colores según el modo claro u oscuro, siempre de la paleta oficial.
/// Las pastillas de estado (Menta, Ámbar, Coral, Lila) no cambian: llevan
/// su propio fondo y texto Azul noche en ambos modos.
extension ColoresContexto on BuildContext {
  bool get modoOscuro => Theme.of(this).brightness == Brightness.dark;

  /// Texto e íconos sobre el fondo o sobre una tarjeta.
  Color get colorTexto => modoOscuro ? ColoresEventa.superficie : ColoresEventa.primario;

  Color get colorTarjeta => modoOscuro ? ColoresEventa.primario : ColoresEventa.superficie;

  /// Relleno suave para bloques secundarios y marcadores sin foto.
  Color get colorSuave =>
      modoOscuro ? ColoresEventa.secundario.withValues(alpha: 0.16) : ColoresEventa.fondo;

  /// Borde fino de tarjetas y bloques.
  Color get colorBorde =>
      modoOscuro ? ColoresEventa.secundario.withValues(alpha: 0.4) : ColoresEventa.fondo;
}
