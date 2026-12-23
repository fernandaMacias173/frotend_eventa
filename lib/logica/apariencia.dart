/// Preferencias de apariencia (DERCAS 19.5 y v2.14). Lógica pura: sin
/// Flutter ni Firebase, para probarla con pruebas unitarias.
library;

enum ModoApariencia {
  claro('Claro'),
  oscuro('Oscuro'),
  sistema('Automático');

  const ModoApariencia(this.etiqueta);
  final String etiqueta;
}

/// Estilo visual de la escena viva. Todos usan solo la paleta oficial
/// (19.3); cambian las figuras y cómo se combinan los colores.
/// Idioma de la interfaz (DERCAS 19.8, v2.32). Se guarda en el dispositivo
/// como `apariencia.idioma`.
enum IdiomaApp {
  es,
  en,
  sistema;

  /// Código efectivo (`es` o `en`) según el idioma del dispositivo: "Igual
  /// que el teléfono" usa inglés solo si el dispositivo está en inglés.
  String codigo(String idiomaDispositivo) => switch (this) {
        IdiomaApp.es => 'es',
        IdiomaApp.en => 'en',
        IdiomaApp.sistema => idiomaDispositivo.toLowerCase().startsWith('en') ? 'en' : 'es',
      };
}

enum EstiloRubro {
  dulce('Dulce', 'Chispas y ondas suaves. Repostería y bocaditos.'),
  ritmo('Ritmo', 'Destellos y ondas rítmicas. Sonido, luces y foto.'),
  floral('Floral', 'Pétalos y arcos finos. Decoración y bodas.'),
  geometrico('Geométrico', 'Formas limpias. Mobiliario y carpas.'),
  calido('Cálido', 'Detalles cálidos. Catering y planificación.');

  const EstiloRubro(this.nombre, this.descripcion);
  final String nombre;
  final String descripcion;
}

/// Festividades de DERCAS 19.5.
enum Temporada {
  navidad('Navidad y fin de año', 'Felices fiestas'),
  sanValentin('San Valentín', 'Feliz San Valentín'),
  diaMadre('Día de la Madre', 'Feliz Día de la Madre');

  const Temporada(this.nombre, this.saludo);
  final String nombre;
  final String saludo;
}

class EstilosRubro {
  EstilosRubro._();

  static const _tildes = {'á': 'a', 'é': 'e', 'í': 'i', 'ó': 'o', 'ú': 'u', 'ü': 'u', 'ñ': 'n'};

  /// Estilo sugerido según el rubro elegido al registrarse (también si es
  /// "Otro personalizado" con texto libre).
  static EstiloRubro deRubro(String rubro) {
    final r = rubro.toLowerCase().split('').map((c) => _tildes[c] ?? c).join();
    if (RegExp(r'reposter|postre|pastel|torta|bocadit|dulce|cupcake|galleta').hasMatch(r)) return EstiloRubro.dulce;
    if (RegExp(r'sonido|luces|ilumina|dj|musica|foto|video|animacion').hasMatch(r)) return EstiloRubro.ritmo;
    if (RegExp(r'decora|boda|flor|arreglo|globo').hasMatch(r)) return EstiloRubro.floral;
    if (RegExp(r'mobiliario|alquiler|carpa|silla|mesa|tarima').hasMatch(r)) return EstiloRubro.geometrico;
    return EstiloRubro.calido;
  }
}

class Temporadas {
  Temporadas._();

  /// Segundo domingo de mayo del año dado (día del mes).
  static int segundoDomingoMayo(int anio) {
    final semana = DateTime.utc(anio, 5, 1).weekday; // 1 = lunes, 7 = domingo
    return 1 + (7 - semana) % 7 + 7;
  }

  /// Festividad vigente para `fechaClave` (AAAA-MM-DD, hora de Ecuador):
  /// Navidad y fin de año (1–31 dic), San Valentín (1–14 feb) y Día de la
  /// Madre (la semana previa al segundo domingo de mayo, inclusive).
  static Temporada? vigente(String fechaClave) {
    final p = fechaClave.split('-').map(int.tryParse).toList();
    if (p.length != 3 || p.contains(null)) return null;
    final (anio, mes, dia) = (p[0]!, p[1]!, p[2]!);
    if (mes == 12) return Temporada.navidad;
    if (mes == 2 && dia <= 14) return Temporada.sanValentin;
    if (mes == 5) {
      final domingo = segundoDomingoMayo(anio);
      if (dia >= domingo - 6 && dia <= domingo) return Temporada.diaMadre;
    }
    return null;
  }

  /// Sugerencia para el selector: la vigente o, si no hay, la del mes.
  static Temporada? sugerida(String fechaClave) {
    final v = vigente(fechaClave);
    if (v != null) return v;
    return switch (int.tryParse(fechaClave.length >= 7 ? fechaClave.substring(5, 7) : '')) {
      2 => Temporada.sanValentin,
      5 => Temporada.diaMadre,
      12 => Temporada.navidad,
      _ => null,
    };
  }
}

