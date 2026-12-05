import '../cotizacion.dart';
import 'texto_voz.dart';

/// Una línea dictada: "50 platos a 10 dólares".
class LineaDictada {
  const LineaDictada({required this.cantidad, required this.producto, this.precioCentavos});

  final int cantidad;
  final String producto;

  /// Precio dictado por unidad; null si no se dijo (se toma del catálogo).
  final int? precioCentavos;

  int? get subtotalCentavos => precioCentavos == null ? null : cantidad * precioCentavos!;
}

/// Presupuesto rápido (F13, DERCAS 19.6 y v2.12): solo calcula, no guarda.
/// Dinero en centavos enteros (DERCAS 22.2). Sin margen: el catálogo no
/// guarda costos.
class PresupuestoVoz {
  PresupuestoVoz._();

  // Cada línea empieza con una cantidad y termina donde empieza la siguiente
  // ("… y 5 mesas", "…, 3 manteles") o al final. Las comas que quedan tras
  // TextoVoz son decimales ("2,50").
  static final _linea = RegExp(
    r'(\d+) ([a-z][a-z ]*?)(?: (?:a|por|de|en|cuestan?|vale|valen|a precio de) \$? ?(\d+(?:[.,]\d{1,2})?)'
    r'(?: ?(?:dolar(?:es)?|usd|\$))?(?: (?:con|y) (\d{1,2})(?: centavos?)?)?(?: (?:c/u|cada una?|la unidad|cada uno|por unidad|c u))?)?'
    r'(?= (?:y |mas |e |ademas |tambien )?\d+ [a-z]|$)',
  );

  /// Monto dictado → centavos ("10", "10,50", "10.5" → 1050).
  static int? centavos(String entero, [String? centavosExtra]) {
    final partes = entero.split(RegExp(r'[.,]'));
    final base = int.tryParse(partes[0]);
    if (base == null) return null;
    final dec = partes.length > 1 ? int.parse(partes[1].padRight(2, '0')) : int.tryParse(centavosExtra ?? '') ?? 0;
    return base * 100 + dec;
  }

  /// Extrae las líneas de [texto] normalizado. Las palabras de orden
  /// ("calcula", "cotiza", "presupuesto de") se ignoran.
  static List<LineaDictada> extraer(String texto) {
    // Solo las palabras de orden del inicio; dentro del nombre del producto
    // se conservan ("mesas de madera").
    var t = texto.replaceFirst(
      RegExp(r'^(?:(?:calcula(?:me)?|cotiza(?:me)?|haz(?:me)?|dame|un|una|el|la|de|presupuesto|cotizacion|rapido|total|'
          r'cuanto (?:sale|cuesta|seria|costaria)n?) )+'),
      '',
    );
    t = t.replaceAll(RegExp(r'\s+'), ' ').trim();
    final salida = <LineaDictada>[];
    for (final m in _linea.allMatches(t)) {
      final cantidad = int.parse(m.group(1)!);
      final producto = TextoVoz.recortar(m.group(2)!.replaceAll(RegExp(r'\b(?:dolar(?:es)?|usd)\b'), '').trim());
      if (cantidad <= 0 || producto.isEmpty) continue;
      salida.add(LineaDictada(
        cantidad: cantidad,
        producto: producto,
        precioCentavos: m.group(3) == null ? null : centavos(m.group(3)!, m.group(4)),
      ));
    }
    return salida;
  }

  /// Suma de los subtotales con precio dictado.
  static int total(List<LineaDictada> lineas) =>
      lineas.fold(0, (s, l) => s + (l.subtotalCentavos ?? 0));
}

/// Producto activo del catálogo: [plantilla] es su línea de cotización con
/// cantidad 1 (precio, regla de cobro, control y descuentos por volumen).
class ProductoVoz {
  const ProductoVoz(this.plantilla);

  final LineaCotizacion plantilla;

  String get id => plantilla.inventarioId;
  String get nombre => plantilla.nombre;
  int get precioCentavos => plantilla.precioUnitarioCentavos;
}

/// Búsqueda por nombre aproximado (sin tildes, singular, palabras sueltas).
class BuscadorVoz {
  BuscadorVoz._();

  static Set<String> _palabras(String t) => TextoVoz.normalizar(t)
      .split(' ')
      .where((p) => p.length > 2 && !{'del', 'las', 'los', 'con', 'para'}.contains(p))
      .map(TextoVoz.singular)
      .toSet();

  /// Puntaje 0–1: proporción de palabras dichas presentes en [nombre]. Con
  /// [exacto], la palabra debe ser igual; si no, basta el inicio ("Luis"
  /// también coincide con "Luisa").
  static double parecido(String dicho, String nombre, {bool exacto = false}) {
    final d = _palabras(dicho), n = _palabras(nombre);
    if (d.isEmpty || n.isEmpty) return 0;
    var aciertos = 0;
    for (final p in d) {
      final ok = exacto ? n.contains(p) : n.any((x) => x == p || x.startsWith(p) || p.startsWith(x) && x.length >= 4);
      if (ok) aciertos++;
    }
    return aciertos / d.length;
  }

  /// Coincidencias de [dicho] en [opciones]: primero las que tienen todas las
  /// palabras iguales; luego todas las palabras por inicio; si no, las que
  /// comparten al menos la mitad.
  static List<T> buscar<T>(String dicho, List<T> opciones, String Function(T) nombre) {
    final exactas = [for (final o in opciones) if (parecido(dicho, nombre(o), exacto: true) >= 1) o];
    if (exactas.isNotEmpty) return exactas;
    final conPuntaje = [for (final o in opciones) (o, parecido(dicho, nombre(o)))];
    final completas = [for (final (o, p) in conPuntaje) if (p >= 1) o];
    if (completas.isNotEmpty) return completas;
    return [for (final (o, p) in conPuntaje) if (p >= 0.5) o];
  }
}
