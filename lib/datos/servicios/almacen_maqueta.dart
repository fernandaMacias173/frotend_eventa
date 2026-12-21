import 'dart:typed_data';

import '../../logica/maqueta/pieza_maqueta.dart';
import '../../logica/maqueta/plantilla_maqueta.dart';

/// Recorte (PNG transparente) de un artículo.
class RecorteArticulo {
  const RecorteArticulo(this.ruta, this.proporcion);

  /// Dónde está la imagen; lo resuelve `ImagenMaqueta`: archivo del teléfono,
  /// `negocios/...` privado del Worker o `memoria:` (solo esta sesión).
  final String ruta;

  /// Ancho / alto del recorte.
  final double proporcion;
}

/// Lo que guarda la Maqueta Visual (DERCAS 12.7). Lo implementan el almacén
/// del teléfono (`MaquetaLocal`) y el sincronizado con Firestore y el Worker
/// (`MaquetaSincronizada`, v2.31). Las imágenes llegan siempre como bytes: así
/// la misma pantalla funciona en el teléfono y en la web.
abstract class AlmacenMaqueta {
  /// inventarioId → recorte.
  Future<Map<String, RecorteArticulo>> cargarRecortes();
  Future<RecorteArticulo> guardarRecorte(String inventarioId, Uint8List png, double proporcion);
  Future<void> quitarRecorte(String inventarioId);

  /// Fotos de espacios del cliente: **nunca se suben** (DERCAS 18).
  Future<List<String>> cargarFondos();
  Future<String> guardarFondo(Uint8List foto);

  String rutaPieza(PiezaMaqueta p);
  Future<List<PiezaMaqueta>> cargarPiezas();
  Future<PiezaMaqueta> crearPieza({
    required String? inventarioId,
    String categoria = '',
    int? tope,
    required String nombre,
    required int precioCentavos,
    required Uint8List png,
    required double proporcion,
  });
  Future<void> actualizarPieza(PiezaMaqueta pieza);
  Future<void> quitarPieza(PiezaMaqueta pieza);

  Future<List<PlantillaMaqueta>> cargarPlantillas();
  Future<void> guardarPlantillas(List<PlantillaMaqueta> plantillas);
}

/// Imágenes que solo viven mientras la app está abierta (`memoria:N`): las
/// fotos del espacio en la web, que no se suben ni se guardan.
class ImagenesEnMemoria {
  ImagenesEnMemoria._();

  static const prefijo = 'memoria:';
  static final _imagenes = <String, Uint8List>{};
  static var _siguiente = 0;

  static String guardar(Uint8List bytes) {
    final ruta = '$prefijo${_siguiente++}';
    _imagenes[ruta] = bytes;
    return ruta;
  }

  static Uint8List? leer(String ruta) => _imagenes[ruta];

  static void quitar(String ruta) => _imagenes.remove(ruta);
}
