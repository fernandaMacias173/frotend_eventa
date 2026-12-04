/// Rubros y categorías propias del negocio (DERCAS 22.1: `rubro`, `categorias`).
///
/// Las categorías sugeridas son solo un punto de partida: el dueño las edita
/// libremente (RN-01). "Otro personalizado" empieza con la lista vacía.
class Rubros {
  Rubros._();

  static const otro = 'Otro personalizado';
  static const maxRubro = 60;
  static const maxCategoria = 40;
  static const maxCategorias = 30;

  static const sugerencias = <String, List<String>>{
    'Eventos y Alquiler de Mobiliario': [
      'Sillas',
      'Mesas',
      'Mantelería',
      'Combos',
    ],
    'Repostería y Postres': [
      'Tortas',
      'Bocaditos',
      'Postres fríos',
      'Mesas dulces',
    ],
    'Catering y Banquetes': ['Menús', 'Pasabocas', 'Bebidas', 'Menaje'],
    'Decoración': ['Arcos', 'Centros de mesa', 'Iluminación', 'Temáticos'],
  };

  /// Opciones del selector, con "Otro personalizado" al final.
  static List<String> get opciones => [...sugerencias.keys, otro];

  static List<String> categoriasSugeridas(String rubro) =>
      List.of(sugerencias[rubro] ?? const <String>[]);

  /// Opción del selector que corresponde a un rubro guardado.
  static String? opcionDe(String rubro) {
    if (rubro.trim().isEmpty) return null;
    return sugerencias.containsKey(rubro) ? rubro : otro;
  }

  static String? validarRubro(String? valor) {
    final texto = (valor ?? '').trim();
    if (texto.isEmpty) return 'Elige o escribe el rubro de tu negocio.';
    if (texto.length > maxRubro) return 'Usa como máximo $maxRubro caracteres.';
    return null;
  }

  /// Añade una categoría sin duplicados (sin distinguir mayúsculas).
  /// Devuelve un mensaje de error o null si se añadió.
  static String? anadir(List<String> categorias, String nueva) {
    final texto = nueva.trim();
    if (texto.isEmpty) return 'Escribe el nombre de la categoría.';
    if (texto.length > maxCategoria) {
      return 'Usa como máximo $maxCategoria caracteres.';
    }
    if (categorias.length >= maxCategorias) {
      return 'Puedes tener hasta $maxCategorias categorías.';
    }
    final repetida = categorias.any(
      (c) => c.toLowerCase() == texto.toLowerCase(),
    );
    if (repetida) return 'Esa categoría ya existe.';
    categorias.add(texto);
    return null;
  }

  static bool categoriasValidas(List<String> categorias) {
    if (categorias.length > maxCategorias) return false;
    final vistas = <String>{};
    for (final c in categorias) {
      final texto = c.trim();
      if (texto.isEmpty || texto.length > maxCategoria) return false;
      if (!vistas.add(texto.toLowerCase())) return false;
    }
    return true;
  }
}
