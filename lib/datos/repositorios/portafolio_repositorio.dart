import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/plataforma.dart';
import '../../core/textos_app.dart';
import '../../logica/portafolio.dart';
import '../servicios/imagenes_privadas.dart';
import 'portafolio_sincronizado.dart';
import '../servicios/migracion_sincronizacion.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Portafolio de trabajos realizados (DERCAS 12.2, v2.15).
///
/// Mientras el Worker no tenga la ruta privada del portafolio (B3), las
/// fotos y su orden se guardan **solo en este teléfono**, en una carpeta
/// privada de la app separada por uid. No se suben a Cloudinary ni a
/// Firestore, así que no son públicas ni se sincronizan entre dispositivos.
abstract class PortafolioRepositorio {
  Stream<List<TrabajoPortafolio>> observar();

  /// Guarda la foto (JPEG ya comprimido) y crea el trabajo al final.
  Future<void> agregar({required Uint8List foto, required String titulo, required String categoria, String fechaClave = ''});

  /// Cambia título, categoría o fecha; si llega [foto], la reemplaza.
  Future<void> actualizar(TrabajoPortafolio trabajo, {Uint8List? foto});

  Future<void> eliminar(String id);

  /// Guarda el orden completo (de la lista ya movida).
  Future<void> reordenar(List<TrabajoPortafolio> enOrden);

  /// Bytes de la foto; null si el archivo ya no existe.
  Future<Uint8List?> foto(TrabajoPortafolio trabajo);
}

class PortafolioLocal implements PortafolioRepositorio {
  PortafolioLocal({String? Function()? uid, Future<Directory> Function()? carpetaBase})
      : _uid = uid ?? (() => FirebaseAuth.instance.currentUser?.uid),
        _carpetaBase = carpetaBase ?? getApplicationDocumentsDirectory;

  /// uid del dueño con sesión: cada cuenta tiene su propia carpeta.
  final String? Function() _uid;
  final Future<Directory> Function() _carpetaBase;
  final _cambios = StreamController<List<TrabajoPortafolio>>.broadcast();

  /// Las escrituras se encadenan para que dos toques seguidos no pisen el índice.
  Future<void> _cola = Future.value();

