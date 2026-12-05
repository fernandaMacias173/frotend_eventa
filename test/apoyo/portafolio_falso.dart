import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:eventaflex/datos/repositorios/portafolio_repositorio.dart';
import 'package:eventaflex/datos/servicios/salida_imagen.dart';
import 'package:eventaflex/logica/portafolio.dart';

/// PNG válido de 1 × 1 píxel para las fotos de prueba.
final pngPrueba = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

/// Doble en memoria del portafolio.
class PortafolioFalso implements PortafolioRepositorio {
  PortafolioFalso([List<TrabajoPortafolio>? iniciales]) : trabajos = [...?iniciales];

  final List<TrabajoPortafolio> trabajos;
  final fotos = <String, Uint8List>{};
  final ordenes = <List<String>>[];
  final _cambios = StreamController<List<TrabajoPortafolio>>.broadcast();
  var _contador = 0;

  List<TrabajoPortafolio> get _ordenados => PortafolioReglas.ordenar(trabajos);
  void _emitir() => _cambios.add(_ordenados);

  @override
  Stream<List<TrabajoPortafolio>> observar() async* {
    yield _ordenados;
    yield* _cambios.stream;
  }

  @override
  Future<void> agregar({required Uint8List foto, required String titulo, required String categoria, String fechaClave = ''}) async {
    final id = 'nuevo${_contador++}';
    fotos[id] = foto;
    trabajos.add(TrabajoPortafolio(
      id: id,
      titulo: titulo.trim(),
      categoria: categoria.trim(),
      fotoPath: '$id.jpg',
      orden: PortafolioReglas.siguienteOrden(trabajos),
      fechaClave: fechaClave,
    ));
    _emitir();
  }

  @override
  Future<void> actualizar(TrabajoPortafolio trabajo, {Uint8List? foto}) async {
    trabajos[trabajos.indexWhere((t) => t.id == trabajo.id)] = trabajo;
    if (foto != null) fotos[trabajo.id] = foto;
    _emitir();
  }

  @override
  Future<void> eliminar(String id) async {
    trabajos.removeWhere((t) => t.id == id);
    _emitir();
  }

  @override
  Future<void> reordenar(List<TrabajoPortafolio> enOrden) async {
    ordenes.add([for (final t in enOrden) t.id]);
    trabajos
      ..clear()
      ..addAll([for (final (i, t) in enOrden.indexed) t.copiar(orden: i)]);
    _emitir();
  }

  @override
  Future<Uint8List?> foto(TrabajoPortafolio trabajo) async => fotos[trabajo.id] ?? pngPrueba;
}

/// Registra lo que se compartiría sin abrir el menú del sistema.
class SalidaImagenFalsa extends SalidaImagen {
  final compartidos = <(String, Uint8List, String)>[];

  @override
  Future<void> compartir(Uint8List bytes, String nombre, {String tipo = 'image/png'}) async =>
      compartidos.add((nombre, bytes, tipo));

  @override
  Future<Uint8List?> fotoProducto(String url) async => pngPrueba;
}

TrabajoPortafolio trabajo(String id, String titulo, int orden, {String categoria = 'Bodas', String fecha = ''}) =>
    TrabajoPortafolio(id: id, titulo: titulo, categoria: categoria, fotoPath: '$id.jpg', orden: orden, fechaClave: fecha);
