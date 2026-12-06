// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Ícono temático de una categoría libre del negocio (v2.18): se elige por
/// palabras del nombre; si no coincide ninguna, un ícono genérico. Sirve de
/// ilustración cuando el artículo no tiene foto.
IconData iconoCategoria(String categoria) {
  final c = categoria.toLowerCase();
  bool tiene(List<String> palabras) => palabras.any(c.contains);
  if (tiene(['torta', 'pastel', 'cake'])) return Icons.cake_outlined;
  if (tiene(['bocad', 'bocadillo', 'snack', 'pasaboca', 'galleta', 'cupcake', 'pan'])) {
    return Icons.bakery_dining_outlined;
  }
  if (tiene(['mesa dulce', 'mesas dulces', 'dulce', 'postre', 'helad', 'chocolate'])) {
    return Icons.icecream_outlined;
  }
  if (tiene(['bebida', 'jugo', 'cóctel', 'coctel', 'bar', 'licor', 'café', 'cafe'])) {
    return Icons.local_bar_outlined;
  }
  if (tiene(['menú', 'menu', 'platillo', 'plato', 'buffet', 'comida', 'almuerzo', 'cena', 'banquete'])) {
    return Icons.restaurant_menu_outlined;
  }
  if (tiene(['menaje', 'vajilla', 'cubierto', 'cristal'])) return Icons.flatware_outlined;
  if (tiene(['silla'])) return Icons.chair_outlined;
  if (tiene(['mesa', 'mantel'])) return Icons.table_restaurant_outlined;
  if (tiene(['carpa', 'toldo', 'tienda'])) return Icons.festival_outlined;
  if (tiene(['globo', 'arco'])) return Icons.celebration_outlined;
  if (tiene(['flor', 'floral', 'arreglo'])) return Icons.local_florist_outlined;
  if (tiene(['luz', 'luces', 'ilumina'])) return Icons.lightbulb_outline;
  if (tiene(['sonido', 'audio', 'dj', 'música', 'musica'])) return Icons.speaker_outlined;
  if (tiene(['piscina'])) return Icons.pool_outlined;
  if (tiene(['salón', 'salon', 'quinta', 'local', 'jornada', 'estadía', 'estadia'])) {
    return Icons.house_outlined;
  }
  if (tiene(['paquete', 'combo', 'temático', 'tematico', 'montaje'])) return Icons.auto_awesome_outlined;
  if (tiene(['foto', 'video'])) return Icons.photo_camera_outlined;
  return Icons.category_outlined;
}
