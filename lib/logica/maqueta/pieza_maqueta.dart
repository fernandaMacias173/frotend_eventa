// Maqueta Visual (DERCAS 12.7, v2.29): piezas con precio propio.
// Una pieza es una foto recortada ligada a un artículo del catálogo, con su
// propio nombre y precio para la cotización. Vive solo en el teléfono y no
// cambia el Inventario.

/// Prefijo de la clave de una pieza en la maqueta y en el Cotizador; la
/// clave de un artículo normal es su `inventarioId`.
const prefijoPieza = 'pieza:';

const maxNombrePieza = 60;

/// Tope máximo que se puede escribir para una pieza nueva.
const maxTopePieza = 9999;

/// Dos tipos de pieza:
/// * **Libre** ([inventarioId] null): producto que aún no está en el
///   Inventario; tiene categoría, nombre, precio y, si el dueño quiere, un
///   [tope] de unidades (sin tope no tiene límite).
///   Su línea del Cotizador usa como `inventarioId` la clave `pieza:<id>`.
/// * **Basada en un artículo**: hereda su `inventarioId`, regla de cobro,
///   control y stock, con su propio nombre y precio.
class PiezaMaqueta {
  const PiezaMaqueta({
    required this.id,
    this.inventarioId,
    this.categoria = '',
    this.tope,
    required this.nombre,
    required this.precioCentavos,
    required this.archivo,
    required this.proporcion,
  });

  final String id;

  /// Artículo del Inventario en que se basa; null en una pieza libre.
  final String? inventarioId;

  /// Categoría del negocio de una pieza libre (para su ícono o dibujo).
  final String categoria;

  /// Unidades disponibles de una pieza libre (null = sin límite). Solo se
  /// guarda en el teléfono; no es stock de Firestore (DERCAS 12.7, v2.29).
  final int? tope;
  final String nombre;
  final int precioCentavos;

  /// Nombre del PNG dentro de la carpeta de piezas.
  final String archivo;

  /// Ancho / alto del recorte.
  final double proporcion;

  String get clave => '$prefijoPieza$id';
  bool get esLibre => inventarioId == null;

  /// Cambia tipo, categoría, nombre o precio (el PNG no cambia).
  PiezaMaqueta con({
    required String? inventarioId,
    required String categoria,
    required String nombre,
    required int precioCentavos,
    int? tope,
  }) =>
      PiezaMaqueta(
        id: id,
        inventarioId: inventarioId,
        categoria: categoria,
        // Una pieza basada en un artículo usa su stock: no lleva tope propio.
        tope: inventarioId == null ? tope : null,
        nombre: nombre,
        precioCentavos: precioCentavos,
        archivo: archivo,
        proporcion: proporcion,
      );

  Map<String, Object?> aJson() => {
        'id': id,
        if (inventarioId != null) 'inventarioId': inventarioId,
        'categoria': categoria,
        if (tope != null) 'tope': tope,
        'nombre': nombre,
        'precio': precioCentavos,
        'archivo': archivo,
        'proporcion': proporcion,
      };

  /// Lanza [TypeError] si el JSON está dañado.
  factory PiezaMaqueta.desdeJson(Map<String, Object?> j) => PiezaMaqueta(
        id: j['id']! as String,
        inventarioId: j['inventarioId'] as String?,
        categoria: j['categoria'] as String? ?? '',
        tope: (j['tope'] as num?)?.toInt(),
        nombre: j['nombre']! as String,
        precioCentavos: (j['precio']! as num).toInt(),
        archivo: j['archivo']! as String,
        proporcion: (j['proporcion']! as num).toDouble(),
      );
}

/// true si el `inventarioId` de una línea es el de una pieza libre (no
/// existe en el Inventario).
bool esIdDePiezaLibre(String inventarioId) => inventarioId.startsWith(prefijoPieza);

/// Mensaje de error del nombre de la pieza, o null si es válido.
String? validarNombrePieza(String nombre) {
  final n = nombre.trim();
  if (n.isEmpty) return 'Escribe el nombre de la pieza.';
  if (n.length > maxNombrePieza) return 'El nombre admite hasta $maxNombrePieza caracteres.';
  return null;
}

/// Mensaje de error de la categoría de una pieza libre, o null.
String? validarCategoriaPieza(String categoria) =>
    categoria.trim().isEmpty ? 'Elige la categoría de la pieza.' : null;

/// Mensaje de error del precio (en centavos), o null si es válido.
String? validarPrecioPieza(int? centavos) {
  if (centavos == null || centavos <= 0) return 'Escribe el precio de la pieza (mayor que 0).';
  return null;
}

/// Lee el tope escrito por el dueño: vacío = sin límite.
({int? tope, String? error}) leerTopePieza(String texto) {
  final t = texto.trim();
  if (t.isEmpty) return (tope: null, error: null);
  final n = int.tryParse(t);
  if (n == null || n < 1 || n > maxTopePieza) {
    return (tope: null, error: 'Escribe una cantidad entera de 1 a $maxTopePieza, o déjalo vacío.');
  }
  return (tope: n, error: null);
}
