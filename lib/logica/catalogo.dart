/// Reglas puras del catálogo (DERCAS 12.1, 14 y 22.1). Sin Flutter ni Firebase.
class Catalogo {
  Catalogo._();

  static const maxNombre = 80;

  /// Fotos por artículo (v2.26): 1 en las categorías normales y hasta 3 en
  /// "Combos" (también "Combos dulces"), en cualquier rubro.
  static const maxFotosCombo = 3;
  /// "Combo", "Combos", " COMBOS " o "Combos dulces": sin importar
  /// mayúsculas ni espacios.
  static bool esCombo(String categoria) =>
      categoria.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim().startsWith('combo');
  static int maxFotos(String categoria) => esCombo(categoria) ? maxFotosCombo : 1;
  static const maxDescripcion = 300;

  static const reglasCobro = <String, String>{
    'unidad': 'Por unidad',
    'hora': 'Por hora',
    'dia': 'Por día',
    'paquete': 'Por paquete',
  };

  /// Tipo de control de capacidad (DERCAS 14).
  static const controles = <String, String>{
    'stock': 'Stock físico (unidades)',
    'produccion': 'Producción (cupo diario del perfil)',
    'ninguno': 'Sin límite',
  };

  /// Filtra por categoría (null = "Todas") y ordena por nombre.
  static List<T> filtrar<T>(
    List<T> items, {
    required String? categoria,
    required String Function(T) categoriaDe,
    required String Function(T) nombreDe,
  }) {
    final lista = categoria == null
        ? List.of(items)
        : items.where((i) => categoriaDe(i) == categoria).toList();
    lista.sort(
      (a, b) => nombreDe(a).toLowerCase().compareTo(nombreDe(b).toLowerCase()),
    );
    return lista;
  }

  static String? validarNombre(String? valor) {
    final texto = (valor ?? '').trim();
    if (texto.isEmpty) return 'Escribe el nombre del artículo o servicio.';
    if (texto.length > maxNombre) return 'Usa como máximo $maxNombre caracteres.';
    return null;
  }

  static String? validarDescripcion(String? valor) =>
      (valor ?? '').trim().length > maxDescripcion
      ? 'Usa como máximo $maxDescripcion caracteres.'
      : null;

  static String? validarStock(String? valor) {
    final texto = (valor ?? '').trim();
    return RegExp(r'^\d{1,7}$').hasMatch(texto)
        ? null
        : 'Escribe una cantidad entera mayor o igual a 0.';
  }

  /// Texto corto de capacidad para la tarjeta del ítem.
  static String capacidad(String control, int? stockTotal) => switch (control) {
    'stock' => 'Stock: ${stockTotal ?? 0} u.',
    'produccion' => 'Usa el cupo diario de producción',
    _ => 'Sin límite',
  };
}

/// Iniciales para el encabezado cuando el negocio no tiene logo.
String iniciales(String nombre) {
  final palabras = nombre
      .trim()
      .split(RegExp(r'\s+'))
      .where((p) => p.isNotEmpty)
      .toList();
  if (palabras.isEmpty) return '?';
  return palabras.take(2).map((p) => p[0]).join().toUpperCase();
}
