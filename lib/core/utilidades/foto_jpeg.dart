// Fotos del Portafolio (DERCAS 12.2 y 22.2 v2.31): el Worker solo acepta JPEG
// reales de hasta 1 MB y 2048 px por lado. En la web el selector de imágenes
// conserva el formato original (PNG, WebP…), así que se convierte aquí.
import 'dart:typed_data';

import 'foto_jpeg_telefono.dart' if (dart.library.js_interop) 'foto_jpeg_web.dart' as plataforma;

/// Tamaño máximo de una foto del Portafolio (igual que el Worker).
const maxBytesFotoPortafolio = 1000000;

/// ¿Los bytes empiezan como un JPEG (FF D8 FF)?
bool esJpeg(Uint8List bytes) => bytes.length > 3 && bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF;

/// En la web, convierte cualquier imagen que el navegador sepa abrir en un
/// JPEG de [maxLado] px como máximo y de hasta 1 MB (fondo blanco si tenía
/// transparencia). En el teléfono devuelve los bytes sin cambios.
Future<Uint8List> fotoComoJpeg(Uint8List bytes, {int maxLado = 1280}) => plataforma.aJpeg(bytes, maxLado);
