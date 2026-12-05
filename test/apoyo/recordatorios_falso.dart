import 'dart:async';

import 'package:eventaflex/datos/modelos/recordatorio.dart';
import 'package:eventaflex/datos/repositorios/catalogo_repositorio.dart';
import 'package:eventaflex/datos/repositorios/recordatorios_repositorio.dart';
import 'package:eventaflex/datos/servicios/notificaciones_servicio.dart';
import 'package:eventaflex/logica/plan_notificaciones.dart';

/// Doble en memoria de `Recordatorios`.
class RecordatoriosFalso implements RecordatoriosRepositorio {
  RecordatoriosFalso([List<Recordatorio>? iniciales]) : recordatorios = [...?iniciales];

  final List<Recordatorio> recordatorios;
  final _cambios = StreamController<List<Recordatorio>>.broadcast();
  var _contador = 0;

  void _emitir() => _cambios.add(List.of(recordatorios));

  @override
  Stream<List<Recordatorio>> observar() async* {
    yield List.of(recordatorios);
    yield* _cambios.stream;
  }

  @override
  String nuevoId() => 'r${_contador++}';

  @override
  Future<ResultadoEscritura> crear(Recordatorio r) async {
    recordatorios.add(r);
    _emitir();
    return ResultadoEscritura.sincronizado;
  }

  @override
  Future<ResultadoEscritura> completar(String id, bool completado) async {
    final i = recordatorios.indexWhere((r) => r.id == id);
    final r = recordatorios[i];
    recordatorios[i] = Recordatorio(
      id: r.id, titulo: r.titulo, fechaHora: r.fechaHora, completado: completado, eventoId: r.eventoId,
    );
    _emitir();
    return ResultadoEscritura.sincronizado;
  }

  @override
  Future<ResultadoEscritura> eliminar(String id) async {
    recordatorios.removeWhere((r) => r.id == id);
    _emitir();
    return ResultadoEscritura.sincronizado;
  }
}

/// Registra los planes en lugar de tocar el sistema operativo.
class NotificacionesFalsas implements ServicioNotificaciones {
  NotificacionesFalsas({this.permitido = true});

  bool permitido;
  int pedidos = 0;
  final planes = <List<NotificacionPlan>>[];

  List<NotificacionPlan> get ultimo => planes.isEmpty ? const [] : planes.last;

  @override
  Future<bool?> permitidas() async => permitido;

  @override
  Future<bool> pedirPermiso() async {
    pedidos++;
    permitido = true;
    return true;
  }

  @override
  Future<void> programar(List<NotificacionPlan> plan) async => planes.add(plan);
}
