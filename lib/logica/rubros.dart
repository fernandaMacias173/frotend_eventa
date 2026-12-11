/// Rubros y categorías propias del negocio (DERCAS 22.1: `rubro`, `categorias`).
///
/// Las categorías sugeridas son solo un punto de partida: el dueño las edita
/// libremente (RN-01).
library;

import 'modalidad_cobro.dart';

class Rubros {
  Rubros._();

  static const otro = 'Otro personalizado';
  static const maxRubro = 60;
  static const maxCategoria = 40;
  static const maxCategorias = 30;

  /// Categorías sugeridas por rubro (v2.18), cada una con su ícono
  /// temático (`iconoCategoria`).
  static const sugerencias = <String, List<String>>{
    'Eventos y Alquiler de Mobiliario': ['Sillas', 'Mesas', 'Mantelería', 'Carpas', 'Combos'],
    'Repostería y Postres': ['Tortas', 'Bocadillos', 'Postres', 'Bebidas', 'Combos dulces'],
    'Catering y Banquetes': ['Menús', 'Entradas', 'Bebidas', 'Postres', 'Paquetes', 'Combos'],
    'Decoración': ['Temáticas', 'Globos', 'Flores', 'Mobiliario', 'Paquetes', 'Combos'],
  };

  /// "Otro personalizado" (salones, locales, quintas con piscina o estadía).
  static const sugerenciasOtro = ['Salones', 'Estadía', 'Piscina', 'Comida', 'Paquetes', 'Combos'];

  /// Todas las categorías que la app ha sugerido alguna vez (también las
  /// anteriores a v2.18), para reconocerlas al cambiar de rubro.
  static const _sugeridasHistoricas = {
    'Bocaditos', 'Postres fríos', 'Mesas dulces', 'Pasabocas', 'Menaje',
    'Arcos', 'Centros de mesa', 'Iluminación', 'Temáticos',
  };

  /// Opciones del selector, con "Otro personalizado" al final.
  static List<String> get opciones => [...sugerencias.keys, otro];

  /// Sugeridas para un rubro. Un "Otro personalizado" que suena a comida
  /// (bocaditos, pastelería…) recibe las de repostería; el resto, las de
  /// salones y quintas (v2.18).
  static List<String> categoriasSugeridas(String rubro) {
    final r = rubro.trim();
    if (sugerencias[r] case final lista?) return List.of(lista);
    if (r.isNotEmpty && r != otro && ModalidadCobro.perfilDe(r) == PerfilCobro.consumo) {
      return List.of(sugerencias['Repostería y Postres']!);
    }
    return List.of(sugerenciasOtro);
  }

  static bool esSugerida(String categoria) {
    final c = categoria.trim().toLowerCase();
    return [...sugerencias.values.expand((l) => l), ...sugerenciasOtro, ..._sugeridasHistoricas]
        .any((s) => s.toLowerCase() == c);
  }

  /// Categorías al cambiar de rubro (v2.18): las sugeridas del rubro nuevo
  /// primero; luego se conservan las que el dueño creó a mano y las que aún
  /// usan sus artículos ([enUso]), para no dejar artículos sin categoría.
  /// Las sugeridas de otros rubros que nadie usa se quitan.
  static List<String> alCambiarRubro(List<String> actuales, String rubroNuevo, {Set<String> enUso = const {}}) {
    final resultado = <String>[];
    for (final c in [
      ...categoriasSugeridas(rubroNuevo),
      for (final c in actuales)
        if (!esSugerida(c) || enUso.any((u) => u.toLowerCase() == c.toLowerCase())) c,
    ]) {
      if (resultado.length >= maxCategorias) break;
      if (!resultado.any((r) => r.toLowerCase() == c.toLowerCase())) resultado.add(c);
    }
    return resultado;
  }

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
