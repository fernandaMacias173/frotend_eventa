// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/tema/colores.dart';
import '../../../core/tema/colores_contexto.dart';
import '../../../core/tema/medidas.dart';
import '../../../core/utilidades/dinero.dart';
import '../../../core/utilidades/fechas.dart';
import '../../../datos/modelos/evento.dart';
import '../../../logica/cotizacion.dart';
import '../../../logica/etiqueta_dia.dart';
import '../../../logica/hoja_ruta.dart';
import '../../cotizador/datos_operacion.dart';
import '../acciones_rapidas.dart';
import 'ficha_evento.dart';
import 'insignia_estado.dart';
import '../../../core/textos_app.dart';
import '../textos_agenda.dart';

enum _Accion { ficha, cobrar, hojaRuta, agendar }

/// Eventos activos (no cancelados) del día, ordenados por hora y cliente.
List<Evento> eventosActivosDelDia(DatosOperacion datos, String clave) {
  final lista = [
    for (final e in datos.eventos)
      if (e.fechaClave == clave && e.estado != EstadosEvento.cancelado) e,
  ];
  String hora(Evento e) => ValidacionHojaRuta.horaDeNotas(e.notas);
  lista.sort((a, b) {
    final h = hora(a).compareTo(hora(b));
    return h != 0
        ? h
        : a.clienteNombre.toLowerCase().compareTo(
            b.clienteNombre.toLowerCase(),
          );
  });
  return lista;
}

/// Vista ampliada del día, tipo calendario real (DERCAS v2.17): al tocar
/// un día con eventos activos se abre un panel deslizable con el detalle
/// de cada evento y accesos directos. El panel se cierra antes de ejecutar
/// la acción elegida (igual que la ficha).
Future<void> abrirPanelDia(
  BuildContext context,
  WidgetRef ref,
  DatosOperacion datos,
  String clave, {
  required bool pasado,
  required ValueChanged<String> alAgendar,
}) async {
  final eventos = eventosActivosDelDia(datos, clave);
  if (eventos.isEmpty) return;
  final categorias = {for (final i in datos.items) i.id: i.categoria};
  final eleccion = await showModalBottomSheet<(_Accion, Evento?)>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (c) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.62,
      minChildSize: 0.35,
      maxChildSize: 0.95,
      // Pocos eventos por día: Column (no perezosa) para construirlos todos.
      builder: (c, scroll) => SingleChildScrollView(
        key: const ValueKey('panel-dia'),
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                Fechas.conDiaSemana(clave),
                style: Theme.of(c).textTheme.titleLarge,
              ),
            ),
            Text(
              eventos.length == 1 ? c.textos.unEvento : c.textos.variosEventos('${eventos.length}'),
              style: Theme.of(c).textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            for (final e in eventos) ...[
              _Detalle(
                evento: e,
                etiqueta: EtiquetasCalendario.deEvento(
                  EventoEtiqueta(
                    fechaClave: e.fechaClave,
                    estado: e.estado,
                    notas: e.notas,
                    primerArticulo: e.items.isEmpty ? '' : e.items.first.nombre,
                    categoriaPrimerArticulo: e.items.isEmpty
                        ? ''
                        : categorias[e.items.first.inventarioId] ?? '',
                  ),
                ),
                alElegir: (a) => Navigator.pop(c, (a, e)),
              ),
              const SizedBox(height: 12),
            ],
            OutlinedButton.icon(
              key: const ValueKey('panel-agendar-otro'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: pasado
                  ? null
                  : () => Navigator.pop(c, (_Accion.agendar, null)),
              icon: const Icon(Icons.add),
              label: Text(
                pasado ? c.textos.fechaPasada : c.textos.agendarOtroEsteDia,
              ),
            ),
          ],
        ),
      ),
    ),
  );
  if (eleccion == null || !context.mounted) return;
  final (accion, e) = eleccion;
  switch (accion) {
    case _Accion.agendar:
      alAgendar(clave);
    case _Accion.ficha:
      await abrirFicha(context, ref, datos, e!);
    case _Accion.cobrar:
      await cobrarEvento(context, ref, datos, e!);
    case _Accion.hojaRuta:
      await abrirHojaRuta(context, datos, e!);
  }
}

class _Detalle extends StatelessWidget {
  const _Detalle({
    required this.evento,
    required this.etiqueta,
    required this.alElegir,
  });

  final Evento evento;
  final String etiqueta;
  final ValueChanged<_Accion> alElegir;

  @override
  Widget build(BuildContext context) {
    final e = evento;
    final textos = Theme.of(context).textTheme;
    final t = context.textos;
    final hora = ValidacionHojaRuta.horaDeNotas(e.notas);
    final direccion = e.direccionReferencia.isNotEmpty
        ? e.direccionReferencia
        : e.lugar;
    final cobrado = e.totalCentavos <= 0
        ? 0.0
        : (e.totalPagadoCentavos / e.totalCentavos).clamp(0.0, 1.0);
    Widget dato(IconData icono, String texto) => Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(texto, style: textos.bodyMedium)),
        ],
      ),
    );
    return Container(
      key: ValueKey('panel-evento-${e.id}'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.colorTarjeta,
        borderRadius: BorderRadius.circular(Medidas.radioTarjeta),
        border: Border.all(color: context.colorBorde),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  etiqueta,
                  key: ValueKey('panel-etiqueta-${e.id}'),
                  style: textos.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(child: InsigniaEstado(estado: e.estado)),
            ],
          ),
          const SizedBox(height: 4),
          Text(e.clienteNombre, style: textos.titleMedium),
          if (hora.isNotEmpty) dato(Icons.schedule_outlined, t.horaValor(hora)),
          if (direccion.isNotEmpty) dato(Icons.place_outlined, direccion),
          if (e.notas.trim().isNotEmpty)
            dato(Icons.notes_outlined, e.notas.trim()),
          if (e.items.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(t.articulosReservados, style: textos.labelLarge),
            for (final l in e.items)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  '• ${desgloseLinea(t, l)}',
                  style: textos.bodyMedium,
                ),
              ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  t.totalValor(Dinero.formatear(e.totalCentavos)),
                  style: textos.titleSmall,
                ),
              ),
              Text(
                e.saldoCentavos > 0
                    ? t.saldoValor(Dinero.formatear(e.saldoCentavos))
                    : t.pagadoCompleto,
                style: textos.titleSmall,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Semantics(
            label: t.cobradoPorcentaje('${(cobrado * 100).floor()}'),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: cobrado,
                minHeight: 8,
                color: ColoresEventa.terciario,
                backgroundColor: context.colorSuave,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            t.pagadoValor(Dinero.formatear(e.totalPagadoCentavos)),
            style: textos.bodySmall,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                key: ValueKey('panel-ficha-${e.id}'),
                style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
                onPressed: () => alElegir(_Accion.ficha),
                icon: const Icon(Icons.open_in_full),
                label: Text(t.verFichaCompleta),
              ),
              OutlinedButton.icon(
                key: ValueKey('panel-cobrar-${e.id}'),
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
                onPressed: puedeCobrar(e)
                    ? () => alElegir(_Accion.cobrar)
                    : null,
                icon: const Icon(Icons.payments_outlined),
                label: Text(t.accionCobrar),
              ),
              OutlinedButton.icon(
                key: ValueKey('panel-ruta-${e.id}'),
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
                onPressed: () => alElegir(_Accion.hojaRuta),
                icon: const Icon(Icons.checklist_rtl_outlined),
                label: Text(t.hojaRuta),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
