/// Portafolio de trabajos realizados (DERCAS 12.2, v2.15). Lógica pura: sin
/// Flutter ni Firebase, para probarla con pruebas unitarias.
library;

/// Una foto de un evento ya realizado. No tiene precio: es una referencia
/// visual para mostrar a los clientes.
class TrabajoPortafolio {
  const TrabajoPortafolio({
    required this.id,
    required this.titulo,
    required this.categoria,
    required this.fotoPath,
    required this.orden,
    this.fechaClave = '',
  });

  final String id;
  final String titulo;
  final String categoria;

  /// v2.15: nombre del archivo guardado en el teléfono (privado). Cuando
  /// exista la ruta del Worker se guardará aquí su URL canónica (22.1).
  final String fotoPath;

  /// 0 = primer trabajo (el más destacado).
  final int orden;

  /// Fecha opcional del evento (`AAAA-MM-DD`, hora de Ecuador); '' si no hay.
  final String fechaClave;

  TrabajoPortafolio copiar({String? titulo, String? categoria, String? fotoPath, int? orden, String? fechaClave}) =>
      TrabajoPortafolio(
        id: id,
        titulo: titulo ?? this.titulo,
        categoria: categoria ?? this.categoria,
        fotoPath: fotoPath ?? this.fotoPath,
        orden: orden ?? this.orden,
        fechaClave: fechaClave ?? this.fechaClave,
      );

  Map<String, Object> aMapa() => {
        'id': id,
        'titulo': titulo,
        'categoria': categoria,
        'fotoPath': fotoPath,
        'orden': orden,
        'fechaClave': fechaClave,
      };

  /// Tolerante: devuelve null si el registro guardado está dañado.
  static TrabajoPortafolio? desdeMapa(Object? m) {
    if (m is! Map) return null;
    final id = m['id'], titulo = m['titulo'], categoria = m['categoria'], foto = m['fotoPath'];
    if (id is! String || titulo is! String || categoria is! String || foto is! String || id.isEmpty) return null;
    final orden = m['orden'];
    final fecha = m['fechaClave'];
    return TrabajoPortafolio(
      id: id,
      titulo: titulo,
      categoria: categoria,
      fotoPath: foto,
      orden: orden is int ? orden : 0,
      fechaClave: fecha is String && PortafolioReglas.fechaValida(fecha) ? fecha : '',
    );
  }
}

class PortafolioReglas {
  PortafolioReglas._();

  static const maxTitulo = 60;

  /// v2.31: tope de trabajos sincronizados por negocio (DERCAS 12.2).
  static const maxTrabajos = 60;

  /// Orden máximo que aceptan las reglas (`orden` 0–999).
  static const maxOrden = 999;
  static const maxCategoria = 40;

  static String? validarTitulo(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return 'Escribe un título breve.';
    if (t.length > maxTitulo) return 'Máximo $maxTitulo caracteres.';
    return null;
  }

  static String? validarCategoria(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return 'Elige o escribe una categoría.';
    if (t.length > maxCategoria) return 'Máximo $maxCategoria caracteres.';
    return null;
  }

  static bool fechaValida(String f) => f.isEmpty || RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(f);

  /// Del más destacado al último; empates por id para que sea estable.
  static List<TrabajoPortafolio> ordenar(Iterable<TrabajoPortafolio> todos) => [...todos]
    ..sort((a, b) {
      final c = a.orden.compareTo(b.orden);
      return c != 0 ? c : a.id.compareTo(b.id);
    });

  /// Mueve un trabajo de la posición [desde] a la posición final [hasta]
  /// (como `onReorderItem` de `ReorderableListView`) y renumera el orden de
  /// 0 en adelante.
  static List<TrabajoPortafolio> mover(List<TrabajoPortafolio> lista, int desde, int hasta) {
    final r = ordenar(lista);
    if (desde < 0 || desde >= r.length) return renumerar(r);
    final destino = hasta.clamp(0, r.length - 1);
    final t = r.removeAt(desde);
    r.insert(destino, t);
    return renumerar(r);
  }

  /// Orden consecutivo 0, 1, 2… respetando la posición actual.
  static List<TrabajoPortafolio> renumerar(List<TrabajoPortafolio> lista) =>
      [for (final (i, t) in lista.indexed) t.orden == i ? t : t.copiar(orden: i)];

  /// Un trabajo nuevo entra al final (el dueño lo sube si es de los mejores).
  static int siguienteOrden(Iterable<TrabajoPortafolio> todos) =>
      todos.isEmpty ? 0 : todos.map((t) => t.orden).reduce((a, b) => a > b ? a : b) + 1;
}