  Future<Directory> _carpeta() async {
    final uid = _uid();
    if (uid == null || uid.isEmpty || uid.contains(RegExp(r'[/\\.]'))) throw FirebaseAuthException(code: 'user-token-expired');
    final dir = Directory('${(await _carpetaBase()).path}/portafolio/$uid');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  Future<File> _indice() async => File('${(await _carpeta()).path}/indice.json');

  Future<List<TrabajoPortafolio>> _leer() async {
    final f = await _indice();
    if (!await f.exists()) return const [];
    try {
      final datos = jsonDecode(await f.readAsString());
      if (datos is! List) return const [];
      return PortafolioReglas.ordenar(datos.map(TrabajoPortafolio.desdeMapa).whereType<TrabajoPortafolio>());
    } on FormatException {
      return const []; // Índice dañado: se empieza de cero sin cerrar la app.
    }
  }

  Future<void> _escribir(List<TrabajoPortafolio> lista) async {
    final ordenada = PortafolioReglas.renumerar(PortafolioReglas.ordenar(lista));
    final f = await _indice();
    // Primero un temporal y luego se renombra: un corte no deja medio índice.
    final tmp = File('${f.path}.tmp');
    await tmp.writeAsString(jsonEncode([for (final t in ordenada) t.aMapa()]), flush: true);
    await tmp.rename(f.path);
    _cambios.add(ordenada);
  }

  Future<T> _enCola<T>(Future<T> Function() accion) {
    final r = _cola.then((_) => accion());
    _cola = r.then((_) {}, onError: (_) {});
    return r;
  }

  @override
  Stream<List<TrabajoPortafolio>> observar() async* {
    yield await _leer();
    yield* _cambios.stream;
  }

  String _nuevoId() => DateTime.now().microsecondsSinceEpoch.toRadixString(36);

  @override
  Future<void> agregar({required Uint8List foto, required String titulo, required String categoria, String fechaClave = ''}) =>
      _enCola(() async {
        final lista = await _leer();
        final id = _nuevoId();
        final archivo = '$id.jpg';
        await File('${(await _carpeta()).path}/$archivo').writeAsBytes(foto, flush: true);
        await _escribir([
          ...lista,
          TrabajoPortafolio(
            id: id,
            titulo: titulo.trim(),
            categoria: categoria.trim(),
            fotoPath: archivo,
            orden: PortafolioReglas.siguienteOrden(lista),
            fechaClave: fechaClave,
          ),
        ]);
      });

  @override
  Future<void> actualizar(TrabajoPortafolio trabajo, {Uint8List? foto}) => _enCola(() async {
        final lista = await _leer();
        final i = lista.indexWhere((t) => t.id == trabajo.id);
        if (i < 0) throw StateError(textosActuales.portafolioNoExiste);
        var nuevo = trabajo.copiar(titulo: trabajo.titulo.trim(), categoria: trabajo.categoria.trim());
        if (foto != null) {
          // Nombre nuevo para que la vista no muestre la foto anterior en caché.
          final archivo = '${trabajo.id}_${_nuevoId()}.jpg';
          final dir = (await _carpeta()).path;
          await File('$dir/$archivo').writeAsBytes(foto, flush: true);
          await _borrarArchivo(lista[i].fotoPath);
          nuevo = nuevo.copiar(fotoPath: archivo);
        }
        await _escribir([...lista]..[i] = nuevo);
      });

  @override
  Future<void> eliminar(String id) => _enCola(() async {
        final lista = await _leer();
        final t = lista.where((t) => t.id == id).firstOrNull;
        if (t == null) return;
        await _escribir(lista.where((e) => e.id != id).toList());
        await _borrarArchivo(t.fotoPath);
      });

  @override
  Future<void> reordenar(List<TrabajoPortafolio> enOrden) => _enCola(() async {
        final actuales = {for (final t in await _leer()) t.id: t};
        // Solo se reordenan los que aún existen; los demás quedan al final.
        final r = [
          for (final t in enOrden) ?actuales.remove(t.id),
          ...actuales.values,
        ];
        await _escribir([for (final (i, t) in r.indexed) t.copiar(orden: i)]);
      });

  @override
  Future<Uint8List?> foto(TrabajoPortafolio trabajo) async {
    if (trabajo.fotoPath.isEmpty || trabajo.fotoPath.contains('/') || trabajo.fotoPath.contains('\\')) return null;
    final f = File('${(await _carpeta()).path}/${trabajo.fotoPath}');
    return await f.exists() ? f.readAsBytes() : null;
  }

  Future<void> _borrarArchivo(String nombre) async {
    if (nombre.isEmpty || nombre.contains('/') || nombre.contains('\\')) return;
    final f = File('${(await _carpeta()).path}/$nombre');
    if (await f.exists()) await f.delete();
  }
}

/// Navegador (v2.30): el Portafolio vive en el teléfono hasta la
/// sincronización de la Etapa 5. Se ve vacío y no acepta cambios, así el
/// catálogo PDF y el flyer funcionan sin "Trabajos realizados".
class PortafolioNoDisponible implements PortafolioRepositorio {
  const PortafolioNoDisponible();

  static Never _soloTelefono() => throw UnsupportedError(textoSoloTelefono);

  @override
  Stream<List<TrabajoPortafolio>> observar() => Stream.value(const []);

  @override
  Future<void> agregar({required Uint8List foto, required String titulo, required String categoria, String fechaClave = ''}) async =>
      _soloTelefono();

  @override
  Future<void> actualizar(TrabajoPortafolio trabajo, {Uint8List? foto}) async => _soloTelefono();

  @override
  Future<void> eliminar(String id) async => _soloTelefono();

  @override
  Future<void> reordenar(List<TrabajoPortafolio> enOrden) async => _soloTelefono();

  @override
  Future<Uint8List?> foto(TrabajoPortafolio trabajo) async => null;
}

/// v2.31: con la sincronización encendida, el Portafolio vive en Firestore y
/// el Worker (teléfono y web); si no, en el teléfono como hasta ahora.
final proveedorPortafolioRepositorio = Provider<PortafolioRepositorio>((ref) {
  final c = ref.watch(proveedorCapacidades);
  if (c.sincronizacion) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      return PortafolioSincronizado(
        uid: uid,
        firestore: FirebaseFirestore.instance,
        imagenes: ref.watch(proveedorImagenesPrivadas),
        // Solo el teléfono tiene una copia local que subir.
        migrar: c.web ? null : (nube) => MigracionSincronizacion(uid: uid).portafolio(PortafolioLocal(), nube),
      );
    }
  }
  return c.archivosDelTelefono ? PortafolioLocal() : const PortafolioNoDisponible();
});
