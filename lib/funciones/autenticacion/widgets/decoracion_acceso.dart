// Compatibilidad con F0: material_ui aun no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/tema/colores.dart';

/// Campos redondeados del acceso. Al fallar la validación en vivo el campo se
/// tiñe de Coral suave (borde, ícono y fondo); el texto del error sigue en
/// Azul noche por la regla de legibilidad del DERCAS 19.3.
InputDecoration decoracionAcceso({
  required String etiqueta,
  required IconData icono,
  Widget? sufijo,
}) {
  OutlineInputBorder borde(Color color, double ancho) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(18),
    borderSide: BorderSide(color: color, width: ancho),
  );
  return InputDecoration(
    labelText: etiqueta,
    prefixIcon: Icon(icono),
    prefixIconColor: WidgetStateColor.resolveWith(
      (estados) => estados.contains(WidgetState.error)
          ? ColoresEventa.coral
          : ColoresEventa.primario,
    ),
    suffixIcon: sufijo,
    filled: true,
    fillColor: WidgetStateColor.resolveWith(
      (estados) => estados.contains(WidgetState.error)
          ? ColoresEventa.coral.withValues(alpha: 0.08)
          : ColoresEventa.fondo,
    ),
    border: borde(ColoresEventa.fondo, 1),
    enabledBorder: borde(ColoresEventa.fondo, 1),
    focusedBorder: borde(ColoresEventa.primario, 2),
    errorBorder: borde(ColoresEventa.coral, 1.5),
    focusedErrorBorder: borde(ColoresEventa.coral, 2),
  );
}
