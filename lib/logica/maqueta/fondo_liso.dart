// Maqueta Visual (DERCAS 12.7, v2.29): "Quitar fondo automático" local para
// fondos lisos (pared, mantel, fondo blanco de catálogo). Gratis y sin
// internet: la foto no sale del teléfono. Funciones puras.
import 'dart:typed_data';

/// Tolerancia por defecto (0 = solo el color exacto del fondo, 100 = muy
/// permisiva).
const toleranciaFondoPorDefecto = 30;

/// Parte de un color del borde que cuenta como "fondo": un color que aparece
/// en menos del 8 % del borde se toma como parte del objeto que toca el borde.
const _fraccionMinimaBorde = 0.08;

/// Distancia máxima de color (RGB) para una tolerancia de 0 a 100.
int umbralColor(int tolerancia) => 8 + (tolerancia.clamp(0, 100) * 3) ~/ 2;

/// Resultado del fondo automático.
class FondoLiso {
  const FondoLiso(this.mascara, this.fraccionQuitada);

  /// Opacidad por píxel: 0 = fondo quitado, 255 = objeto (borde suavizado).
  final Uint8List mascara;

  /// Parte de la imagen que se volvió transparente (0–1).
  final double fraccionQuitada;

  /// Si casi nada o casi todo se quitó, el fondo no era liso.
  bool get encontrado => fraccionQuitada >= 0.03 && fraccionQuitada <= 0.97;
}

/// Quita el fondo liso de [rgba] (RGBA sin premultiplicar).
///
/// 1. Toma los colores dominantes del borde de la foto (el fondo).
/// 2. Desde los píxeles del borde con esos colores, se extiende a los
///    vecinos de color parecido al píxel del borde donde empezó. Así un
///    fondo con dos tonos (pared y piso) o con un degradado suave se quita,
///    y un objeto que toca el borde no.
/// 3. Suaviza un píxel del contorno para que no quede dentado.
FondoLiso quitarFondoLiso(Uint8List rgba, int ancho, int alto, {int tolerancia = toleranciaFondoPorDefecto}) {
  final total = ancho * alto;
  final mascara = Uint8List(total)..fillRange(0, total, 255);
  if (total == 0) return FondoLiso(mascara, 0);
  final umbral = umbralColor(tolerancia);
  final umbral2 = umbral * umbral;

  int dist2(int a, int b) {
    final dr = rgba[a * 4] - rgba[b * 4];
    final dg = rgba[a * 4 + 1] - rgba[b * 4 + 1];
    final db = rgba[a * 4 + 2] - rgba[b * 4 + 2];
    return dr * dr + dg * dg + db * db;
  }

  // Píxeles del borde, sin repetir las esquinas.
  final borde = <int>[
    for (var x = 0; x < ancho; x++) x,
    if (alto > 1)
      for (var x = 0; x < ancho; x++) (alto - 1) * ancho + x,
    for (var y = 1; y < alto - 1; y++) y * ancho,
    if (ancho > 1)
      for (var y = 1; y < alto - 1; y++) y * ancho + ancho - 1,
  ];

  // Colores dominantes del borde: cubos de 32 niveles por canal.
  int cubo(int p) => (rgba[p * 4] >> 5) << 6 | (rgba[p * 4 + 1] >> 5) << 3 | rgba[p * 4 + 2] >> 5;
  final conteo = <int, int>{};
  for (final p in borde) {
    conteo.update(cubo(p), (n) => n + 1, ifAbsent: () => 1);
  }
  final dominantes = {
    for (final MapEntry(:key, :value) in conteo.entries)
      if (value >= borde.length * _fraccionMinimaBorde) key,
  };

  // Relleno desde el borde. `semilla` guarda de qué píxel del borde viene
  // cada píxel de fondo, para comparar contra ese color.
  final semilla = Int32List(total)..fillRange(0, total, -1);
  final cola = Int32List(total);
  var inicio = 0, fin = 0;
  for (final p in borde) {
    final transparente = rgba[p * 4 + 3] < 16;
    if (semilla[p] < 0 && (transparente || dominantes.contains(cubo(p)))) {
      semilla[p] = p;
      cola[fin++] = p;
    }
  }
  while (inicio < fin) {
    final p = cola[inicio++];
    final s = semilla[p];
    final x = p % ancho, y = p ~/ ancho;
    void probar(int v) {
      if (semilla[v] >= 0) return;
      if (rgba[v * 4 + 3] < 16 || dist2(v, s) <= umbral2) {
        semilla[v] = s;
        cola[fin++] = v;
      }
    }

    if (x > 0) probar(p - 1);
    if (x < ancho - 1) probar(p + 1);
    if (y > 0) probar(p - ancho);
    if (y < alto - 1) probar(p + ancho);
  }
  for (var i = 0; i < fin; i++) {
    mascara[cola[i]] = 0;
  }

  // Contorno suave: un objeto pegado al fondo queda semitransparente.
  final suavizar = <int>[];
  for (var p = 0; p < total; p++) {
    if (mascara[p] == 0) continue;
    final x = p % ancho, y = p ~/ ancho;
    final tocaFondo = (x > 0 && mascara[p - 1] == 0) ||
        (x < ancho - 1 && mascara[p + 1] == 0) ||
        (y > 0 && mascara[p - ancho] == 0) ||
        (y < alto - 1 && mascara[p + ancho] == 0);
    if (tocaFondo) suavizar.add(p);
  }
  for (final p in suavizar) {
    mascara[p] = 170;
  }
  return FondoLiso(mascara, fin / total);
}
