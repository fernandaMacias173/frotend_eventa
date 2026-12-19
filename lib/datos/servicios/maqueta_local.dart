import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../logica/maqueta/plantilla_maqueta.dart';

/// Recorte (PNG transparente) de un artículo, guardado en el teléfono.
class RecorteArticulo {
  const RecorteArticulo(this.ruta, this.proporcion);
  final String ruta;

  /// Ancho / alto del recorte.
  final double proporcion;
}

/// Maqueta Visual (DERCAS 12.7): todo lo que la maqueta guarda vive en la
/// carpeta privada de la app, separada por cuenta (`uid`). No se sube nada
/// a Firestore ni a Cloudinary; se borra al desinstalar la app.
class MaquetaLocal {
  MaquetaLocal(this.carpeta);
  final Directory carpeta;

  /// Carpeta de la cuenta dentro de los documentos de la app.
  static Future<MaquetaLocal> abrir(String uid) async {
    final docs = await getApplicationDocumentsDirectory();
    return MaquetaLocal(Directory('${docs.path}/maqueta/$uid'));
  }

  static String _nombre(String ruta) => ruta.split(RegExp(r'[\\/]')).last;

  Future<Object?> _leerJson(File f) async {
    if (!await f.exists()) return null;
    try {
      return jsonDecode(await f.readAsString());
    } on FormatException {
      return null;
    }
  }

  /// Escribe en un temporal y renombra: si la app se cierra a mitad, el
  /// índice anterior queda intacto.
  Future<void> _escribirJson(File f, Object valor) async {
    await carpeta.create(recursive: true);
    final temporal = File('${f.path}.tmp');
    await temporal.writeAsString(jsonEncode(valor));
    await temporal.rename(f.path);
  }

  Future<void> _borrar(String ruta) async {
    final f = File(ruta);
    if (await f.exists()) await f.delete();
  }

  // --- Recortes por artículo ---------------------------------------------

  File get _indiceRecortes => File('${carpeta.path}/recortes.json');
  Directory get _carpetaRecortes => Directory('${carpeta.path}/recortes');

  /// inventarioId → recorte. Se omiten los que perdieron su archivo.
  Future<Map<String, RecorteArticulo>> cargarRecortes() async {
    final json = await _leerJson(_indiceRecortes);
    if (json is! Map) return {};
    final recortes = <String, RecorteArticulo>{};
    for (final MapEntry(:key, :value) in json.entries) {
      if (key is! String || value is! Map) continue;
      final archivo = value['archivo'], proporcion = value['proporcion'];
      if (archivo is! String || proporcion is! num) continue;
      final ruta = '${_carpetaRecortes.path}/$archivo';
      if (await File(ruta).exists()) recortes[key] = RecorteArticulo(ruta, proporcion.toDouble());
    }
    return recortes;
  }

  Future<void> _guardarIndiceRecortes(Map<String, RecorteArticulo> recortes) => _escribirJson(_indiceRecortes, {
        for (final MapEntry(:key, :value) in recortes.entries) key: {'archivo': _nombre(value.ruta), 'proporcion': value.proporcion},
      });

  /// Copia el PNG recortado como recorte del artículo (reemplaza el anterior).
  Future<RecorteArticulo> guardarRecorte(String inventarioId, String rutaPng, double proporcion) async {
    await _carpetaRecortes.create(recursive: true);
    final recortes = await cargarRecortes();
    final anterior = recortes[inventarioId];
    final destino = '${_carpetaRecortes.path}/${inventarioId}_${DateTime.now().microsecondsSinceEpoch}.png';
    await File(rutaPng).copy(destino);
    final nuevo = RecorteArticulo(destino, proporcion);
    recortes[inventarioId] = nuevo;
    await _guardarIndiceRecortes(recortes);
    if (anterior != null) await _borrar(anterior.ruta);
    return nuevo;
  }

  Future<void> quitarRecorte(String inventarioId) async {
    final recortes = await cargarRecortes();
    final anterior = recortes.remove(inventarioId);
    await _guardarIndiceRecortes(recortes);
    if (anterior != null) await _borrar(anterior.ruta);
  }

  // --- Fotos de espacios (fondos del lienzo) ------------------------------

  /// Máximo de fotos de espacios; al pasarse se borra la más vieja.
  static const maxFondos = 20;

  File get _indiceFondos => File('${carpeta.path}/fondos.json');
  Directory get _carpetaFondos => Directory('${carpeta.path}/fondos');

  /// Fotos de espacios, de la más reciente a la más vieja.
  Future<List<String>> cargarFondos() async {
    final json = await _leerJson(_indiceFondos);
    if (json is! List) return [];
    final rutas = <String>[];
    for (final n in json.whereType<String>()) {
      final ruta = '${_carpetaFondos.path}/$n';
      if (await File(ruta).exists()) rutas.add(ruta);
    }
    return rutas;
  }

  Future<String> guardarFondo(String rutaOrigen) async {
    await _carpetaFondos.create(recursive: true);
    final destino = '${_carpetaFondos.path}/fondo_${DateTime.now().microsecondsSinceEpoch}.jpg';
    await File(rutaOrigen).copy(destino);
    final rutas = [destino, ...await cargarFondos()];
    while (rutas.length > maxFondos) {
      await _borrar(rutas.removeLast());
    }
    await _escribirJson(_indiceFondos, [for (final r in rutas) _nombre(r)]);
    return destino;
  }

  Future<void> quitarFondo(String ruta) async {
    final rutas = (await cargarFondos())..remove(ruta);
    await _borrar(ruta);
    await _escribirJson(_indiceFondos, [for (final r in rutas) _nombre(r)]);
  }

  // --- Plantillas -----------------------------------------------------------

  File get _indicePlantillas => File('${carpeta.path}/plantillas.json');

  Future<List<PlantillaMaqueta>> cargarPlantillas() async {
    final json = await _leerJson(_indicePlantillas);
    if (json is! List) return [];
    final plantillas = <PlantillaMaqueta>[];
    for (final p in json.whereType<Map>()) {
      try {
        plantillas.add(PlantillaMaqueta.desdeJson(p.cast<String, Object?>()));
      } on TypeError {
        // Una plantilla dañada no impide leer las demás.
      }
    }
    return plantillas;
  }

  Future<void> guardarPlantillas(List<PlantillaMaqueta> plantillas) =>
      _escribirJson(_indicePlantillas, [for (final p in plantillas) p.aJson()]);
}

/// Abre el almacén de la cuenta; en pruebas se cambia por una carpeta temporal.
final proveedorAbrirMaquetaLocal = Provider<Future<MaquetaLocal> Function(String uid)>((ref) => MaquetaLocal.abrir);
