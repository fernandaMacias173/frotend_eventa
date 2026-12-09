// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utilidades/dinero.dart';
import '../../../core/utilidades/fechas.dart';
import '../../../datos/modelos/evento.dart';
import '../../../logica/cotizacion.dart';
import '../../../logica/modalidad_cobro.dart';
import '../../../logica/perfil_rubro.dart';
import '../../../logica/ubicacion.dart';
import '../../clientes_finanzas/widgets/rentabilidad_evento.dart';
import '../../cotizador/acciones_evento.dart';
import '../../cotizador/datos_operacion.dart';
import '../../cotizador/pantallas/pantalla_cotizador.dart';
import '../../dashboard/widgets/formulario_recordatorio.dart';
import '../../perfil/widgets/candado.dart';
import '../acciones_rapidas.dart';
import 'insignia_estado.dart';
import 'ubicacion_entrega.dart';

/// Acciones elegibles en la ficha (la ficha se cierra antes de ejecutarlas).
enum AccionFicha {
  verPdf,
  compartirPdf,
  enviada,
  abono,
  saldo,
  finalizar,
  cancelar,
  editar,
  recordatorio,
  hojaRuta,
  whatsapp,
  cierre,
  comoLlegar,
}

/// Ficha logística del evento con sus acciones (DERCAS 14.1 y 15).
Future<void> abrirFicha(
  BuildContext context,
  WidgetRef ref,
  DatosOperacion datos,
  Evento e,
) async {
  // Cierre rápido guardado en el teléfono (v2.18); null sin sesión.
  final cerrado = await leerCierre(ref, e.id);
  if (!context.mounted) return;
  final accion = await showModalBottomSheet<AccionFicha>(
    context: context,
    isScrollControlled: true,
    builder: (c) => _Ficha(evento: e, rubro: datos.negocio.rubro, cerrado: cerrado),
  );
  if (accion == null || !context.mounted) return;
  switch (accion) {
    case AccionFicha.verPdf:
      await abrirProforma(context, ref, datos, e, compartir: false);
    case AccionFicha.compartirPdf:
      await abrirProforma(context, ref, datos, e, compartir: true);
    case AccionFicha.enviada:
      await cambiarEstado(context, ref, datos, e, EstadosEvento.enviado);
    case AccionFicha.finalizar:
      await cambiarEstado(context, ref, datos, e, EstadosEvento.finalizado);
    case AccionFicha.cancelar:
      final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('¿Cancelar este evento?'),
          content: const Text(
            'Se libera la fecha y el stock. Los pagos quedan como historial.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Volver'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Cancelar evento'),
            ),
          ],
        ),
      );
      if (ok == true && context.mounted) {
        await cambiarEstado(context, ref, datos, e, EstadosEvento.cancelado);
      }
    case AccionFicha.saldo:
      await registrarPago(
        context,
        ref,
        datos,
        e,
        e.saldoCentavos,
        nota: 'Saldo',
      );
    case AccionFicha.abono:
      final abono = await pedirMontoAbono(context, e.saldoCentavos);
      if (abono != null && context.mounted) {
        await registrarPago(context, ref, datos, e, abono.monto, nota: 'Abono', metodoPago: abono.metodo);
      }
    case AccionFicha.cierre:
      await alternarCierre(context, ref, e, datos.negocio.rubro);
    case AccionFicha.whatsapp:
      await escribirWhatsapp(context, ref, datos, e, cobro: true);
    case AccionFicha.recordatorio:
      await crearRecordatorio(context, ref, datos.eventos, eventoId: e.id);
    case AccionFicha.comoLlegar:
      await abrirComoLlegar(
        context,
        ref,
        gps: e.gps,
        busqueda: Ubicacion.busqueda(e.direccionReferencia, e.lugar),
      );
    case AccionFicha.hojaRuta:
      await abrirHojaRuta(context, datos, e);
    case AccionFicha.editar:
      final mensaje = await Navigator.of(context).push<String>(
        MaterialPageRoute(builder: (_) => PantallaCotizador(evento: e)),
      );
      if (mensaje != null && context.mounted) avisar(context, mensaje);
  }
}

class _Ficha extends StatelessWidget {
  const _Ficha({required this.evento, required this.rubro, required this.cerrado});
  final Evento evento;
  final String rubro;

  /// Cierre local del evento; null si no se puede guardar (sin sesión).
  final bool? cerrado;

