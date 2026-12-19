// Maqueta Visual (DERCAS 12.7): recorte de fondo con el borrador manual.
// La máscara de opacidad (0–255) se pinta con el dedo. Funciones puras.
import 'dart:math' as math;
import 'dart:typed_data';

/// Un trazo del borrador manual, en coordenadas de la imagen.
class Trazo {
  Trazo({required this.radio, required this.restaurar}) : puntos = [];
  final double radio;

  /// true: devuelve la opacidad (deshace lo borrado de más).
  final bool restaurar;
  final List<({double x, double y})> puntos;
}

/// Pinta [t] sobre la máscara (0 = borrar, 255 = restaurar).
void aplicarTrazo(Uint8List mascara, int ancho, int alto, Trazo t) {
  if (t.puntos.isEmpty) return;
  final valor = t.restaurar ? 255 : 0;
  final r = t.radio, r2 = r * r;
  void sello(double cx, double cy) {
    final x0 = math.max(0, (cx - r).floor()), x1 = math.min(ancho - 1, (cx + r).ceil());
    final y0 = math.max(0, (cy - r).floor()), y1 = math.min(alto - 1, (cy + r).ceil());
    for (var y = y0; y <= y1; y++) {
      final dy = y - cy;
      for (var x = x0; x <= x1; x++) {
        final dx = x - cx;
        if (dx * dx + dy * dy <= r2) mascara[y * ancho + x] = valor;
      }
    }
  }

  var anterior = t.puntos.first;
  sello(anterior.x, anterior.y);
  for (final p in t.puntos.skip(1)) {
    // Sellos cada medio radio para que el trazo no quede punteado.
    final dist = math.sqrt(math.pow(p.x - anterior.x, 2) + math.pow(p.y - anterior.y, 2));
    final pasos = math.max(1, (dist / math.max(r / 2, 1)).ceil());
    for (var i = 1; i <= pasos; i++) {
      sello(anterior.x + (p.x - anterior.x) * i / pasos, anterior.y + (p.y - anterior.y) * i / pasos);
    }
    anterior = p;
  }
}

/// Píxeles premultiplicados listos para `decodeImageFromPixels` (dart:ui
/// los interpreta premultiplicados; comprobado en esta versión de Flutter).
Uint8List componerPremultiplicado(Uint8List rgbaDirecto, Uint8List mascara) {
  final salida = Uint8List(rgbaDirecto.length);
  for (var px = 0; px < mascara.length; px++) {
    final i = px * 4;
    final a = rgbaDirecto[i + 3] * mascara[px] ~/ 255;
    salida[i] = rgbaDirecto[i] * a ~/ 255;
    salida[i + 1] = rgbaDirecto[i + 1] * a ~/ 255;
    salida[i + 2] = rgbaDirecto[i + 2] * a ~/ 255;
    salida[i + 3] = a;
  }
  return salida;
}

/// Recorta la imagen al objeto visible (con 2 px de margen), para que en el
/// lienzo el marco de selección se ajuste al pastel y no a toda la foto.
/// Devuelve null si no quedó ningún píxel visible.
({Uint8List rgba, int ancho, int alto})? recortarAlContenido(Uint8List rgba, int ancho, int alto) {
  var x0 = ancho, y0 = alto, x1 = -1, y1 = -1;
  for (var y = 0; y < alto; y++) {
    for (var x = 0; x < ancho; x++) {
      if (rgba[(y * ancho + x) * 4 + 3] > 8) {
        if (x < x0) x0 = x;
        if (x > x1) x1 = x;
        if (y < y0) y0 = y;
        if (y > y1) y1 = y;
      }
    }
  }
  if (x1 < 0) return null;
  x0 = math.max(0, x0 - 2);
  y0 = math.max(0, y0 - 2);
  x1 = math.min(ancho - 1, x1 + 2);
  y1 = math.min(alto - 1, y1 + 2);
  final w = x1 - x0 + 1, h = y1 - y0 + 1;
  final salida = Uint8List(w * h * 4);
  for (var y = 0; y < h; y++) {
    salida.setRange(y * w * 4, (y + 1) * w * 4, rgba, ((y0 + y) * ancho + x0) * 4);
  }
  return (rgba: salida, ancho: w, alto: h);
}
