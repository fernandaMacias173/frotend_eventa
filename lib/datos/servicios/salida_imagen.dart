import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:share_plus/share_plus.dart';

/// Imágenes que salen de la app por el menú nativo de compartir (RF-06):
/// el flyer PNG y las fotos del portafolio. La app no publica nada; solo
/// prepara el archivo. Reemplazable en pruebas.
class SalidaImagen {
  const SalidaImagen();

  static final _cache = <String, Uint8List>{};

  /// Abre el menú nativo de compartir (WhatsApp, Estados, etc.).
  Future<void> compartir(Uint8List bytes, String nombre, {String tipo = 'image/png'}) async {
    await SharePlus.instance.share(ShareParams(
      files: [XFile.fromData(bytes, mimeType: tipo, name: nombre)],
      fileNameOverrides: [nombre],
    ));
  }

  /// Foto de un producto del catálogo en buena resolución para el flyer
  /// (Cloudinary la entrega como JPEG de hasta 1080 px). null sin red.
  Future<Uint8List?> fotoProducto(String url) async {
    if (url.isEmpty) return null;
    final enCache = _cache[url];
    if (enCache != null) return enCache;
    final jpg = url.contains('res.cloudinary.com')
        ? url.replaceFirst('/image/upload/', '/image/upload/f_jpg,q_80,w_1080,c_limit/')
        : url;
    try {
      final r = await http.get(Uri.parse(jpg)).timeout(const Duration(seconds: 6));
      if (r.statusCode != 200 || r.bodyBytes.isEmpty) return null;
      return _cache[url] = r.bodyBytes;
    } catch (_) {
      return null;
    }
  }
}

final proveedorSalidaImagen = Provider<SalidaImagen>((ref) => const SalidaImagen());
