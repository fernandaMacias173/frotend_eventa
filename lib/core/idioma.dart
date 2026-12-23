import 'dart:async';

// Idioma efectivo de la interfaz (DERCAS 19.8, v2.32): `es` (por defecto) o
// `en`. Lo fija la app al elegirlo en Apariencia; lo leen las utilidades de
// formato (dinero y fechas), que no reciben un BuildContext.
class IdiomaActual {
  IdiomaActual._();

  static String _codigo = 'es';
  static const _zonaDocumento = #idiomaDocumento;

  /// `es` o `en`. Dentro de [enDocumento] es el idioma del documento.
  static String get codigo => (Zone.current[_zonaDocumento] as String?) ?? _codigo;

  static bool get ingles => codigo == 'en';

  /// Cualquier valor distinto de `en` vuelve al español.
  static void usar(String codigo) => _codigo = codigo == 'en' ? 'en' : 'es';

  /// Genera un documento para el cliente con sus textos fijos, fechas y
  /// dinero en [idioma] (DERCAS 19.8), sin cambiar el idioma de la app: el
  /// cambio vive solo en la zona de esta generación.
  static Future<T> enDocumento<T>(String idioma, Future<T> Function() generar) =>
      runZoned(generar, zoneValues: {_zonaDocumento: idioma == 'en' ? 'en' : 'es'});
}
