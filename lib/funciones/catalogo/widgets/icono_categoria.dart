// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../logica/perfil_rubro.dart';

/// Íconos propios de las categorías sugeridas de cada rubro (v2.18).
/// "Bebidas" es un vaso en repostería y una copa en catering.
const _porRubro = <TipoRubro, Map<String, IconData>>{
  TipoRubro.mobiliario: {
    'sillas': Icons.chair_outlined,
    'mesas': Icons.table_restaurant_outlined,
    'mantelería': Icons.texture_outlined,
    'carpas': Icons.festival_outlined,
    'combos': Icons.inventory_2_outlined,
  },
  TipoRubro.reposteria: {
    'tortas': Icons.cake_outlined,
    'bocadillos': Icons.bakery_dining_outlined,
    'postres': Icons.icecream_outlined,
    'bebidas': Icons.local_drink_outlined,
    'combos dulces': Icons.cookie_outlined,
  },
  TipoRubro.catering: {
    'menús': Icons.restaurant_outlined,
    'entradas': Icons.room_service_outlined,
    'bebidas': Icons.wine_bar_outlined,
    'postres': Icons.icecream_outlined,
    'paquetes': Icons.dinner_dining_outlined,
    'combos': Icons.inventory_2_outlined, // v2.26: Combos en todos los rubros
  },
  TipoRubro.decoracion: {
    'temáticas': Icons.celebration_outlined,
    'globos': Icons.bubble_chart_outlined,
    'flores': Icons.local_florist_outlined,
    'mobiliario': Icons.chair_alt_outlined,
    'paquetes': Icons.emoji_objects_outlined,
    'combos': Icons.inventory_2_outlined, // v2.26: Combos en todos los rubros
  },
  TipoRubro.otro: {
    'salones': Icons.apartment_outlined,
    'estadía': Icons.bed_outlined,
    'piscina': Icons.pool_outlined,
    'comida': Icons.restaurant_outlined,
    'paquetes': Icons.card_giftcard_outlined,
    'combos': Icons.inventory_2_outlined, // v2.26: Combos en todos los rubros
  },
};

/// Ícono propio de una categoría sugerida del [rubro], o null.
IconData? iconoSugerido(String categoria, String rubro) =>
    _porRubro[PerfilRubro.tipoDe(rubro)]?[categoria.trim().toLowerCase()];

/// Ícono temático de una categoría libre del negocio (v2.18): primero el
/// propio de las sugeridas del rubro; si no, se elige por palabras del
/// nombre y, si no coincide ninguna, un ícono genérico. Sirve de
/// ilustración cuando el artículo no tiene foto.
IconData iconoCategoria(String categoria, {String rubro = ''}) {
  if (iconoSugerido(categoria, rubro) case final propio?) return propio;
  final c = categoria.toLowerCase();
  bool tiene(List<String> palabras) => palabras.any(c.contains);
  if (tiene(['torta', 'pastel', 'cake'])) return Icons.cake_outlined;
  if (tiene(['bocad', 'snack', 'pasaboca', 'galleta', 'cupcake', 'pan'])) {
    return Icons.bakery_dining_outlined;
  }
  if (tiene(['dulce', 'postre', 'helad', 'chocolate'])) return Icons.icecream_outlined;
  if (tiene(['bebida', 'jugo', 'cóctel', 'coctel', 'bar', 'licor', 'café', 'cafe'])) {
    return Icons.local_bar_outlined;
  }
  if (tiene(['menú', 'menu', 'platillo', 'plato', 'buffet', 'comida', 'almuerzo', 'cena', 'banquete'])) {
    return Icons.restaurant_menu_outlined;
  }
  if (tiene(['entrada', 'bandeja'])) return Icons.room_service_outlined;
  if (tiene(['menaje', 'vajilla', 'cubierto', 'cristal'])) return Icons.flatware_outlined;
  if (tiene(['mantel'])) return Icons.texture_outlined;
  if (tiene(['silla'])) return Icons.chair_outlined;
  if (tiene(['mesa'])) return Icons.table_restaurant_outlined;
  if (tiene(['carpa', 'toldo', 'tienda'])) return Icons.festival_outlined;
  if (tiene(['globo'])) return Icons.bubble_chart_outlined;
  if (tiene(['temátic', 'tematic', 'arco', 'fiesta'])) return Icons.celebration_outlined;
  if (tiene(['flor', 'floral', 'arreglo'])) return Icons.local_florist_outlined;
  if (tiene(['luz', 'luces', 'ilumina'])) return Icons.emoji_objects_outlined;
  if (tiene(['sonido', 'audio', 'dj', 'música', 'musica'])) return Icons.speaker_outlined;
  if (tiene(['piscina'])) return Icons.pool_outlined;
  if (tiene(['estadía', 'estadia', 'habitaci', 'cabaña', 'cabana', 'hospedaje'])) return Icons.bed_outlined;
  if (tiene(['salón', 'salon', 'quinta', 'local', 'jornada'])) return Icons.apartment_outlined;
  if (tiene(['paquete', 'combo', 'montaje'])) return Icons.inventory_2_outlined;
  if (tiene(['foto', 'video'])) return Icons.photo_camera_outlined;
  return Icons.category_outlined;
}
