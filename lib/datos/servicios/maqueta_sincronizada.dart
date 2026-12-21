import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../logica/maqueta/pieza_maqueta.dart';
import '../../logica/maqueta/plantilla_maqueta.dart';
import 'almacen_maqueta.dart';
import 'imagenes_privadas.dart';

/// Topes de la Maqueta sincronizada (DERCAS 12.7, v2.31).
class TopesMaqueta {
  TopesMaqueta._();
  static const imagenes = 150;
  static const plantillas = 30;
  static const colocaciones = 200;
}

/// Maqueta sincronizada entre teléfono y web (DERCAS 12.7 y 22.1, v2.31):
/// recortes, piezas y plantillas en `Negocios/{uid}/Maqueta/{id}` y sus PNG
/// privados en el Worker. Las **fotos del espacio del cliente nunca se
/// suben**: van a [fondos] (el teléfono) o, en la web, solo a la memoria.
class MaquetaSincronizada implements AlmacenMaqueta {
  MaquetaSincronizada({required this.uid, required FirebaseFirestore firestore, required this.imagenes, this.fondos})
      : _col = firestore.collection('Negocios/$uid/Maqueta');

  final String uid;
  final ImagenesPrivadas imagenes;

  /// Almacén del teléfono para las fotos del espacio; null en la web.
  final AlmacenMaqueta? fondos;
  final CollectionReference<Map<String, dynamic>> _col;
  final _fondosEnMemoria = <String>[];

  static final _idSeguro = RegExp(r'^[A-Za-z0-9_-]{1,100}$');

  String _ruta(String id) => 'negocios/$uid/maqueta/$id.png';

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> _deTipo(String tipo) async =>
      (await _col.where('tipo', isEqualTo: tipo).get()).docs;

  /// Recortes y piezas juntos no pasan de [TopesMaqueta.imagenes].
  Future<void> _revisarTope({String? reemplaza}) async {
    final docs = [...await _deTipo('recorte'), ...await _deTipo('pieza')];
    if (docs.where((d) => d.id != reemplaza).length >= TopesMaqueta.imagenes) {
      throw StateError('Llegaste al máximo de ${TopesMaqueta.imagenes} imágenes entre piezas y recortes. '
          'Borra alguna para guardar otra.');
    }
  }

  Map<String, Object> _sellos() => {'creadoEn': FieldValue.serverTimestamp(), 'actualizadoEn': FieldValue.serverTimestamp()};

  // --- Recortes -------------------------------------------------------------

  @override
  Future<Map<String, RecorteArticulo>> cargarRecortes() async => {
        for (final d in await _deTipo('recorte'))
          if (d.data() case {'inventarioId': final String inv, 'proporcion': final num p, 'fotoPath': final String ruta})
            inv: RecorteArticulo(ruta, p.toDouble()),
      };

  @override
  Future<RecorteArticulo> guardarRecorte(String inventarioId, Uint8List png, double proporcion) async {
    if (!_idSeguro.hasMatch(inventarioId)) throw StateError('Este artículo no admite recorte sincronizado.');
    final id = 'recorte_$inventarioId';
    await _revisarTope(reemplaza: id);
    final ruta = _ruta(id);
    await imagenes.subir(ruta, png);
    final ref = _col.doc(id);
    if ((await ref.get()).exists) {
      await ref.update({'proporcion': proporcion, 'fotoPath': ruta, 'actualizadoEn': FieldValue.serverTimestamp()});
    } else {
      await ref.set({'tipo': 'recorte', 'inventarioId': inventarioId, 'proporcion': proporcion, 'fotoPath': ruta, ..._sellos()});
    }
    return RecorteArticulo(ruta, proporcion);
  }

  @override
  Future<void> quitarRecorte(String inventarioId) async {
    final id = 'recorte_$inventarioId';
    await _col.doc(id).delete();
    await _borrarImagen(_ruta(id));
  }

  Future<void> _borrarImagen(String ruta) async {
    // Si falla, queda una imagen privada huérfana; el borrado de cuenta la limpia.
    try {
      await imagenes.borrar(ruta);
    } catch (_) {}
  }

  // --- Fotos del espacio: nunca salen del dispositivo ------------------------

  @override
  Future<List<String>> cargarFondos() async => fondos?.cargarFondos() ?? [..._fondosEnMemoria];

  @override
  Future<String> guardarFondo(Uint8List foto) async {
    final local = fondos;
    if (local != null) return local.guardarFondo(foto);
    final ruta = ImagenesEnMemoria.guardar(foto);
    _fondosEnMemoria.insert(0, ruta);
    return ruta;
  }

  // --- Piezas ---------------------------------------------------------------

  @override
  String rutaPieza(PiezaMaqueta p) => p.archivo;

  static PiezaMaqueta? _pieza(QueryDocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data();
    if (m case {'nombre': final String nombre, 'precioCentavos': final int precio, 'proporcion': final num p, 'fotoPath': final String ruta}) {
      return PiezaMaqueta(
        id: d.id,
        inventarioId: m['inventarioId'] as String?,
        categoria: m['categoria'] as String? ?? '',
        tope: (m['tope'] as num?)?.toInt(),
        nombre: nombre,
        precioCentavos: precio,
        archivo: ruta,
        proporcion: p.toDouble(),
      );
    }
    return null;
  }

