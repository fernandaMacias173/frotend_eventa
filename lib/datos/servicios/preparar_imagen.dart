import 'dart:typed_data';
import 'dart:ui' as ui;

import '../../logica/formato_imagen.dart';

/// Imagen lista para subir: bytes y nombre con la extensión real.
typedef ImagenPreparada = ({Uint8List bytes, String nombre});

/// Prepara una foto elegida en el teléfono antes de subirla (v2.26).
///
/// - JPG, PNG o WEBP (aunque el nombre diga `.heic`, `.jfif` o no tenga
///   extensión): se sube igual, solo se corrige el nombre.
/// - Otro formato que el teléfono sepa abrir (HEIC, AVIF…): se convierte a
///   PNG en el propio teléfono, a 1024 px como máximo y más pequeño si hace
///   falta para no pasar de [maxBytes].
/// - Si no se puede abrir, devuelve null (no es una imagen).
Future<ImagenPreparada?> prepararImagen(Uint8List bytes, String nombre, {required int maxBytes}) async {
  final formato = FormatoImagen.detectar(bytes);
  if (formato.subible) return (bytes: bytes, nombre: FormatoImagen.nombreCon(nombre, formato));
  for (final lado in const [1024, 800, 640, 480]) {
    final png = await _comoPng(bytes, lado);
    if (png == null) return null;
    if (png.length <= maxBytes) return (bytes: png, nombre: FormatoImagen.nombreCon(nombre, FormatoImagen.png));
  }
  return null;
}

/// Decodifica con los decodificadores del teléfono y la reescribe en PNG
/// con su lado mayor en [lado] px como máximo.
Future<Uint8List?> _comoPng(Uint8List bytes, int lado) async {
  ui.ImageDescriptor? descriptor;
  ui.Codec? codec;
  ui.Image? imagen;
  try {
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    descriptor = await ui.ImageDescriptor.encoded(buffer);
    final (ancho, alto) = (descriptor.width, descriptor.height);
    if (ancho <= 0 || alto <= 0) return null;
    final escala = (ancho >= alto ? lado / ancho : lado / alto).clamp(0.0, 1.0);
    codec = await descriptor.instantiateCodec(
      targetWidth: (ancho * escala).round().clamp(1, ancho),
      targetHeight: (alto * escala).round().clamp(1, alto),
    );
    imagen = (await codec.getNextFrame()).image;
    final datos = await imagen.toByteData(format: ui.ImageByteFormat.png);
    return datos?.buffer.asUint8List();
  } catch (_) {
    return null;
  } finally {
    imagen?.dispose();
    codec?.dispose();
    descriptor?.dispose();
  }
}
