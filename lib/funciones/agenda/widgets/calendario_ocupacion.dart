// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../core/tema/colores.dart';
import '../../../core/tema/colores_contexto.dart';
import '../../../core/utilidades/fechas.dart';
import '../../../logica/etiqueta_dia.dart';
import '../../../logica/ocupacion_dia.dart';
import 'pildora_dia.dart';
import 'senal_dia.dart';

/// Calendario mensual/semanal con el semáforo de cada día (DERCAS 14).
/// La cabecera y los días de la semana se dibujan aquí en español, sin
/// depender de la configuración regional del dispositivo.
class CalendarioOcupacion extends StatelessWidget {
  const CalendarioOcupacion({
    super.key,
    required this.ocupacion,
    required this.seleccionado,
    required this.foco,
    required this.formato,
    required this.hoy,
    required this.alSeleccionar,
    required this.alCambiarPagina,
    required this.alCambiarFormato,
    this.etiquetas = const {},
    this.alIrHoy,
  });

  final Map<String, OcupacionDia> ocupacion;

  /// fechaClave → etiqueta del evento ("Boda +1"), v2.17.
  final Map<String, EtiquetaDia> etiquetas;
  final DateTime seleccionado;
  final DateTime foco;
  final CalendarFormat formato;
  final DateTime hoy;
  final ValueChanged<DateTime> alSeleccionar;

