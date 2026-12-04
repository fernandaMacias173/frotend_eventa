import 'dart:async';

import 'package:eventaflex/datos/modelos/item_inventario.dart';
import 'package:eventaflex/datos/repositorios/catalogo_repositorio.dart';

/// Doble en memoria del catálogo; no emula reglas ni red de Firebase.
class CatalogoFalso implements CatalogoRepositorio {
  CatalogoFalso([List<ItemInventario>? iniciales])
    : items = [...?iniciales];

  final List<ItemInventario> items;
  final _cambios = StreamController<List<ItemInventario>>.broadcast();
  var _contador = 0;

  void _emitir() => _cambios.add(List.of(items));

  @override
  Stream<List<ItemInventario>> observar() async* {
    yield List.of(items);
    yield* _cambios.stream;
  }

  @override
  String nuevoId() => 'nuevo${_contador++}';

  @override
  Future<ResultadoEscritura> crear(ItemInventario item) async {
    items.add(item);
    _emitir();
    return ResultadoEscritura.sincronizado;
  }

  @override
  Future<ResultadoEscritura> actualizar(ItemInventario item) async {
    items[items.indexWhere((i) => i.id == item.id)] = item;
    _emitir();
    return ResultadoEscritura.sincronizado;
  }

  @override
  Future<ResultadoEscritura> cambiarActivo(String id, bool activo) async {
    final i = items.indexWhere((e) => e.id == id);
    items[i] = items[i].copiar(activo: activo);
    _emitir();
    return ResultadoEscritura.sincronizado;
  }

  @override
  Future<ResultadoEscritura> eliminar(String id) async {
    items.removeWhere((e) => e.id == id);
    _emitir();
    return ResultadoEscritura.sincronizado;
  }
}
