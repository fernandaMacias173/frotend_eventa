// Idioma efectivo de la interfaz (DERCAS 19.8, v2.32): `es` (por defecto) o
// `en`. Lo fija la app al elegirlo en Apariencia; lo leen las utilidades de
// formato (dinero y fechas), que no reciben un BuildContext.
class IdiomaActual {
  IdiomaActual._();

  static String _codigo = 'es';

  /// `es` o `en`.
  static String get codigo => _codigo;

  static bool get ingles => _codigo == 'en';

  /// Cualquier valor distinto de `en` vuelve al español.
  static void usar(String codigo) => _codigo = codigo == 'en' ? 'en' : 'es';
}