  /// Botón "Hoy"; si es null usa [alSeleccionar].
  final ValueChanged<DateTime>? alIrHoy;
  final ValueChanged<DateTime> alCambiarPagina;
  final ValueChanged<CalendarFormat> alCambiarFormato;

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    return Material(
      key: const ValueKey('calendario-agenda'),
      color: context.colorTarjeta,
      borderRadius: BorderRadius.circular(24),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                IconButton(
                  key: const ValueKey('mes-anterior'),
                  tooltip: formato == CalendarFormat.month
                      ? 'Mes anterior'
                      : 'Semana anterior',
                  onPressed: () => alCambiarPagina(_mover(-1)),
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      '${Fechas.nombreMes(foco.month)} ${foco.year}',
                      key: const ValueKey('titulo-mes'),
                      textAlign: TextAlign.center,
                      style: texto.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  key: const ValueKey('mes-siguiente'),
                  tooltip: formato == CalendarFormat.month
                      ? 'Mes siguiente'
                      : 'Semana siguiente',
                  onPressed: () => alCambiarPagina(_mover(1)),
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  Expanded(
                    child: SegmentedButton<CalendarFormat>(
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment(
                          value: CalendarFormat.month,
                          label: Text('Mes', key: ValueKey('formato-mes')),
                        ),
                        ButtonSegment(
                          value: CalendarFormat.week,
                          label: Text(
                            'Semana',
                            key: ValueKey('formato-semana'),
                          ),
                        ),
                      ],
                      selected: {formato},
                      onSelectionChanged: (s) => alCambiarFormato(s.first),
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    key: const ValueKey('ir-hoy'),
                    onPressed: () => (alIrHoy ?? alSeleccionar)(hoy),
                    child: const Text('Hoy'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            TableCalendar<void>(
              firstDay: DateTime.utc(2020),
              lastDay: DateTime.utc(hoy.year + 3, 12, 31),
              focusedDay: foco,
              currentDay: hoy,
              calendarFormat: formato,
              availableCalendarFormats: const {
                CalendarFormat.month: 'Mes',
                CalendarFormat.week: 'Semana',
              },
              startingDayOfWeek: StartingDayOfWeek.monday,
              headerVisible: false,
              // Filas más altas si el sistema usa texto grande (DERCAS 19.4).
              // Con etiquetas, cada fila suma el alto de la píldora.
              rowHeight:
                  40 +
                  16 * MediaQuery.textScalerOf(context).scale(1) +
                  (etiquetas.isEmpty ? 0 : PildoraDia.alto),
              daysOfWeekHeight:
                  12 + 16 * MediaQuery.textScalerOf(context).scale(1),
              availableGestures: AvailableGestures.horizontalSwipe,
              selectedDayPredicate: (d) => isSameDay(d, seleccionado),
              onDaySelected: (dia, _) => alSeleccionar(dia),
              onPageChanged: alCambiarPagina,
              onFormatChanged: alCambiarFormato,
              calendarBuilders: CalendarBuilders(
                dowBuilder: (context, dia) => Center(
                  child: Text(
                    Fechas.inicialDia(dia.weekday),
                    style: texto.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                defaultBuilder: (c, dia, _) => _celda(c, dia),
                todayBuilder: (c, dia, _) => _celda(c, dia, hoyEs: true),
                selectedBuilder: (c, dia, _) =>
                    _celda(c, dia, elegido: true, hoyEs: isSameDay(dia, hoy)),
                outsideBuilder: (c, dia, _) => _celda(c, dia, fuera: true),
                disabledBuilder: (c, dia, _) => _celda(c, dia, fuera: true),
              ),
            ),
            const SizedBox(height: 8),
            const _Leyenda(),
          ],
        ),
      ),
    );
  }

  DateTime _mover(int paso) => formato == CalendarFormat.month
      ? DateTime.utc(foco.year, foco.month + paso, 1)
      : DateTime.utc(foco.year, foco.month, foco.day + 7 * paso);

  Widget _celda(
    BuildContext context,
    DateTime dia, {
    bool elegido = false,
    bool hoyEs = false,
    bool fuera = false,
  }) {
    final clave = Fechas.claveDeDia(dia);
    final ocupado = ocupacion[clave];
    final pasado = dia.isBefore(DateTime.utc(hoy.year, hoy.month, hoy.day));
    // Día elegido: Azul noche con texto blanco; en modo oscuro, Lila con
    // texto Azul noche (DERCAS 19.3).
    final colorTexto = elegido
        ? (context.modoOscuro
              ? ColoresEventa.primario
              : ColoresEventa.superficie)
        : context.colorTexto.withValues(
            alpha: fuera ? 0.3 : (pasado ? 0.55 : 1),
          );
    final etiqueta = fuera ? null : etiquetas[clave];
    final resumen = ocupado == null
        ? 'sin eventos'
        : ocupado.eventosActivos == 0
        ? '${ocupado.etiqueta}, alquiler en curso'
        : '${ocupado.etiqueta}, ${ocupado.eventosActivos} '
              '${ocupado.eventosActivos == 1 ? 'evento' : 'eventos'}';
    return Semantics(
      label:
          '${Fechas.larga(clave)}: $resumen${etiqueta == null ? '' : ', ${etiqueta.visible}'}',
      selected: elegido,
      excludeSemantics: true,
      child: Container(
        key: ValueKey('dia-$clave'),
        margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 3),
        decoration: BoxDecoration(
          color: elegido
              ? (context.modoOscuro
                    ? ColoresEventa.secundario
                    : ColoresEventa.primario)
              : null,
          borderRadius: BorderRadius.circular(14),
          border: hoyEs && !elegido
              ? Border.all(color: ColoresEventa.secundario, width: 2)
              : null,
        ),
        child: Column(
          children: [
            // Con texto grande del sistema el número se reduce sin desbordarse.
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${dia.day}',
                      style: TextStyle(
                        color: colorTexto,
                        fontWeight: elegido || hoyEs
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 3),
                    if (ocupado != null && !fuera)
                      SenalDia(dia: ocupado, tamano: 15)
                    else
                      const SizedBox(height: 15),
                  ],
                ),
              ),
            ),
            // Etiqueta tipo calendario: de qué trata el evento del día.
            if (etiqueta != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(0, 0, 0, 3),
                child: PildoraDia(etiqueta: etiqueta, sobreElegido: elegido),
              ),
          ],
        ),
      ),
    );
  }
}

/// Explica cada señal con texto (accesibilidad, DERCAS 19.3).
class _Leyenda extends StatelessWidget {
  const _Leyenda();

  @override
  Widget build(BuildContext context) {
    OcupacionDia ejemplo(NivelDia n, {bool conflicto = false}) => OcupacionDia(
      fechaClave: '',
      nivel: n,
      porcentaje: 0,
      pedidosProduccion: 0,
      limiteProduccion: 0,
      eventosActivos: 1,
      conflicto: conflicto,
    );
    final items = [
      ejemplo(NivelDia.verde),
      ejemplo(NivelDia.amarillo),
      ejemplo(NivelDia.rojo),
      ejemplo(NivelDia.rojo, conflicto: true),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Wrap(
        spacing: 14,
        runSpacing: 6,
        children: [
          for (final d in items)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SenalDia(dia: d, tamano: 16),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    d.etiqueta,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
