// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../core/tema/colores.dart';
import '../../../core/tema/colores_contexto.dart';
import '../../../core/utilidades/fechas.dart';
import '../../../logica/cotizacion.dart';
import '../../../logica/etiqueta_dia.dart';
import '../../../logica/ocupacion_dia.dart';
import '../../cotizador/datos_operacion.dart';
import '../../cotizador/pantallas/pantalla_cotizador.dart';
import '../../apariencia/widgets/estado_vacio.dart';
import '../acciones_rapidas.dart';
import '../widgets/calendario_ocupacion.dart';
import '../widgets/ficha_evento.dart';
import '../widgets/panel_dia.dart';
import '../widgets/senal_dia.dart';
import '../widgets/tarjeta_evento.dart';

/// Agenda con calendario Verde/Amarillo/Rojo y los eventos del día elegido
/// (DERCAS 14 y 15). Todo se agrupa por `fechaClave`.
class PantallaAgenda extends StatelessWidget {
  const PantallaAgenda({super.key});

  @override
  Widget build(BuildContext context) =>
      ConDatos(builder: (_, datos) => _Agenda(datos: datos));
}

class _Agenda extends ConsumerStatefulWidget {
  const _Agenda({required this.datos});
  final DatosOperacion datos;

  @override
  ConsumerState<_Agenda> createState() => _AgendaState();
}

class _AgendaState extends ConsumerState<_Agenda> {
  late final DateTime _hoy = _diaDe(Fechas.ahora());
  late DateTime _seleccionado = _hoy;
  late DateTime _foco = _hoy;
  CalendarFormat _formato = CalendarFormat.month;
  String? _estado;

  static DateTime _diaDe(String clave) {
    final p = clave.split('-').map(int.parse).toList();
    return DateTime.utc(p[0], p[1], p[2]);
  }

  void _elegir(DateTime dia, {bool conPanel = true}) {
    setState(() {
      _seleccionado = DateTime.utc(dia.year, dia.month, dia.day);
      _foco = _seleccionado;
    });
    // Vista ampliada (v2.17): un día con eventos activos abre su panel;
    // un día libre mantiene el comportamiento de siempre.
    if (!conPanel) return;
    abrirPanelDia(
      context,
      ref,
      widget.datos,
      Fechas.claveDeDia(_seleccionado),
      pasado: _seleccionado.isBefore(_hoy),
      alAgendar: _agendar,
    );
  }

  Future<void> _agendar(String clave) async {
    final mensaje = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => PantallaCotizador(fechaInicial: clave)),
    );
    if (mensaje != null && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(mensaje)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final datos = widget.datos;
    final ocupacion = OcupacionDia.calcular(
      eventos: datos.eventos.map((e) => e.ocupacion),
      stockTotales: datos.stockTotales,
      limiteProduccionDiario: datos.negocio.limiteProduccionDiario,
      umbralAmarillo: datos.negocio.umbralAmarillo,
    );
    final categorias = {for (final i in datos.items) i.id: i.categoria};
    final etiquetas = EtiquetasCalendario.calcular([
      for (final e in datos.eventos)
        EventoEtiqueta(
          fechaClave: e.fechaClave,
          estado: e.estado,
          notas: e.notas,
          primerArticulo: e.items.isEmpty ? '' : e.items.first.nombre,
          categoriaPrimerArticulo: e.items.isEmpty
              ? ''
              : categorias[e.items.first.inventarioId] ?? '',
        ),
    ]);
    final calendario = CalendarioOcupacion(
      ocupacion: ocupacion,
      etiquetas: etiquetas,
      seleccionado: _seleccionado,
      foco: _foco,
      formato: _formato,
      hoy: _hoy,
      alSeleccionar: _elegir,
      alIrHoy: (d) => _elegir(d, conPanel: false),
      alCambiarPagina: (f) => setState(() => _foco = f),
      alCambiarFormato: (f) => setState(() => _formato = f),
    );
    final dia = _DelDia(
      datos: datos,
      clave: Fechas.claveDeDia(_seleccionado),
      ocupacion: ocupacion[Fechas.claveDeDia(_seleccionado)],
      pasado: _seleccionado.isBefore(_hoy),
      estado: _estado,
      alFiltrar: (e) => setState(() => _estado = e),
      alAgendar: _agendar,
    );
    return LayoutBuilder(
      builder: (context, limites) {
        // En tabletas o web ancha, calendario y lista van lado a lado.
        if (limites.maxWidth >= 900) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 440,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 8, 32),
                  child: calendario,
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(8, 8, 16, 96),
                  child: dia,
                ),
              ),
            ],
          );
        }
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [calendario, const SizedBox(height: 20), dia],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Cabecera del día elegido, filtro por estado y tarjetas de sus eventos.
class _DelDia extends ConsumerWidget {
  const _DelDia({
    required this.datos,
    required this.clave,
    required this.ocupacion,
    required this.pasado,
    required this.estado,
    required this.alFiltrar,
    required this.alAgendar,
  });

