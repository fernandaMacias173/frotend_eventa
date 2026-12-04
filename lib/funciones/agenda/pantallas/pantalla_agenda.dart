// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/tema/colores.dart';
import '../../../core/utilidades/dinero.dart';
import '../../../core/utilidades/fechas.dart';
import '../../../datos/modelos/evento.dart';
import '../../../logica/cotizacion.dart';
import '../../cotizador/datos_operacion.dart';
import '../widgets/ficha_evento.dart';
import '../widgets/insignia_estado.dart';

/// Agenda cronológica por `fechaClave` con estados y filtros (DERCAS 14 y 15).
class PantallaAgenda extends StatelessWidget {
  const PantallaAgenda({super.key});

  @override
  Widget build(BuildContext context) => ConDatos(builder: (_, datos) => _Lista(datos: datos));
}

class _Lista extends ConsumerStatefulWidget {
  const _Lista({required this.datos});
  final DatosOperacion datos;

  @override
  ConsumerState<_Lista> createState() => _ListaState();
}

class _ListaState extends ConsumerState<_Lista> {
  String? _estado;
  bool _soloProximos = true;

  @override
  Widget build(BuildContext context) {
    final hoy = Fechas.ahora();
    final eventos = widget.datos.eventos
        .where((e) => _estado == null || e.estado == _estado)
        .where((e) => !_soloProximos || e.fechaClave.compareTo(hoy) >= 0)
        .toList()
      ..sort((a, b) => a.fechaClave.compareTo(b.fechaClave));
    final porDia = <String, List<Evento>>{};
    for (final e in eventos) {
      porDia.putIfAbsent(e.fechaClave, () => []).add(e);
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      children: [
        SwitchListTile(
          key: const ValueKey('solo-proximos'),
          contentPadding: EdgeInsets.zero,
          title: const Text('Solo desde hoy'),
          value: _soloProximos,
          onChanged: (v) => setState(() => _soloProximos = v),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final f in <String?>[null, ...EstadosEvento.etiquetas.keys])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    key: ValueKey('filtro-estado-${f ?? 'todos'}'),
                    label: Text(f == null ? 'Todos' : EstadosEvento.etiquetas[f]!),
                    selected: _estado == f,
                    onSelected: (_) => setState(() => _estado = f),
                    selectedColor: ColoresEventa.secundario,
                    labelStyle: const TextStyle(color: ColoresEventa.primario),
                    checkmarkColor: ColoresEventa.primario,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (porDia.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                children: [
                  Icon(Icons.event_available_outlined, size: 40),
                  SizedBox(height: 12),
                  Text(
                    'No hay eventos con este filtro. Crea una cotización en la pestaña Cotizador.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          )
        else
          for (final dia in porDia.entries) ...[
            _CabeceraDia(fechaClave: dia.key, datos: widget.datos),
            for (final e in dia.value)
              Card(
                key: ValueKey('evento-${e.id}'),
                child: ListTile(
                  onTap: () => abrirFicha(context, ref, widget.datos, e),
                  title: Text(e.clienteNombre),
                  subtitle: Text(
                    'Total ${Dinero.formatear(e.totalCentavos)} · Saldo ${Dinero.formatear(e.saldoCentavos)}',
                  ),
                  trailing: InsigniaEstado(estado: e.estado),
                ),
              ),
            const SizedBox(height: 8),
          ],
      ],
    );
  }
}

/// Fecha con su ocupación de producción (texto, no solo color).
class _CabeceraDia extends StatelessWidget {
  const _CabeceraDia({required this.fechaClave, required this.datos});
  final String fechaClave;
  final DatosOperacion datos;

  @override
  Widget build(BuildContext context) {
    final limite = datos.negocio.limiteProduccionDiario;
    final pedidos = datos.eventos
        .where((e) => e.fechaClave == fechaClave && EstadosEvento.bloqueaCapacidad(e.estado))
        .where((e) => e.ocupacion.tieneProduccion)
        .length;
    final lleno = limite > 0 && pedidos >= limite;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(child: Text(Fechas.larga(fechaClave), style: Theme.of(context).textTheme.titleMedium)),
          if (limite > 0)
            Chip(
              avatar: Icon(lleno ? Icons.block : Icons.check, size: 16, color: ColoresEventa.primario),
              label: Text('Producción $pedidos/$limite${lleno ? ' · Lleno' : ''}'),
              labelStyle: const TextStyle(color: ColoresEventa.primario),
              backgroundColor: lleno ? ColoresEventa.coral : ColoresEventa.terciario,
              side: BorderSide.none,
            ),
        ],
      ),
    );
  }
}
