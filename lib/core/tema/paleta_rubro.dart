// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../logica/apariencia.dart';
import 'colores.dart';

/// Combinación de la paleta oficial para cada estilo de rubro (v2.14). No
/// hay códigos nuevos: cambian los acentos y su intensidad. Coral y Ámbar
/// quedan fuera de la decoración para no confundirse con gastos y alertas.
class PaletaRubro {
  const PaletaRubro._(this.acentoA, this.acentoB, this.destello);

  /// Orbe y partículas principales.
  final Color acentoA;

  /// Orbe y partículas secundarias.
  final Color acentoB;

  /// Brillos pequeños.
  final Color destello;

  static PaletaRubro de(EstiloRubro e) => switch (e) {
        EstiloRubro.dulce => const PaletaRubro._(ColoresEventa.secundario, ColoresEventa.terciario, ColoresEventa.superficie),
        EstiloRubro.ritmo => const PaletaRubro._(ColoresEventa.secundario, ColoresEventa.primario, ColoresEventa.terciario),
        EstiloRubro.floral => const PaletaRubro._(ColoresEventa.secundario, ColoresEventa.superficie, ColoresEventa.terciario),
        EstiloRubro.geometrico => const PaletaRubro._(ColoresEventa.terciario, ColoresEventa.primario, ColoresEventa.secundario),
        EstiloRubro.calido => const PaletaRubro._(ColoresEventa.terciario, ColoresEventa.secundario, ColoresEventa.superficie),
      };

  /// Degradado de las tarjetas con profundidad: base de tarjeta y un
  /// velo del acento en la esquina, para que el texto siga legible.
  LinearGradient degradado({required bool oscuro}) {
    final base = oscuro ? ColoresEventa.primario : ColoresEventa.superficie;
    final velo = acentoA == ColoresEventa.primario ? acentoB : acentoA;
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [velo.withValues(alpha: oscuro ? 0.28 : 0.38), base, base],
      stops: const [0, 0.55, 1],
    );
  }

  /// Sombra coloreada suave (no en modo oscuro: ahí manda el borde).
  List<BoxShadow> sombra({required bool oscuro}) => oscuro
      ? const []
      : [BoxShadow(color: (acentoA == ColoresEventa.primario ? acentoB : acentoA).withValues(alpha: 0.35), blurRadius: 18, offset: const Offset(0, 8))];
}
