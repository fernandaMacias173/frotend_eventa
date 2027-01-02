// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/tema/medidas.dart';
import '../../../core/textos_app.dart';
import '../../../core/utilidades/dinero.dart';
import '../../../core/utilidades/fechas.dart';
import '../../../datos/modelos/evento.dart';
import '../../../logica/seguimiento.dart';
import '../../agenda/widgets/insignia_estado.dart';
import '../../clientes_finanzas/pantallas/pantalla_cliente.dart';
import '../../cotizador/acciones_evento.dart';
import '../../cotizador/datos_operacion.dart';
import '../../cotizador/pantallas/pantalla_cotizador.dart';

/// Drill-down de las métricas del Dashboard: "Cotizaciones pendientes" y
/// "Por cobrar (reservas)" abren una hoja con el detalle. Usa los eventos que
/// el Dashboard ya escucha: abrirla no hace lecturas nuevas en Firestore.
FichaSeguimiento fichaDe(Evento e) => FichaSeguimiento(
      id: e.id,
      clienteId: e.clienteId,
      clienteNombre: e.clienteNombre,
      fechaClave: e.fechaClave,
      estado: e.estado,
      totalCentavos: e.totalCentavos,
      pagadoCentavos: e.totalPagadoCentavos,
    );

/// Borradores y Enviadas de todas las fechas, por mes (también de meses
/// anteriores); cada una abre su cotización en el Cotizador.
Future<void> abrirPendientes(BuildContext context, DatosOperacion datos, String hoy) {
  final grupos = Seguimiento.pendientes(datos.eventos.map(fichaDe));
  return _hoja(
    context,
    clave: 'hoja-pendientes',
    titulo: context.textos.metricaPendientes,
    ayuda: context.textos.seguimientoPendientesAyuda,
    hijos: (hoja) => [
      for (final g in grupos) ...[
        _Encabezado(g.mes),
        for (final f in g.eventos)
          Card(
            child: ListTile(
              key: ValueKey('pendiente-${f.id}'),
              title: Text(_nombre(hoja, f)),
              subtitle: Text([
                hoja.textos.seguimientoDetalle(Fechas.larga(f.fechaClave), Dinero.formatear(f.totalCentavos)),
                if (Seguimiento.vencido(f, hoy)) hoja.textos.seguimientoFechaPasada,
              ].join('\n')),
              trailing: InsigniaEstado(estado: f.estado),
              onTap: () => _abrirCotizacion(context, hoja, datos, f.id),
            ),
          ),
      ],
    ],
  );
}

/// Saldos de las Reservas Parciales por cliente: el cliente abre su ficha y
/// cada evento, su cotización (con la fecha y el saldo).
Future<void> abrirPorCobrar(BuildContext context, DatosOperacion datos) {
  final saldos = Seguimiento.porCobrar(datos.eventos.map(fichaDe));
  return _hoja(
    context,
    clave: 'hoja-por-cobrar',
    titulo: context.textos.metricaPorCobrar,
    ayuda: context.textos.seguimientoPorCobrarAyuda,
    hijos: (hoja) => [
      for (final s in saldos)
        Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ListTile(
                key: ValueKey('saldo-cliente-${s.clienteId.isEmpty ? s.clienteNombre.trim() : s.clienteId}'),
                leading: const Icon(Icons.person_outline),
                title: Text(s.clienteNombre.trim().isEmpty ? hoja.textos.seguimientoSinCliente : s.clienteNombre),
                trailing: Text(Dinero.formatear(s.saldoCentavos), style: Theme.of(hoja).textTheme.titleMedium),
                onTap: datos.cliente(s.clienteId) == null ? null : () => _abrirCliente(context, hoja, datos, s.clienteId),
              ),
              for (final f in s.eventos)
                ListTile(
                  key: ValueKey('saldo-evento-${f.id}'),
                  dense: true,
                  contentPadding: const EdgeInsets.only(left: 56, right: 16),
                  title: Text(hoja.textos.seguimientoSaldoEvento(
                    Fechas.larga(f.fechaClave),
                    Dinero.formatear(f.saldoCentavos),
                    Dinero.formatear(f.totalCentavos),
                  )),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _abrirCotizacion(context, hoja, datos, f.id),
                ),
            ],
          ),
        ),
    ],
  );
}

String _nombre(BuildContext context, FichaSeguimiento f) =>
    f.clienteNombre.trim().isEmpty ? context.textos.seguimientoSinCliente : f.clienteNombre;

Future<void> _hoja(
  BuildContext context, {
  required String clave,
  required String titulo,
  required String ayuda,
  required List<Widget> Function(BuildContext hoja) hijos,
}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (hoja) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(hoja).height * 0.85),
          child: ListView(
            key: ValueKey(clave),
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(Medidas.espacioM, 0, Medidas.espacioM, Medidas.espacioL),
            children: [
              Text(titulo, style: Theme.of(hoja).textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(ayuda, style: Theme.of(hoja).textTheme.bodySmall),
              const SizedBox(height: 12),
              ...hijos(hoja),
            ],
          ),
        ),
      ),
    );

class _Encabezado extends StatelessWidget {
  const _Encabezado(this.mes);

  /// AAAA-MM.
  final String mes;

  @override
  Widget build(BuildContext context) => Padding(
        key: ValueKey('mes-$mes'),
        padding: const EdgeInsets.only(top: 8, bottom: 4),
        child: Text(
          '${Fechas.nombreMes(int.parse(mes.substring(5, 7)))} ${mes.substring(0, 4)}',
          style: Theme.of(context).textTheme.titleSmall,
        ),
      );
}

/// Cierra la hoja antes de navegar: al volver, el Dashboard muestra los
/// datos ya actualizados en lugar de una lista vieja.
Future<void> _abrirCotizacion(BuildContext context, BuildContext hoja, DatosOperacion datos, String id) async {
  Navigator.of(hoja).pop();
  await abrirCotizacionDe(context, datos, id);
}

/// Abre la cotización [id] en el Cotizador (también desde Finanzas por mes).
Future<void> abrirCotizacionDe(BuildContext context, DatosOperacion datos, String id) async {
  Evento? evento;
  for (final e in datos.eventos) {
    if (e.id == id) evento = e;
  }
  if (evento == null) return;
  final mensaje = await Navigator.of(context).push<String>(
    MaterialPageRoute(builder: (_) => PantallaCotizador(evento: evento)),
  );
  if (mensaje != null && context.mounted) avisar(context, mensaje);
}

Future<void> _abrirCliente(BuildContext context, BuildContext hoja, DatosOperacion datos, String clienteId) async {
  final cliente = datos.cliente(clienteId);
  if (cliente == null) return;
  Navigator.of(hoja).pop();
  final mensaje = await Navigator.of(context).push<String>(
    MaterialPageRoute(
      builder: (_) => PantallaCliente(
        cliente: cliente,
        umbralRecurrente: datos.negocio.umbralRecurrente,
        umbralVip: datos.negocio.umbralVip,
      ),
    ),
  );
  if (mensaje != null && context.mounted) avisar(context, mensaje);
}
