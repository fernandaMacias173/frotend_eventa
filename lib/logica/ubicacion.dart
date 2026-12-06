/// Ubicación de entrega y ruta (DERCAS 14.1, 22.1 y 22.2 · F12).
///
/// Funciones puras, sin Flutter ni Firebase. `latitud` y `longitud` son
/// opcionales (grados decimales WGS84); si no hay coordenadas, la ruta se
/// busca con la dirección escrita. Los enlaces son universales y gratuitos:
/// no se usa ninguna API de mapas de pago ni se guardan rutas o historiales.
library;

/// Par de coordenadas GPS válidas.
class Coordenadas {
  const Coordenadas(this.latitud, this.longitud);

  final double latitud;
  final double longitud;

  /// Seis decimales (~10 cm): suficiente para una entrega y evita guardar
  /// más precisión de la que el GPS del teléfono realmente da.
  factory Coordenadas.redondeadas(double latitud, double longitud) =>
      Coordenadas(_redondear(latitud), _redondear(longitud));

  static double _redondear(double v) => (v * 1e6).round() / 1e6;

  /// Coordenadas desde dos valores opcionales; null si falta alguno o
  /// está fuera de rango (mismos límites que `firestore.rules`).
  static Coordenadas? desde(num? latitud, num? longitud) {
    if (latitud == null || longitud == null) return null;
    final lat = latitud.toDouble();
    final lng = longitud.toDouble();
    if (!Ubicacion.latitudValida(lat) || !Ubicacion.longitudValida(lng)) return null;
    return Coordenadas(lat, lng);
  }

  /// Lee `latitud`/`longitud` de un documento de Firestore.
  static Coordenadas? deMapa(Map<String, dynamic> m) =>
      desde(m['latitud'] as num?, m['longitud'] as num?);

  /// Campos `latitud` y `longitud` para Firestore (DERCAS 22.1).
  Map<String, double> aMapa() => {'latitud': latitud, 'longitud': longitud};

  /// Texto corto para la interfaz: "-2.17000, -79.92000".
  String get texto => '${latitud.toStringAsFixed(5)}, ${longitud.toStringAsFixed(5)}';

  @override
  bool operator ==(Object other) =>
      other is Coordenadas && other.latitud == latitud && other.longitud == longitud;

  @override
  int get hashCode => Object.hash(latitud, longitud);
}

/// App de navegación elegida por el dueño.
enum AppMapa {
  googleMaps('Google Maps'),
  waze('Waze');

  const AppMapa(this.nombre);
  final String nombre;
}

abstract final class Ubicacion {
  static bool latitudValida(double v) => v.isFinite && v >= -90 && v <= 90;
  static bool longitudValida(double v) => v.isFinite && v >= -180 && v <= 180;

  /// Texto de búsqueda cuando no hay coordenadas: dirección y lugar.
  static String busqueda(String direccion, [String lugar = '']) =>
      [direccion.trim(), lugar.trim()].where((t) => t.isNotEmpty).join(', ');

  /// ¿Hay algo hacia dónde trazar la ruta?
  static bool hayDestino(Coordenadas? gps, String busqueda) =>
      gps != null || busqueda.trim().isNotEmpty;

  /// Enlace universal de ruta desde la ubicación actual del teléfono.
  /// Con GPS usa el punto exacto; si no, busca la dirección como texto.
  /// Null si no hay ni coordenadas ni dirección.
  static Uri? enlaceRuta(AppMapa app, {Coordenadas? gps, String busqueda = ''}) {
    final texto = busqueda.trim();
    if (gps == null && texto.isEmpty) return null;
    final punto = gps == null ? null : '${gps.latitud},${gps.longitud}';
    return switch (app) {
      // https://developers.google.com/maps/documentation/urls/get-started
      AppMapa.googleMaps => Uri.https('www.google.com', '/maps/dir/', {
        'api': '1',
        'destination': punto ?? texto,
      }),
      // https://developers.google.com/waze/deeplinks
      AppMapa.waze => Uri.https('waze.com', '/ul', {
        if (punto != null) 'll': punto else 'q': texto,
        'navigate': 'yes',
      }),
    };
  }
}
