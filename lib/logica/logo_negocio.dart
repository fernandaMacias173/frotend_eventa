/// Reglas del logo comercial del negocio (DERCAS 22.1 y 22.2, v2.5).
///
/// El logo del negocio es distinto del logo de EventaFlex: este último es la
/// marca fija de la plataforma y nunca se reemplaza.
class LogoNegocio {
  LogoNegocio._();

  static const cloudName = 'gfbufvrk';
  static const preset = 'eventaflex_logos';
  static const carpeta = 'eventaflex/logos';
  static const endpoint =
      'https://api.cloudinary.com/v1_1/$cloudName/image/upload';

  /// Límite decimal del DERCAS 22.2 para el logo.
  static const maxBytes = 500000;
  static const extensiones = ['png', 'jpg', 'jpeg', 'webp'];

  /// Destinos de subida con el mismo preset (DERCAS 22.2, v2.6).
  static const logo = DestinoImagen(
    carpeta: carpeta,
    prefijo: '',
    maxBytes: maxBytes,
  );
  static const catalogo = DestinoImagen(
    carpeta: 'eventaflex/catalogo',
    prefijo: 'cat_',
    maxBytes: 1000000,
  );

  /// `public_id` sin carpeta: empieza por el uid para que las reglas puedan
  /// comprobar que la imagen pertenece a ese negocio.
  static String publicId(
    String uid,
    DateTime momento, [
    DestinoImagen destino = logo,
  ]) => '${uid}_${destino.prefijo}${momento.millisecondsSinceEpoch}';

  /// Misma forma que validan las reglas de Firestore: HTTPS de Cloudinary,
  /// esta cuenta, sin consulta ni fragmento, y archivo que empieza por el uid.
  static bool urlValida(String url, String uid) {
    final patron = RegExp(
      '^https://res\\.cloudinary\\.com/$cloudName/image/upload/'
      '(v[0-9]+/)?([A-Za-z0-9_-]+/)*'
      '${RegExp.escape(uid)}_[A-Za-z0-9_-]+\\.(png|jpg|jpeg|webp)\$',
    );
    return patron.hasMatch(url);
  }

  static String? validarArchivo({
    required int bytes,
    required String nombre,
    int limite = maxBytes,
  }) {
    final punto = nombre.lastIndexOf('.');
    final extension = punto < 0 ? '' : nombre.substring(punto + 1).toLowerCase();
    if (!extensiones.contains(extension)) {
      return 'Elige una imagen PNG, JPG o WEBP.';
    }
    if (bytes > limite) {
      return 'La imagen pesa más de ${limite ~/ 1000} KB. Elige una más liviana.';
    }
    if (bytes == 0) return 'La imagen está vacía.';
    return null;
  }
}

/// Carpeta, prefijo del `public_id` y límite de bytes de una subida.
class DestinoImagen {
  const DestinoImagen({
    required this.carpeta,
    required this.prefijo,
    required this.maxBytes,
  });
  final String carpeta;
  final String prefijo;
  final int maxBytes;
}
