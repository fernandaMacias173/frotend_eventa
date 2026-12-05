/// Flyer publicitario en una sola imagen PNG 1080 × 1350 (DERCAS 12.5,
/// v2.15). Lógica pura: sin Flutter ni Firebase.
library;

import 'apariencia.dart';

/// Tipo de anuncio: define la cinta promocional y el subtítulo.
enum TipoAnuncio {
  agendaAbierta('Agenda abierta', 'AGENDA ABIERTA', 'Reserva tu fecha con anticipación'),
  promocion('Promoción', 'PROMOCIÓN', 'Catálogo destacado'),
  aviso('Aviso importante', 'AVISO IMPORTANTE', 'Toma nota de estas fechas');

  const TipoAnuncio(this.nombre, this.cinta, this.subtitulo);

  /// Etiqueta en el selector.
  final String nombre;

  /// Texto de la cinta promocional del afiche.
  final String cinta;

  /// Frase de apoyo bajo el eslogan.
  final String subtitulo;
}

/// Plantillas cerradas del flyer: los cinco estilos de rubro del Bloque 1
/// (19.7) más una festiva para la temporada activa (19.5). Todas usan solo
/// Azul noche, Lila suave, Menta y Blanco/Blanco humo.
enum PlantillaFlyer {
  dulce('Dulce', EstiloRubro.dulce),
  ritmo('Ritmo', EstiloRubro.ritmo),
  floral('Floral', EstiloRubro.floral),
  geometrico('Geométrico', EstiloRubro.geometrico),
  calido('Cálido', EstiloRubro.calido),
  temporada('Temporada', EstiloRubro.calido);

  const PlantillaFlyer(this.nombre, this.estilo);
  final String nombre;

  /// Estilo de la escena del fondo.
  final EstiloRubro estilo;

  /// Fondo Azul noche (texto Blanco) o claro (texto Azul noche), 19.3.
  bool get oscura => this == PlantillaFlyer.ritmo || this == PlantillaFlyer.temporada;
}

/// Origen de una foto elegida para el flyer.
enum OrigenFoto { producto, portafolio }

/// Una foto candidata (de un producto o de un trabajo del portafolio).
class FotoFlyer {
  const FotoFlyer({required this.id, required this.titulo, required this.origen, this.ruta = ''});

  final String id;
  final String titulo;
  final OrigenFoto origen;

  /// URL del catálogo o archivo local del portafolio.
  final String ruta;

  /// Clave única entre productos y portafolio.
  String get clave => '${origen.name}:$id';
}

class Flyers {
  Flyers._();

  static const ancho = 1080;
  static const alto = 1350;

  /// Lienzo lógico que se captura con `pixelRatio` 3 → 1080 × 1350.
  static const anchoLogico = 360.0;
  static const altoLogico = 450.0;
  static const pixelRatio = 3.0;

  static const minFotos = 1;
  static const maxFotos = 4;
  static const maxEslogan = 60;
  static const maxLineas = 4;

  /// Sugerencia: la festiva si hay temporada activa; si no, el estilo del
  /// rubro (o el que el dueño eligió en Apariencia).
  static PlantillaFlyer sugerir({required EstiloRubro estilo, Temporada? temporada}) {
    if (temporada != null) return PlantillaFlyer.temporada;
    return PlantillaFlyer.values.firstWhere((p) => p != PlantillaFlyer.temporada && p.estilo == estilo);
  }

  /// Agrega o quita una foto sin pasar de [maxFotos]. Devuelve null si ya
  /// hay cuatro y se intenta agregar otra.
  static List<String>? alternar(List<String> elegidas, String clave) {
    if (elegidas.contains(clave)) return [...elegidas]..remove(clave);
    if (elegidas.length >= maxFotos) return null;
    return [...elegidas, clave];
  }

  static String? validarEslogan(String? v) =>
      (v ?? '').trim().length > maxEslogan ? 'Máximo $maxEslogan caracteres.' : null;

  /// Eslogan vacío: el subtítulo del tipo de anuncio.
  static String eslogan(String escrito, TipoAnuncio tipo) {
    final t = escrito.trim().replaceAll(RegExp(r'\s+'), ' ');
    return t.isEmpty ? tipo.subtitulo : t;
  }

  /// Lista de servicios o trabajos: los títulos de las fotos elegidas, sin
  /// repetir y como máximo [maxLineas].
  static List<String> lineas(List<FotoFlyer> fotos) {
    final vistos = <String>{};
    return [
      for (final f in fotos)
        if (f.titulo.trim().isNotEmpty && vistos.add(f.titulo.trim().toLowerCase())) f.titulo.trim(),
    ].take(maxLineas).toList();
  }

  /// ¿Se puede generar? Entre 1 y 4 fotos, eslogan válido y, para un aviso,
  /// un rango de fechas ordenado.
  static String? problema({
    required int fotos,
    required TipoAnuncio tipo,
    required String eslogan,
    String desde = '',
    String hasta = '',
  }) {
    if (fotos < minFotos) return 'Elige al menos 1 foto.';
    if (fotos > maxFotos) return 'Puedes elegir hasta $maxFotos fotos.';
    final e = validarEslogan(eslogan);
    if (e != null) return e;
    if (tipo == TipoAnuncio.aviso) {
      if (desde.isEmpty || hasta.isEmpty) return 'Elige las fechas del aviso.';
      if (hasta.compareTo(desde) < 0) return 'La fecha final no puede ser anterior a la inicial.';
    }
    return null;
  }

  static const _meses = [
    'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio', 'julio',
    'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre',
  ];

  /// `2026-12-20`..`2026-12-31` → `Del 20 al 31 de diciembre`;
  /// meses distintos → `Del 28 de diciembre al 3 de enero`; un día → `El 20 de diciembre`.
  static String textoFechas(String desde, String hasta) {
    (int, int)? partes(String c) {
      final p = c.split('-');
      if (p.length != 3) return null;
      final m = int.tryParse(p[1]), d = int.tryParse(p[2]);
      if (m == null || d == null || m < 1 || m > 12) return null;
      return (d, m);
    }

    final a = partes(desde), b = partes(hasta);
    if (a == null || b == null) return '';
    if (desde == hasta) return 'El ${a.$1} de ${_meses[a.$2 - 1]}';
    if (a.$2 == b.$2) return 'Del ${a.$1} al ${b.$1} de ${_meses[b.$2 - 1]}';
    return 'Del ${a.$1} de ${_meses[a.$2 - 1]} al ${b.$1} de ${_meses[b.$2 - 1]}';
  }

  /// `flyer_dulces_ana.png` (sin tildes ni espacios).
  static String nombreArchivo(String negocio) {
    const tildes = {'á': 'a', 'é': 'e', 'í': 'i', 'ó': 'o', 'ú': 'u', 'ü': 'u', 'ñ': 'n'};
    final limpio = negocio
        .toLowerCase()
        .split('')
        .map((c) => tildes[c] ?? c)
        .join()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    return 'flyer_${limpio.isEmpty ? 'negocio' : limpio}.png';
  }

  /// Firma discreta de la plataforma (no reemplaza el logo del negocio).
  static const firma = 'Creado con EventaFlex';
}
