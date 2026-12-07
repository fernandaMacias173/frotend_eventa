import '../apariencia.dart';

/// Cambio de apariencia pedido por voz o texto ("pon modo oscuro", "activa
/// las figuras de fondo"). Son preferencias del teléfono (DERCAS 19.7), no
/// datos del negocio: se aplican al instante, sin tarjeta de confirmación.
class CambioApariencia {
  const CambioApariencia({this.modo, this.animaciones, this.temporadaActiva});

  final ModoApariencia? modo;

  /// Figuras animadas del fondo (escena viva).
  final bool? animaciones;

  /// Detalles festivos (tema de temporada, 19.5).
  final bool? temporadaActiva;

  bool get vacio => modo == null && animaciones == null && temporadaActiva == null;

  /// Aplica el cambio sobre la apariencia actual.
  Apariencia sobre(Apariencia a) => a.copiar(modo: modo, animaciones: animaciones, temporadaActiva: temporadaActiva);

  /// Confirmación para el dueño ("Listo: activé el modo oscuro.").
  String descripcion({Temporada? temporadaVigente}) {
    final partes = <String>[
      if (modo case final m?)
        switch (m) {
          ModoApariencia.oscuro => 'activé el modo oscuro',
          ModoApariencia.claro => 'activé el modo claro',
          ModoApariencia.sistema => 'el modo ahora sigue a tu teléfono (Automático)',
        },
      if (animaciones case final v?) v ? 'activé las figuras de fondo' : 'apagué las figuras de fondo',
      if (temporadaActiva case final v?) v ? 'activé los detalles festivos' : 'apagué los detalles festivos',
    ];
    final frase = partes.length == 1 ? partes.first : '${partes.sublist(0, partes.length - 1).join(', ')} y ${partes.last}';
    var texto = 'Listo, $frase.';
    if (temporadaActiva == true) {
      texto += temporadaVigente == null
          ? ' Se verán en Navidad, San Valentín y Día de la Madre.'
          : ' Ya puedes verlos: ${temporadaVigente.nombre}.';
    }
    if (animaciones == true) texto += ' Si tu teléfono tiene "Quitar animaciones", el fondo se quedará quieto.';
    return texto;
  }
}

/// Entiende los pedidos de apariencia. Sin Flutter: se prueba con pruebas
/// unitarias.
class AparienciaVoz {
  AparienciaVoz._();

  /// Frases que piden un cambio de apariencia (para clasificar la intención).
  static final pide = RegExp(
    r'\b(?:modo|tema) (?:oscuro|claro|nocturno|de noche|noche|de dia|automatico|del sistema|del telefono)\b'
    r'|\b(?:oscurece|aclara) (?:la )?(?:app|aplicacion|pantalla)\b'
    r'|\bfiguras\b|\banimaciones (?:del |de )?fondo\b|\bescena viva\b|\bfondo animado\b'
    r'|\bdetalles? festivos?\b|\btema de temporada\b|\bmodo festivo\b|\badornos? (?:festivos?|navidenos?)\b',
  );

  static final _negacion = RegExp(
    r'\b(?:desactiva(?:r|me|las|los)?|apaga(?:r|me|las|los)?|quita(?:r|me|las|los)?|deshabilita(?:r)?|oculta(?:r|me)?'
    r'|elimina(?:r)?|deten(?:er)?|sin|ya no|no (?:quiero|me gustan?|muestres|pongas))\b',
  );

  /// Cada parte ("pon modo oscuro y quita las figuras") se lee por separado
  /// para que la negación solo afecte a lo suyo. null si no pide nada.
  static CambioApariencia? extraer(String t) {
    ModoApariencia? modo;
    bool? animaciones, temporada;
    for (final parte in t.split(RegExp(r',| y | pero | tambien '))) {
      final no = _negacion.hasMatch(parte);
      if (RegExp(r'\b(?:modo|tema)\b|oscurece|aclara').hasMatch(parte)) {
        if (RegExp(r'automatico|sistema|telefono').hasMatch(parte)) {
          modo = ModoApariencia.sistema;
        } else if (RegExp(r'oscur|noche|nocturno').hasMatch(parte)) {
          // "quita el modo oscuro" = volver al claro.
          modo = no ? ModoApariencia.claro : ModoApariencia.oscuro;
        } else if (RegExp(r'\bclaro\b|\bdia\b|aclara').hasMatch(parte)) {
          modo = no ? ModoApariencia.oscuro : ModoApariencia.claro;
        }
      }
      if (RegExp(r'figuras|animaciones|escena|fondo animado').hasMatch(parte)) animaciones = !no;
      if (RegExp(r'festiv|temporada|navide').hasMatch(parte)) temporada = !no;
    }
    final c = CambioApariencia(modo: modo, animaciones: animaciones, temporadaActiva: temporada);
    return c.vacio ? null : c;
  }
}
