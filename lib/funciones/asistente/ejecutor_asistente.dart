import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../datos/modelos/cliente.dart';
import '../../datos/modelos/evento.dart';
import '../../datos/modelos/gasto.dart';
import '../../datos/modelos/recordatorio.dart';
import '../../datos/repositorios/catalogo_repositorio.dart';
import '../../datos/repositorios/clientes_repositorio.dart';
import '../../datos/repositorios/eventos_repositorio.dart';
import '../../datos/repositorios/gastos_repositorio.dart';
import '../../datos/repositorios/recordatorios_repositorio.dart';
import '../../datos/servicios/operacion_local.dart';
import '../../logica/asistente/asistente.dart';
import '../../logica/cotizacion.dart';
import '../cotizador/acciones_evento.dart' show mensajeEscritura;
import '../cotizador/datos_operacion.dart';

/// Único punto donde el asistente escribe en Firestore (RN-07): solo acepta
/// una [AccionConfirmada], que el asistente entrega cuando el dueño toca
/// "Confirmar y guardar" o dice "sí, confirmar". Usa los mismos
/// repositorios y modelos que los formularios (DERCAS 19.6).
///
/// [datos] son los datos vivos del negocio: el pago y el stock se aplican
/// sobre el evento y el artículo tal como están guardados ahora.
Future<String> ejecutarAccion(WidgetRef ref, AccionConfirmada confirmada, {required String hoy, DatosOperacion? datos}) async {
  switch (confirmada.accion) {
    case NuevoEvento(:final clienteNombre, :final fechaClave, :final lineas, :final notas, :final totalCentavos, :final whatsappClienteNuevo):
      var clienteId = (confirmada.accion as NuevoEvento).clienteId;
      var aviso = '';
      if (whatsappClienteNuevo != null) {
        // Cliente nuevo dictado en el pedido: se registra primero (v2.22).
        final clientes = ref.read(proveedorClientesRepositorio);
        clienteId = clientes.nuevoId();
        final rc = await clientes.crear(Cliente(id: clienteId, nombre: clienteNombre, whatsapp: whatsappClienteNuevo));
        aviso = rc == ResultadoEscritura.pendiente ? 'Cliente registrado (se sincronizará). ' : 'Cliente registrado. ';
      }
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
      return aviso + mensajeEscritura(r, lineas.isEmpty ? 'Evento guardado como Borrador en la Agenda.' : 'Borrador de cotización guardado.');
    case NuevoCliente(:final nombre, :final whatsapp):
      final repo = ref.read(proveedorClientesRepositorio);
      final r = await repo.crear(Cliente(id: repo.nuevoId(), nombre: nombre, whatsapp: whatsapp));
      return mensajeEscritura(r, '$nombre quedó registrado en tus Clientes.');
    case AjustarStock(:final articuloId, :final nombre, :final nuevo):
      final item = datos?.items.where((i) => i.id == articuloId).firstOrNull;
      if (item == null) return 'No encontré "$nombre" en tu catálogo. No cambié nada.';
      final r = await ref.read(proveedorCatalogoRepositorio).actualizar(item.conStock(nuevo));
      return mensajeEscritura(r, 'Stock de $nombre actualizado: $nuevo unidades.');
    case RegistrarPago(:final eventoId, :final montoCentavos, :final metodoPago):
      final d = datos;
      final evento = d?.eventos.where((e) => e.id == eventoId).firstOrNull;
      if (d == null || evento == null) return 'Ese pedido ya no existe. No registré el pago.';
      if (montoCentavos > evento.saldoCentavos) return 'El saldo del pedido cambió. No registré el pago: vuelve a pedírmelo.';
      final pagado = evento.totalPagadoCentavos + montoCentavos;
      final nuevo = estadoTrasPagos(evento, pagado);
      final pago = Pago(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        montoCentavos: montoCentavos,
        fecha: Timestamp.now(),
        metodoPago: metodoPago,
      );
      final r = await ref.read(proveedorEventosRepositorio).cambiar(
            evento.copiar(estado: nuevo, pagos: [...evento.pagos, pago], totalPagadoCentavos: pagado),
            ajuste: d.ajuste(evento, nuevo),
          );
      return mensajeEscritura(r, 'Pago registrado. Estado: ${EstadosEvento.etiquetas[nuevo]}.');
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
