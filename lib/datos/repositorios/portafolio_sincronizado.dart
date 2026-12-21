import '../../core/utilidades/foto_jpeg.dart';
import 'dart:async';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../logica/portafolio.dart';
import '../servicios/imagenes_privadas.dart';
import 'portafolio_repositorio.dart';

/// Portafolio sincronizado entre teléfono y web (DERCAS 12.2 y 22.1, v2.31):
/// datos en `Negocios/{uid}/Portafolio/{id}` y foto JPEG privada en el Worker.
/// La foto se sube **antes** de escribir el documento, así nunca queda un
/// trabajo apuntando a una foto que no existe.
class PortafolioSincronizado implements PortafolioRepositorio {
  PortafolioSincronizado({required this.uid, required FirebaseFirestore firestore, required this.imagenes, this.migrar})
      : _col = firestore.collection('Negocios/$uid/Portafolio');

  final String uid;
  final ImagenesPrivadas imagenes;

  /// En el teléfono: sube una vez la copia local antes de mostrar la lista.
  final Future<void> Function(PortafolioSincronizado nube)? migrar;
  Future<void>? _migracion;
  final CollectionReference<Map<String, dynamic>> _col;

  String rutaFoto(String id) => 'negocios/$uid/portafolio/$id.jpg';

  static TrabajoPortafolio? _desde(DocumentSnapshot<Map<String, dynamic>> d) =>
      TrabajoPortafolio.desdeMapa({...?d.data(), 'id': d.id});

  Map<String, Object> _mapa(TrabajoPortafolio t) => {
        'titulo': t.titulo.trim(),
        'categoria': t.categoria.trim(),
        'orden': t.orden.clamp(0, PortafolioReglas.maxOrden),
        'fechaClave': t.fechaClave,
        'fotoPath': rutaFoto(t.id),
      };

  /// Lectura directa, sin migrar (la usa la propia migración).
  Future<List<TrabajoPortafolio>> leerTodos() => _leer();

  Future<List<TrabajoPortafolio>> _leer() async =>
      PortafolioReglas.ordenar((await _col.get()).docs.map(_desde).whereType<TrabajoPortafolio>());

  @override
  Stream<List<TrabajoPortafolio>> observar() async* {
    final m = migrar;
    if (m != null) {
      // Si falla (sin red, topes), se muestra lo sincronizado y se reintenta
      // en la próxima apertura: la copia local sigue intacta.
      await (_migracion ??= m(this).then((_) {}, onError: (_) => _migracion = null));
    }
    yield* _col.snapshots().map((s) => PortafolioReglas.ordenar(s.docs.map(_desde).whereType<TrabajoPortafolio>()));
  }

  @override
  Future<void> agregar({required Uint8List foto, required String titulo, required String categoria, String fechaClave = ''}) async {
    final lista = await _leer();
    if (lista.length >= PortafolioReglas.maxTrabajos) {
      throw StateError('Llegaste al máximo de ${PortafolioReglas.maxTrabajos} trabajos. Borra uno para agregar otro.');
    }
    await guardarConId(
      TrabajoPortafolio(
        id: _col.doc().id,
        titulo: titulo,
        categoria: categoria,
        fotoPath: '',
        orden: PortafolioReglas.siguienteOrden(lista),
        fechaClave: fechaClave,
      ),
      foto,
    );
  }

  /// El Worker solo acepta JPEG de hasta 1 MB: se avisa antes de enviar, con
  /// un mensaje claro, en lugar de esperar su rechazo.
  static void validarFoto(Uint8List foto) {
    if (!esJpeg(foto)) {
      throw const ErrorImagenPrivada('La foto debe ser JPG. Elige otra foto o tómala con la cámara.');
    }
    if (foto.length > maxBytesFotoPortafolio) {
      throw const ErrorImagenPrivada('La foto es muy pesada (máximo 1 MB). Elige otra foto.');
    }
  }

  /// Sube la foto y crea el trabajo con su id (también para la migración).
  Future<void> guardarConId(TrabajoPortafolio t, Uint8List foto) async {
    validarFoto(foto);
    await imagenes.subir(rutaFoto(t.id), foto);
    final ahora = FieldValue.serverTimestamp();
    try {
      await _col.doc(t.id).set({..._mapa(t), 'creadoEn': ahora, 'actualizadoEn': ahora});
    } catch (_) {
      // Sin documento la foto sobra: se intenta borrar y se avisa del error.
      unawaited(imagenes.borrar(rutaFoto(t.id)).then((_) {}, onError: (_) {}));
      rethrow;
    }
  }

  @override
  Future<void> actualizar(TrabajoPortafolio trabajo, {Uint8List? foto}) async {
    if (foto != null) {
      validarFoto(foto);
      await imagenes.subir(rutaFoto(trabajo.id), foto);
    }
    await _col.doc(trabajo.id).update({..._mapa(trabajo), 'actualizadoEn': FieldValue.serverTimestamp()});
  }

  @override
  Future<void> eliminar(String id) async {
    await _col.doc(id).delete();
    // Si falla, la foto queda huérfana pero privada; el borrado de cuenta la limpia.
    try {
      await imagenes.borrar(rutaFoto(id));
    } catch (_) {}
  }

  @override
  Future<void> reordenar(List<TrabajoPortafolio> enOrden) async {
    final lote = _col.firestore.batch();
    for (final (i, t) in enOrden.indexed) {
      lote.update(_col.doc(t.id), {'orden': i.clamp(0, PortafolioReglas.maxOrden), 'actualizadoEn': FieldValue.serverTimestamp()});
    }
    await lote.commit();
  }

  @override
  Future<Uint8List?> foto(TrabajoPortafolio trabajo) async {
    if (!rutaImagenValida(trabajo.fotoPath)) return null;
    try {
      return await imagenes.leer(trabajo.fotoPath);
    } catch (_) {
      return null;
    }
  }
}
