import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../datos/modelos/evento.dart';
import '../../datos/modelos/gasto.dart';
import '../../datos/modelos/recordatorio.dart';
import '../../datos/repositorios/eventos_repositorio.dart';
import '../../datos/repositorios/gastos_repositorio.dart';
import '../../datos/repositorios/recordatorios_repositorio.dart';
import '../../datos/servicios/operacion_local.dart';
import '../../logica/asistente/asistente.dart';
import '../../logica/cotizacion.dart';
import '../cotizador/acciones_evento.dart' show mensajeEscritura;

/// Único punto donde el asistente escribe en Firestore (RN-07): solo acepta
/// una [AccionConfirmada], que el asistente entrega cuando el dueño toca
/// "Confirmar y guardar" o dice "sí, confirmar". Usa los mismos
/// repositorios y modelos que los formularios (DERCAS 19.6).
Future<String> ejecutarAccion(WidgetRef ref, AccionConfirmada confirmada, {required String hoy}) async {
  switch (confirmada.accion) {
    case NuevoEvento(:final clienteId, :final clienteNombre, :final fechaClave, :final lineas, :final notas, :final totalCentavos):
      final repo = ref.read(proveedorEventosRepositorio);
      final r = await repo.crear(Evento(
        id: repo.nuevoId(),
        clienteId: clienteId,
        clienteNombre: clienteNombre,
        // Mediodía de Ecuador, como el Cotizador (DERCAS 22.2).
        fecha: Timestamp.fromDate(DateTime.parse('${fechaClave}T17:00:00Z')),
        fechaClave: fechaClave,
        estado: EstadosEvento.borrador,
        items: lineas,
        totalCentavos: totalCentavos,
        notas: notas,
      ));
      return mensajeEscritura(r, lineas.isEmpty ? 'Evento guardado como Borrador en la Agenda.' : 'Borrador de cotización guardado.');
    case NuevoRecordatorio(:final titulo, :final fechaHora, :final eventoId):
      final repo = ref.read(proveedorRecordatoriosRepositorio);
      final r = await repo.crear(Recordatorio(id: repo.nuevoId(), titulo: titulo, fechaHora: fechaHora, eventoId: eventoId));
      return mensajeEscritura(r, 'Recordatorio guardado. Te avisaré a la hora indicada.');
    case NuevoGasto(:final eventoId, :final concepto, :final tipo, :final montoCentavos, :final nombreAyudante):
      final repo = ref.read(proveedorGastosRepositorio);
      final r = await repo.crear(
        eventoId,
        Gasto(
          id: repo.nuevoId(eventoId),
          concepto: concepto,
          tipo: tipo,
          montoCentavos: montoCentavos,
          fecha: Timestamp.fromDate(DateTime.parse('${hoy}T17:00:00Z')),
          nombreAyudante: nombreAyudante,
        ),
      );
      return mensajeEscritura(r, 'Gasto registrado.');
    case AjustarTope(:final topeCentavos):
      // El tope vive solo en el teléfono (v2.16), no en Firestore.
      final uid = uidSesion(ref);
      if (uid == null) return 'Inicia sesión para guardar el tope.';
      final ok = await ref.read(proveedorTope(uid).notifier).fijar(topeCentavos);
      return ok
          ? 'Tope de la Caja del mes actualizado.'
          : 'No se pudo guardar en el teléfono. Se usará solo en esta sesión.';
  }
}
