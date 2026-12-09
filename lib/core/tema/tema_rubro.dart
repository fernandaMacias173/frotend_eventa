// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../logica/apariencia.dart';
import '../../logica/perfil_rubro.dart';
import 'colores.dart';
import 'paleta_rubro.dart';

/// Ambiente visual por rubro en Catálogo, Cotizador y Clientes (19.7).
/// Solo paleta 19.3 con transparencias: un tinte pastel de fondo para que
/// las tarjetas blancas resalten y una marca de agua iconográfica muy tenue.
/// Coral y Ámbar no se usan como decoración.
class TemaRubro {
  const TemaRubro._({required this.estilo, required this.acento, required this.icono, required this.iconoSecundario});

  /// Opacidad del tinte sobre el fondo base (claro / oscuro).
  static const tinteClaro = 0.07;
  static const tinteOscuro = 0.10;

  /// Opacidad de la marca de agua: nunca compite con textos ni precios.
  static const opacidadMarca = 0.06;

  final EstiloRubro estilo;

  /// Acento de la paleta para el tinte (Lila suave o Menta).
  final Color acento;

  /// Ícono principal y secundario de la marca de agua.
  final IconData icono;
  final IconData iconoSecundario;

  /// [estilo] decide el color (el del rubro o el que el dueño eligió en
  /// Apariencia); [rubro] decide los íconos.
  factory TemaRubro.de(EstiloRubro estilo, String rubro) {
    final paleta = PaletaRubro.de(estilo);
    final acento = paleta.acentoA == ColoresEventa.primario ? paleta.acentoB : paleta.acentoA;
    final (icono, segundo) = switch (PerfilRubro.tipoDe(rubro)) {
      TipoRubro.mobiliario => (Icons.chair_outlined, Icons.deck_outlined),
      TipoRubro.reposteria => (Icons.cake_outlined, Icons.bakery_dining_outlined),
      TipoRubro.catering => (Icons.room_service_outlined, Icons.restaurant_outlined),
      TipoRubro.decoracion => (Icons.local_florist_outlined, Icons.celebration_outlined),
      TipoRubro.otro => switch (estilo) {
          EstiloRubro.dulce => (Icons.cake_outlined, Icons.icecream_outlined),
          EstiloRubro.ritmo => (Icons.graphic_eq, Icons.lightbulb_outline),
          EstiloRubro.floral => (Icons.local_florist_outlined, Icons.celebration_outlined),
          EstiloRubro.geometrico => (Icons.chair_outlined, Icons.deck_outlined),
          EstiloRubro.calido => (Icons.celebration_outlined, Icons.auto_awesome_outlined),
        },
    };
    return TemaRubro._(estilo: estilo, acento: acento, icono: icono, iconoSecundario: segundo);
  }

  /// Fondo de pantalla: [base] (Blanco humo o Azul noche) con un velo del acento.
  Color fondo({required Color base, required bool oscuro}) =>
      Color.alphaBlend(acento.withValues(alpha: oscuro ? tinteOscuro : tinteClaro), base);

  /// Color de la marca de agua (Azul noche en claro, Blanco en oscuro).
  Color marca({required bool oscuro}) =>
      (oscuro ? ColoresEventa.superficie : ColoresEventa.primario).withValues(alpha: opacidadMarca);

  /// Marco de un artículo sin foto: degradado muy suave del acento.
  LinearGradient marcoSinFoto({required Color base}) => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color.alphaBlend(acento.withValues(alpha: 0.22), base), base],
      );
}
