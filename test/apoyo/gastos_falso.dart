import 'dart:async';

import 'package:eventaflex/datos/modelos/gasto.dart';
import 'package:eventaflex/datos/repositorios/catalogo_repositorio.dart';
import 'package:eventaflex/datos/repositorios/gastos_repositorio.dart';

/// Doble en memoria de `Eventos/{id}/Gastos`.
class GastosFalso implements GastosRepositorio {
  GastosFalso([Map<String, List<Gasto>>? iniciales])
      : gastos = {for (final e in (iniciales ?? const {}).entries) e.key: [...e.value]};

  final Map<String, List<Gasto>> gastos;
  final _cambios = StreamController<String>.broadcast();
  var _contador = 0;

  @override
  Stream<List<Gasto>> observar(String eventoId) async* {
    yield List.of(gastos[eventoId] ?? const []);
    yield* _cambios.stream.where((id) => id == eventoId).map((_) => List.of(gastos[eventoId] ?? const []));
  }

  @override
  Stream<Map<String, List<Gasto>>> observarVarios(List<String> eventoIds) =>
      combinarGastos(eventoIds, observar);

  @override
  String nuevoId(String eventoId) => 'g${_contador++}';

  @override
  Future<ResultadoEscritura> crear(String eventoId, Gasto gasto) async {
    (gastos[eventoId] ??= []).add(gasto);
    _cambios.add(eventoId);
    return ResultadoEscritura.sincronizado;
  }

  @override
  Future<ResultadoEscritura> eliminar(String eventoId, String gastoId) async {
    gastos[eventoId]?.removeWhere((g) => g.id == gastoId);
    _cambios.add(eventoId);
    return ResultadoEscritura.sincronizado;
  }
}