/// Lado y altura del micrófono flotante arrastrable.
class PosicionMicrofono {
  PosicionMicrofono._();

  static const alturaMinima = 0.05;

  /// Diámetro del botón y margen con los bordes (dp).
  static const tamano = 56.0;
  static const margen = 16.0;

  /// Franja derecha que ocupa el micrófono en su lugar inicial (v2.18): el
  /// contenido que deba quedar siempre visible se mantiene fuera de ella.
  static const franjaDerecha = tamano + margen;

  /// 1 = abajo del todo, justo encima de la barra inferior (v2.17).
  static const alturaMaxima = 1.0;

  /// Lugar inicial (v2.17): abajo a la derecha, encima de la barra, para no
  /// tapar la columna del domingo ni los botones del Dashboard.
  static const derechaInicial = true;
  static const alturaInicial = alturaMaxima;

  /// Versión de la posición guardada. Las posiciones de antes de v2.17 se
  /// descartan una vez para estrenar el nuevo lugar inicial.
  static const version = 2;

  /// Al soltarlo se acopla al borde más cercano.
  static bool acoplarDerecha(double x, double ancho, double tamano) => x + tamano / 2 > ancho / 2;

  /// Altura como fracción del alto disponible, dentro de márgenes seguros.
  static double limitarAltura(double fraccion) =>
      fraccion.isNaN ? alturaMaxima : fraccion.clamp(alturaMinima, alturaMaxima).toDouble();
}

class Apariencia {
  const Apariencia({
    this.modo = ModoApariencia.sistema,
    this.estilo,
    this.temporadaActiva = true,
    this.temporada,
    this.animaciones = true,
    this.micDerecha = PosicionMicrofono.derechaInicial,
    this.micAltura = PosicionMicrofono.alturaInicial,
    this.idioma = IdiomaApp.es,
  });

  final ModoApariencia modo;

  /// null = automático según el rubro.
  final EstiloRubro? estilo;
  final bool temporadaActiva;

  /// null = automática según la fecha (DERCAS 19.5).
  final Temporada? temporada;
  final bool animaciones;
  final bool micDerecha;
  final double micAltura;

  /// v2.32: por defecto, Español (Ecuador).
  final IdiomaApp idioma;

  EstiloRubro estiloPara(String rubro) => estilo ?? EstilosRubro.deRubro(rubro);

  Temporada? temporadaPara(String fechaClave) =>
      temporadaActiva ? (temporada ?? Temporadas.vigente(fechaClave)) : null;

  Apariencia copiar({
    ModoApariencia? modo,
    EstiloRubro? Function()? estilo,
    bool? temporadaActiva,
    Temporada? Function()? temporada,
    bool? animaciones,
    bool? micDerecha,
    double? micAltura,
    IdiomaApp? idioma,
  }) =>
      Apariencia(
        modo: modo ?? this.modo,
        estilo: estilo == null ? this.estilo : estilo(),
        temporadaActiva: temporadaActiva ?? this.temporadaActiva,
        temporada: temporada == null ? this.temporada : temporada(),
        animaciones: animaciones ?? this.animaciones,
        micDerecha: micDerecha ?? this.micDerecha,
        micAltura: PosicionMicrofono.limitarAltura(micAltura ?? this.micAltura),
        idioma: idioma ?? this.idioma,
      );

  Map<String, Object> aMapa() => {
        'modo': modo.name,
        'estilo': estilo?.name ?? '',
        'temporadaActiva': temporadaActiva,
        'temporada': temporada?.name ?? '',
        'animaciones': animaciones,
        'micDerecha': micDerecha,
        'micAltura': micAltura,
        'micV': PosicionMicrofono.version,
        'idioma': idioma.name,
      };

  /// Tolerante: un valor ausente o desconocido usa el predeterminado.
  factory Apariencia.desdeMapa(Map<String, Object?> m) {
    T? buscar<T extends Enum>(List<T> valores, Object? nombre) =>
        valores.where((v) => v.name == nombre).firstOrNull;
    const base = Apariencia();
    final micVigente = m['micV'] == PosicionMicrofono.version;
    return Apariencia(
      modo: buscar(ModoApariencia.values, m['modo']) ?? base.modo,
      estilo: buscar(EstiloRubro.values, m['estilo']),
      temporadaActiva: m['temporadaActiva'] is bool ? m['temporadaActiva']! as bool : base.temporadaActiva,
      temporada: buscar(Temporada.values, m['temporada']),
      animaciones: m['animaciones'] is bool ? m['animaciones']! as bool : base.animaciones,
      micDerecha: micVigente && m['micDerecha'] is bool ? m['micDerecha']! as bool : base.micDerecha,
      micAltura: PosicionMicrofono.limitarAltura(
          micVigente && m['micAltura'] is num ? (m['micAltura']! as num).toDouble() : base.micAltura),
      idioma: buscar(IdiomaApp.values, m['idioma']) ?? base.idioma,
    );
  }
}