  @override
  Widget build(BuildContext context) {
    final e = evento;
    final textos = Theme.of(context).textTheme;
    final abierto = !EstadosEvento.cerrado(e.estado);
    Widget boton(AccionFicha a, IconData icono, String texto) => ListTile(
      key: ValueKey('accion-${a.name}'),
      leading: Icon(icono),
      title: Text(texto),
      onTap: () => Navigator.pop(context, a),
    );
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(e.clienteNombre, style: textos.titleLarge),
                ),
                InsigniaEstado(estado: e.estado),
              ],
            ),
            Text(Fechas.larga(e.fechaClave)),
            if (e.direccionReferencia.isNotEmpty)
              Text('Dirección: ${e.direccionReferencia}'),
            if (e.gps case final gps?) Text('Ubicación GPS: ${gps.texto}'),
            const SizedBox(height: 8),
            for (final l in e.items)
              Text(
                '${ModalidadCobro.desglose(l)} — ${Dinero.formatear(l.subtotalCentavos)}',
              ),
            const Divider(),
            Text(
              'Total: ${Dinero.formatear(e.totalCentavos)}',
              style: textos.titleMedium,
            ),
            Text(
              'Pagado: ${Dinero.formatear(e.totalPagadoCentavos)} · Saldo: ${Dinero.formatear(e.saldoCentavos)}',
            ),
            if (e.envio.gratis)
              const Text('Envío gratis / Cortesía')
            else if (e.envio.cobrado)
              Text('Incluye transporte: ${e.envio.concepto} — ${Dinero.formatear(e.envio.costoCentavos)}'),
            // Detalle de pagos con su método (v2.23).
            for (final p in e.pagos)
              Padding(
                key: ValueKey('pago-${p.id}'),
                padding: const EdgeInsets.only(top: 4),
                child: Row(children: [
                  Icon(
                    p.metodoPago == MetodosPago.transferencia ? Icons.account_balance_outlined : Icons.payments_outlined,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${Fechas.legible(Fechas.fechaClave(p.fecha.toDate()))} · ${MetodosPago.etiqueta(p.metodoPago)}'
                      '${p.nota.isEmpty ? '' : ' · ${p.nota}'}',
                    ),
                  ),
                  Text(
                    Dinero.formatear(p.montoCentavos),
                    style: const TextStyle(fontWeight: FontWeight.w700, fontFeatures: [FontFeature.tabularFigures()]),
                  ),
                ]),
              ),
            // Gastos y Ganancia Neta Real solo en eventos reales (DERCAS 11).
            if (e.estado != EstadosEvento.borrador &&
                e.estado != EstadosEvento.enviado) ...[
              const SizedBox(height: 12),
              CandadoFinanzas(child: RentabilidadEvento(evento: e, rubro: rubro)),
            ],
            const Divider(),
            // Ruta (F12, DERCAS 14.1): Google Maps o Waze por enlace universal.
            if (Ubicacion.hayDestino(e.gps, Ubicacion.busqueda(e.direccionReferencia, e.lugar)))
              boton(AccionFicha.comoLlegar, Icons.directions_outlined, 'Cómo llegar'),
            // Hoja de ruta (v2.16): checklist e indicaciones sin precios.
            if (e.estado != EstadosEvento.cancelado)
              boton(
                AccionFicha.hojaRuta,
                Icons.checklist_rtl_outlined,
                'Hoja de ruta y checklist',
              ),
            // Cierre rápido (v2.18): recogido o cerrado, sin cambiar el estado.
            if (cerrado case final c?
                when EstadosEvento.bloqueaCapacidad(e.estado) || e.estado == EstadosEvento.finalizado)
              boton(
                AccionFicha.cierre,
                c ? Icons.check_circle : Icons.task_alt,
                c ? '${PerfilRubro.estadoCierre(rubro)} · Deshacer' : PerfilRubro.accionCierre(rubro),
              ),
            boton(
              AccionFicha.verPdf,
              Icons.picture_as_pdf_outlined,
              'Ver proforma PDF',
            ),
            boton(
              AccionFicha.compartirPdf,
              Icons.share_outlined,
              'Compartir proforma PDF',
            ),
            if (e.estado == EstadosEvento.borrador)
              boton(
                AccionFicha.enviada,
                Icons.send_outlined,
                'Marcar como enviada',
              ),
            if (abierto && e.saldoCentavos > 0) ...[
              boton(
                AccionFicha.abono,
                Icons.payments_outlined,
                'Registrar abono',
              ),
              boton(
                AccionFicha.saldo,
                Icons.verified_outlined,
                'Registrar saldo y confirmar (${Dinero.formatear(e.saldoCentavos)})',
              ),
              // Recordatorio de cobro con mensaje prellenado (v2.17).
              boton(
                AccionFicha.whatsapp,
                Icons.chat_outlined,
                'Recordar el saldo por WhatsApp',
              ),
            ],
            if (e.estado == EstadosEvento.confirmado)
              boton(
                AccionFicha.finalizar,
                Icons.flag_outlined,
                'Marcar como finalizado',
              ),
            if (e.estado == EstadosEvento.borrador ||
                e.estado == EstadosEvento.enviado)
              boton(
                AccionFicha.editar,
                Icons.edit_outlined,
                'Editar cotización',
              ),
            if (abierto)
              boton(
                AccionFicha.recordatorio,
                Icons.add_alarm_outlined,
                'Agregar recordatorio',
              ),
            if (abierto)
              boton(
                AccionFicha.cancelar,
                Icons.cancel_outlined,
                'Cancelar evento',
              ),
          ],
        ),
      ),
    );
  }
}
