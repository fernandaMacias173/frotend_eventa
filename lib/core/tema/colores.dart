// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

/// Paleta de colores de EventaFlex (DERCAS 19.2-19.3).
/// Definida una sola vez aqui. Prohibido escribir codigos de color sueltos.
class ColoresEventa {
  ColoresEventa._();

  // Primario
  static const Color primario = Color(0xFF23205E); // Azul noche
  // Secundario
  static const Color secundario = Color(0xFFB79CED); // Lila suave
  // Terciario
  static const Color terciario = Color(0xFF8FD6B4); // Menta
  // Fondo
  static const Color fondo = Color(0xFFF4F4F6); // Blanco humo
  // Superficie
  static const Color superficie = Color(0xFFFFFFFF); // Blanco
  // Solo animacion del logo
  static const Color lilaFuerte = Color(0xFF8B6FE8); // Centro de la explosion
  // Estado Amarillo (calendario)
  static const Color ambar = Color(0xFFF5C84C); // Ocupacion 80-99 %
  // Estado Rojo (calendario y errores)
  static const Color coral = Color(0xFFE4606D); // Fecha bloqueada, errores

  // Texto sobre fondos claros (lila, menta, ambar, coral) es siempre primario.
  // Texto blanco solo sobre primario.
}
