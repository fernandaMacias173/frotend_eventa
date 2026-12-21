import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../logica/maqueta/pieza_maqueta.dart';
import '../../logica/maqueta/plantilla_maqueta.dart';
import '../../core/plataforma.dart';
import 'almacen_maqueta.dart';
import 'imagenes_privadas.dart';
import 'maqueta_sincronizada.dart';
import 'migracion_sincronizacion.dart';

export 'almacen_maqueta.dart' show AlmacenMaqueta, RecorteArticulo;

/// Maqueta Visual (DERCAS 12.7): todo lo que la maqueta guarda vive en la
/// carpeta privada de la app, separada por cuenta (`uid`). No se sube nada
/// a Firestore ni a Cloudinary; se borra al desinstalar la app.
class MaquetaLocal implements AlmacenMaqueta {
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
  @override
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

  /// Guarda el PNG recortado como recorte del artículo (reemplaza el anterior).
  @override
  Future<RecorteArticulo> guardarRecorte(String inventarioId, Uint8List png, double proporcion) async {
    await _carpetaRecortes.create(recursive: true);
    final recortes = await cargarRecortes();
    final anterior = recortes[inventarioId];
    final destino = '${_carpetaRecortes.path}/${inventarioId}_${DateTime.now().microsecondsSinceEpoch}.png';
    await File(destino).writeAsBytes(png, flush: true);
    final nuevo = RecorteArticulo(destino, proporcion);
    recortes[inventarioId] = nuevo;
    await _guardarIndiceRecortes(recortes);
    if (anterior != null) await _borrar(anterior.ruta);
    return nuevo;
  }

  @override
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
  @override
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

  @override
  Future<String> guardarFondo(Uint8List foto) async {
    await _carpetaFondos.create(recursive: true);
    final destino = '${_carpetaFondos.path}/fondo_${DateTime.now().microsecondsSinceEpoch}.jpg';
    await File(destino).writeAsBytes(foto, flush: true);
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

  // --- Piezas con precio propio (v2.29) -----------------------------------

  File get _indicePiezas => File('${carpeta.path}/piezas.json');
  Directory get _carpetaPiezas => Directory('${carpeta.path}/piezas');

  /// Ruta del PNG de una pieza.
  @override
  String rutaPieza(PiezaMaqueta p) => '${_carpetaPiezas.path}/${p.archivo}';

  /// Piezas guardadas; se omiten las dañadas o sin su PNG.
  @override
  Future<List<PiezaMaqueta>> cargarPiezas() async {
    final json = await _leerJson(_indicePiezas);
    if (json is! List) return [];
    final piezas = <PiezaMaqueta>[];
    for (final j in json.whereType<Map>()) {
      try {
        final p = PiezaMaqueta.desdeJson(j.cast<String, Object?>());
        if (await File(rutaPieza(p)).exists()) piezas.add(p);
      } on TypeError {
        // Una pieza dañada no impide leer las demás.
      }
    }
    return piezas;
  }

  Future<void> _guardarIndicePiezas(List<PiezaMaqueta> piezas) =>
      _escribirJson(_indicePiezas, [for (final p in piezas) p.aJson()]);

  /// Crea una pieza guardando el PNG recortado.
  @override
  Future<PiezaMaqueta> crearPieza({
    required String? inventarioId,
    String categoria = '',
    int? tope,
    required String nombre,
    required int precioCentavos,
    required Uint8List png,
    required double proporcion,
  }) async {
    await _carpetaPiezas.create(recursive: true);
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    final pieza = PiezaMaqueta(
      id: id,
      inventarioId: inventarioId,
      categoria: categoria,
      tope: inventarioId == null ? tope : null,
      nombre: nombre.trim(),
      precioCentavos: precioCentavos,
      archivo: 'pieza_$id.png',
      proporcion: proporcion,
    );
    await File(rutaPieza(pieza)).writeAsBytes(png, flush: true);
    await _guardarIndicePiezas([...await cargarPiezas(), pieza]);
    return pieza;
  }

  /// Cambia nombre o precio de una pieza (el PNG no cambia).
  @override
  Future<void> actualizarPieza(PiezaMaqueta pieza) async {
    final piezas = await cargarPiezas();
    await _guardarIndicePiezas([for (final p in piezas) p.id == pieza.id ? pieza : p]);
  }

  @override
  Future<void> quitarPieza(PiezaMaqueta pieza) async {
    final piezas = (await cargarPiezas())..removeWhere((p) => p.id == pieza.id);
    await _guardarIndicePiezas(piezas);
    await _borrar(rutaPieza(pieza));
  }

  // --- Plantillas -----------------------------------------------------------

  File get _indicePlantillas => File('${carpeta.path}/plantillas.json');

  @override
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

  @override
  Future<void> guardarPlantillas(List<PlantillaMaqueta> plantillas) =>
      _escribirJson(_indicePlantillas, [for (final p in plantillas) p.aJson()]);
}

/// Abre el almacén de la cuenta; en pruebas se cambia por una carpeta temporal.
final proveedorAbrirMaquetaLocal = Provider<Future<MaquetaLocal> Function(String uid)>((ref) => MaquetaLocal.abrir);

/// Almacén que usa la pantalla (v2.31): el del teléfono o, con la
/// sincronización encendida, el de Firestore y el Worker. En el teléfono las
/// fotos del espacio siguen en su carpeta local; en la web, solo en memoria.
final proveedorAbrirAlmacenMaqueta = Provider<Future<AlmacenMaqueta> Function(String uid)>((ref) {
  final capacidades = ref.watch(proveedorCapacidades);
  final abrirLocal = ref.watch(proveedorAbrirMaquetaLocal);
  if (!capacidades.sincronizacion) return abrirLocal;
  final imagenes = ref.watch(proveedorImagenesPrivadas);
  return (uid) async {
    final local = capacidades.web ? null : await abrirLocal(uid);
    final nube = MaquetaSincronizada(uid: uid, firestore: FirebaseFirestore.instance, imagenes: imagenes, fondos: local);
    if (local != null) {
      // Sube una vez lo que había en el teléfono. Si falla, se reintenta la
      // próxima vez; los archivos locales no se borran nunca.
      try {
        await MigracionSincronizacion(uid: uid).maqueta(local, nube);
      } catch (_) {}
    }
    return nube;
  };
});