  @override
  Future<List<PiezaMaqueta>> cargarPiezas() async =>
      [for (final d in await _deTipo('pieza')) ?_pieza(d)];

  Map<String, Object> _camposPieza(PiezaMaqueta p) => {
        'nombre': p.nombre.trim(),
        'precioCentavos': p.precioCentavos,
        'categoria': p.categoria,
        'inventarioId': ?p.inventarioId,
        // Una pieza basada en un artículo usa su stock: no lleva tope propio.
        if (p.inventarioId == null) 'tope': ?p.tope,
      };

  @override
  Future<PiezaMaqueta> crearPieza({
    required String? inventarioId,
    String categoria = '',
    int? tope,
    required String nombre,
    required int precioCentavos,
    required Uint8List png,
    required double proporcion,
  }) =>
      crearPiezaConId(
        id: _col.doc().id,
        inventarioId: inventarioId,
        categoria: categoria,
        tope: tope,
        nombre: nombre,
        precioCentavos: precioCentavos,
        png: png,
        proporcion: proporcion,
      );

  /// Con un id dado: también para subir las piezas que ya estaban en el teléfono.
  Future<PiezaMaqueta> crearPiezaConId({
    required String id,
    required String? inventarioId,
    String categoria = '',
    int? tope,
    required String nombre,
    required int precioCentavos,
    required Uint8List png,
    required double proporcion,
  }) async {
    if (!_idSeguro.hasMatch(id)) throw StateError('Id de pieza no válido.');
    await _revisarTope();
    final pieza = PiezaMaqueta(
      id: id,
      inventarioId: inventarioId,
      categoria: categoria,
      tope: inventarioId == null ? tope : null,
      nombre: nombre.trim(),
      precioCentavos: precioCentavos,
      archivo: _ruta(id),
      proporcion: proporcion,
    );
    await imagenes.subir(pieza.archivo, png);
    await _col.doc(id).set({
      'tipo': 'pieza',
      ..._camposPieza(pieza),
      'proporcion': proporcion,
      'fotoPath': pieza.archivo,
      ..._sellos(),
    });
    return pieza;
  }

  @override
  Future<void> actualizarPieza(PiezaMaqueta pieza) => _col.doc(pieza.id).update({
        ..._camposPieza(pieza),
        if (pieza.inventarioId == null) 'inventarioId': FieldValue.delete(),
        if (pieza.inventarioId != null || pieza.tope == null) 'tope': FieldValue.delete(),
        'actualizadoEn': FieldValue.serverTimestamp(),
      });

  @override
  Future<void> quitarPieza(PiezaMaqueta pieza) async {
    await _col.doc(pieza.id).delete();
    await _borrarImagen(pieza.archivo);
  }

  // --- Plantillas (sin la foto del espacio) ---------------------------------

  @override
  Future<List<PlantillaMaqueta>> cargarPlantillas() async {
    final lista = <PlantillaMaqueta>[];
    for (final d in await _deTipo('plantilla')) {
      final m = d.data();
      try {
        lista.add(PlantillaMaqueta.desdeJson({
          'id': d.id,
          'nombre': m['nombre'],
          'presupuesto': m['presupuestoCentavos'],
          'envio': m['envioCentavos'],
          'colocaciones': m['colocaciones'],
        }));
      } on TypeError {
        // Una plantilla dañada no impide leer las demás.
      }
    }
    return lista;
  }

  Map<String, Object> _camposPlantilla(PlantillaMaqueta p) {
    final j = p.aJson();
    return {
      'nombre': nombrePlantillaValido(p.nombre),
      'presupuestoCentavos': p.presupuestoCentavos,
      'envioCentavos': p.envioCentavos,
      'colocaciones': j['colocaciones']!,
    };
  }

  /// Deja en Firestore exactamente estas plantillas: crea las nuevas, actualiza
  /// las que ya tenían id y borra las que el dueño quitó.
  @override
  Future<void> guardarPlantillas(List<PlantillaMaqueta> plantillas) async {
    if (plantillas.length > TopesMaqueta.plantillas) {
      throw StateError('Llegaste al máximo de ${TopesMaqueta.plantillas} plantillas. Borra una para guardar otra.');
    }
    if (plantillas.any((p) => p.colocaciones.length > TopesMaqueta.colocaciones)) {
      throw StateError('Una plantilla admite hasta ${TopesMaqueta.colocaciones} artículos.');
    }
    final existentes = {for (final d in await _deTipo('plantilla')) d.id};
    final lote = _col.firestore.batch();
    final conservar = <String>{};
    for (final p in plantillas) {
      final id = p.id;
      if (id != null && existentes.contains(id)) {
        conservar.add(id);
        lote.update(_col.doc(id), {..._camposPlantilla(p), 'actualizadoEn': FieldValue.serverTimestamp()});
      } else {
        final ref = id != null && _idSeguro.hasMatch(id) ? _col.doc(id) : _col.doc();
        conservar.add(ref.id);
        lote.set(ref, {'tipo': 'plantilla', ..._camposPlantilla(p), ..._sellos()});
      }
    }
    for (final id in existentes.difference(conservar)) {
      lote.delete(_col.doc(id));
    }
    await lote.commit();
  }
}
