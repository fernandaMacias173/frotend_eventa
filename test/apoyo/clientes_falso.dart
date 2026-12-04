import 'dart:async';

import 'package:eventaflex/datos/modelos/cliente.dart';
import 'package:eventaflex/datos/repositorios/catalogo_repositorio.dart';
import 'package:eventaflex/datos/repositorios/clientes_repositorio.dart';

/// Doble en memoria de clientes; no emula reglas ni red de Firebase.
class ClientesFalso implements ClientesRepositorio {
  ClientesFalso([List<Cliente>? iniciales]) : clientes = [...?iniciales];

  final List<Cliente> clientes;
  final _cambios = StreamController<List<Cliente>>.broadcast();
  var _contador = 0;

  void _emitir() => _cambios.add(List.of(clientes));

  @override
  Stream<List<Cliente>> observar() async* {
    yield List.of(clientes);
    yield* _cambios.stream;
  }

  @override
  String nuevoId() => 'c${_contador++}';

  @override
  Future<ResultadoEscritura> crear(Cliente cliente) async {
    clientes.add(cliente);
    _emitir();
    return ResultadoEscritura.sincronizado;
  }

  @override
  Future<ResultadoEscritura> actualizar(Cliente cliente) async {
    clientes[clientes.indexWhere((c) => c.id == cliente.id)] = cliente;
    _emitir();
    return ResultadoEscritura.sincronizado;
  }

  @override
  Future<ResultadoEscritura> eliminar(String id) async {
    clientes.removeWhere((c) => c.id == id);
    _emitir();
    return ResultadoEscritura.sincronizado;
  }
}
