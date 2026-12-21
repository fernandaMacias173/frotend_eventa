// Conversión a JPEG con las APIs del navegador (createImageBitmap y
// OffscreenCanvas), mediante dart:js_interop del SDK: sin paquetes nuevos.
import 'dart:js_interop';
import 'dart:math' as math;
import 'dart:typed_data';

import '../tema/colores.dart';
import 'foto_jpeg.dart' show maxBytesFotoPortafolio;

@JS('Blob')
extension type _Blob._(JSObject _) implements JSObject {
  external factory _Blob(JSArray<JSAny> partes);
  external JSPromise<JSArrayBuffer> arrayBuffer();
}

extension type _Bitmap._(JSObject _) implements JSObject {
  external int get width;
  external int get height;
  external void close();
}

@JS('createImageBitmap')
external JSPromise<_Bitmap> _crearBitmap(_Blob blob);

extension type _Contexto._(JSObject _) implements JSObject {
  external set fillStyle(JSString valor);
  external void fillRect(num x, num y, num ancho, num alto);
  external void drawImage(_Bitmap imagen, num x, num y, num ancho, num alto);
}

extension type _OpcionesJpeg._(JSObject _) implements JSObject {
  external factory _OpcionesJpeg({JSString type, JSNumber quality});
}

@JS('OffscreenCanvas')
extension type _Lienzo._(JSObject _) implements JSObject {
  external factory _Lienzo(int ancho, int alto);
  external _Contexto? getContext(String tipo);
  external JSPromise<_Blob> convertToBlob(_OpcionesJpeg opciones);
}

/// Superficie de la paleta (DERCAS 19.3) como color CSS, para el fondo de las
/// imágenes con transparencia: JPEG no la admite.
String get _fondoCss => '#${(ColoresEventa.superficie.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

Future<Uint8List> aJpeg(Uint8List bytes, int maxLado) async {
  final imagen = await _crearBitmap(_Blob(<JSAny>[bytes.toJS].toJS)).toDart;
  try {
    final escala = math.min(1.0, maxLado / math.max(imagen.width, imagen.height));
    final ancho = math.max(1, (imagen.width * escala).round());
    final alto = math.max(1, (imagen.height * escala).round());
    final lienzo = _Lienzo(ancho, alto);
    final contexto = lienzo.getContext('2d');
    if (contexto == null) throw StateError('Sin lienzo 2D');
    contexto
      ..fillStyle = _fondoCss.toJS
      ..fillRect(0, 0, ancho, alto)
      ..drawImage(imagen, 0, 0, ancho, alto);
    // Se baja la calidad hasta que quepa en 1 MB.
    Uint8List? resultado;
    for (final calidad in const [0.85, 0.75, 0.6, 0.45]) {
      final blob = await lienzo.convertToBlob(_OpcionesJpeg(type: 'image/jpeg'.toJS, quality: calidad.toJS)).toDart;
      resultado = (await blob.arrayBuffer().toDart).toDart.asUint8List();
      if (resultado.length <= maxBytesFotoPortafolio) break;
    }
    return resultado!;
  } finally {
    imagen.close();
  }
}