  final DatosOperacion datos;
  final String clave;
  final OcupacionDia? ocupacion;
  final bool pasado;
  final String? estado;
  final ValueChanged<String?> alFiltrar;
  final ValueChanged<String> alAgendar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texto = Theme.of(context).textTheme;
    final delDia = datos.eventos.where((e) => e.fechaClave == clave).toList()
      ..sort((a, b) => a.clienteNombre.compareTo(b.clienteNombre));
    // Alquileres por días que empezaron antes y siguen ocupando stock hoy
    // (DERCAS v2.9).
    final enCurso = [
      for (final e in datos.eventos)
        if (e.fechaClave != clave &&
            e.estado != EstadosEvento.cancelado &&
            e.items.any((l) => l.diasOcupados(e.fechaClave).contains(clave)))
          e,
    ];
    final visibles = delDia
        .where((e) => estado == null || e.estado == estado)
        .toList();
    final limite = datos.negocio.limiteProduccionDiario;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      Fechas.conDiaSemana(clave),
                      key: const ValueKey('dia-seleccionado'),
                      style: texto.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChipNivel(dia: ocupacion),
                      if (limite > 0)
                        ChipProduccion(
                          pedidos: ocupacion?.pedidosProduccion ?? 0,
                          limite: limite,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        if (ocupacion?.conflicto ?? false) ...[
          const SizedBox(height: 12),
          const _AvisoConflicto(),
        ],
        const SizedBox(height: 14),
        FilledButton.icon(
          key: const ValueKey('agendar-dia'),
          onPressed: pasado ? null : () => alAgendar(clave),
          icon: const Icon(Icons.add),
          label: Text(pasado ? 'Fecha pasada' : 'Agendar en este día'),
        ),
        if (delDia.isNotEmpty) ...[
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final f in <String?>[
                  null,
                  ...EstadosEvento.etiquetas.keys,
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      key: ValueKey('filtro-estado-${f ?? 'todos'}'),
                      label: Text(
                        f == null ? 'Todos' : EstadosEvento.etiquetas[f]!,
                      ),
                      selected: estado == f,
                      onSelected: (_) => alFiltrar(f),
                      selectedColor: ColoresEventa.secundario,
                      checkmarkColor: ColoresEventa.primario,
                    ),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        if (visibles.isEmpty && enCurso.isEmpty)
          _Vacio(hayEventos: delDia.isNotEmpty, pasado: pasado)
        else
          for (final e in visibles) ...[
            TarjetaEvento(
              evento: e,
              alAbrir: () => abrirFicha(context, ref, datos, e),
              conAcciones: true,
              alCobrar: puedeCobrar(e)
                  ? () => cobrarEvento(context, ref, datos, e)
                  : null,
              alWhatsapp: whatsappDe(datos, e).isEmpty
                  ? null
                  : () => escribirWhatsapp(context, ref, datos, e),
              alHojaRuta: e.estado == EstadosEvento.cancelado
                  ? null
                  : () => abrirHojaRuta(context, datos, e),
            ),
            const SizedBox(height: 12),
          ],
        if (enCurso.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            'Alquileres en curso',
            style: texto.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          for (final e in enCurso) ...[
            TarjetaEvento(
              evento: e,
              nota: 'Desde ${Fechas.conDiaSemana(e.fechaClave)}',
              alAbrir: () => abrirFicha(context, ref, datos, e),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ],
    );
  }
}

class _AvisoConflicto extends StatelessWidget {
  const _AvisoConflicto();

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('aviso-conflicto'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: ColoresEventa.coral.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ColoresEventa.coral),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.priority_high, color: context.colorTexto),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Este día supera tu capacidad. Revisa las reservas y cancela o '
              'cambia de fecha alguna para resolverlo.',
            ),
          ),
        ],
      ),
    );
  }
}

class _Vacio extends StatelessWidget {
  const _Vacio({required this.hayEventos, required this.pasado});
  final bool hayEventos;
  final bool pasado;

  @override
  Widget build(BuildContext context) {
    final mensaje = hayEventos
        ? 'Ningún evento de este día tiene ese estado.'
        : pasado
        ? 'No hubo eventos este día.'
        : 'Día libre. Agenda un evento para empezar a cotizar.';
    return EstadoVacio(icono: Icons.event_available_outlined, mensaje: mensaje);
  }
}
