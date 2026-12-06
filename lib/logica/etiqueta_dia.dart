import 'cotizacion.dart';

/// Lo mínimo de un evento para rotular su día en el calendario (sin
/// Flutter ni Firebase).
class EventoEtiqueta {
  const EventoEtiqueta({
    required this.fechaClave,
    required this.estado,
    this.notas = '',
    this.primerArticulo = '',
    this.categoriaPrimerArticulo = '',
  });

  final String fechaClave;
  final String estado;
  final String notas;

  /// Nombre del primer artículo cotizado ('' si no tiene).
  final String primerArticulo;

  /// Categoría de ese artículo en el catálogo ('' si ya no existe).
  final String categoriaPrimerArticulo;
}

/// Etiqueta corta de un día con eventos: "Boda", "Cumple +1"…
class EtiquetaDia {
  const EtiquetaDia({required this.texto, required this.estado, required this.extra});

  /// Palabra clave del evento principal.
  final String texto;

  /// Estado del evento principal (define el tono de la píldora).
  final String estado;

  /// Otros eventos del mismo día (0 si es el único).
  final int extra;

  String get visible => extra == 0 ? texto : '$texto +$extra';
}

/// Etiquetas tipo calendario de la Agenda (v2.17). Toma la palabra clave de
/// las notas; si no hay, la categoría o el nombre del primer artículo.
class EtiquetasCalendario {
  EtiquetasCalendario._();

  /// Palabras clave del rubro → etiqueta visible. El orden importa: las
  /// frases más específicas van primero ("xv años" antes de "años").
  static const _claves = <(String, String)>[
    (r'\b(?:xv|15|quince) anos\b|quinceanera', 'XV Años'),
    (r'\bboda\b|matrimonio|casamiento', 'Boda'),
    (r'baby ?shower', 'Baby shower'),
    (r'revelacion de (?:genero|sexo)|gender reveal', 'Revelación'),
    (r'cumple(?:anos)?\b|cumple\b', 'Cumple'),
    (r'bautizo|bautismo', 'Bautizo'),
    (r'primera comunion|\bcomunion\b', 'Comunión'),
    (r'confirmacion', 'Confirmación'),
    (r'graduacion|\bgrado\b|promocion', 'Graduación'),
    (r'aniversario', 'Aniversario'),
    (r'despedida', 'Despedida'),
    (r'corporativ|empresa|congreso|conferencia', 'Corporativo'),
    (r'navidad|navidena|fin de ano|ano nuevo', 'Navidad'),
    (r'pastel|torta|\bcake\b', 'Pastel'),
    (r'bocadito|postre|mesa dulce|candy', 'Bocaditos'),
    (r'catering|banquete|buffet|menu', 'Catering'),
    (r'fiesta|celebracion|reunion', 'Fiesta'),
  ];

  static final _patrones = [for (final (re, txt) in _claves) (RegExp(re), txt)];

  static const _tildes = {'á': 'a', 'é': 'e', 'í': 'i', 'ó': 'o', 'ú': 'u', 'ü': 'u', 'ñ': 'n'};

  static String _normalizar(String t) => t.toLowerCase().split('').map((c) => _tildes[c] ?? c).join();

  /// Palabra clave de un texto libre (notas del evento), o null.
  static String? claveDeTexto(String texto) {
    final t = _normalizar(texto);
    if (t.trim().isEmpty) return null;
    for (final (re, etiqueta) in _patrones) {
      if (re.hasMatch(t)) return etiqueta;
    }
    return null;
  }

  /// Texto de la píldora de un evento.
  static String deEvento(EventoEtiqueta e) {
    final clave = claveDeTexto(e.notas);
    if (clave != null) return clave;
    // La celda mide ~44 dp a 360 dp de ancho: se usa la primera palabra
    // ("Sillas Tiffany" → "Sillas") para que se lea sin cortarse.
    for (final t in [e.categoriaPrimerArticulo, e.primerArticulo]) {
      final p = _primeraPalabra(t);
      if (p.isNotEmpty) return p;
    }
    // Notas sin palabra clave: su primer tramo (sin la hora del asistente).
    final nota = _primeraPalabra(e.notas.split('·').first.replaceAll(RegExp(r'Hora: \d{2}:\d{2}'), ''));
    return nota.isEmpty ? 'Evento' : nota;
  }

  static String _primeraPalabra(String t) {
    final p = t.trim().split(RegExp(r'\s+')).first;
    return p.isEmpty ? '' : '${p[0].toUpperCase()}${p.substring(1)}';
  }

  /// Prioridad del evento principal del día: el más firme primero.
  static const _prioridad = {
    EstadosEvento.confirmado: 0,
    EstadosEvento.reservaParcial: 1,
    EstadosEvento.finalizado: 2,
    EstadosEvento.enviado: 3,
    EstadosEvento.borrador: 4,
  };

  /// fechaClave → etiqueta. Los eventos Cancelados no rotulan el día.
  static Map<String, EtiquetaDia> calcular(Iterable<EventoEtiqueta> eventos) {
    final porDia = <String, List<EventoEtiqueta>>{};
    for (final e in eventos) {
      if (e.estado == EstadosEvento.cancelado) continue;
      (porDia[e.fechaClave] ??= []).add(e);
    }
    return {
      for (final MapEntry(key: dia, value: lista) in porDia.entries)
        dia: () {
          // El más firme; a igualdad, el primero que llegó (sort no es estable).
          var principal = lista.first;
          for (final e in lista.skip(1)) {
            if ((_prioridad[e.estado] ?? 9) < (_prioridad[principal.estado] ?? 9)) principal = e;
          }
          return EtiquetaDia(texto: deEvento(principal), estado: principal.estado, extra: lista.length - 1);
        }(),
    };
  }
}
