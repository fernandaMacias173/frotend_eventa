import 'dart:async';

// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/tema/colores_contexto.dart';
import '../../../core/utilidades/dinero.dart';
import '../../../core/utilidades/errores.dart';
import '../../../core/utilidades/fechas.dart';
import '../../../datos/modelos/evento.dart';
import '../../../datos/modelos/gasto.dart';
import '../../../datos/repositorios/gastos_repositorio.dart';
import '../../../logica/apariencia.dart';
import '../../../logica/finanzas.dart';
import '../../apariencia/widgets/controles_apariencia.dart';
import '../../apariencia/widgets/escena_viva.dart';
import '../../apariencia/widgets/movimiento.dart';
import '../../clientes_finanzas/widgets/indicador_ganancia.dart';

/// Finanzas del mes en el Dashboard (DERCAS 9 y 11): cobrado, gastos y
/// Ganancia Neta del mes de los eventos Confirmados o Finalizados.
class ResumenFinanciero extends ConsumerStatefulWidget {
  const ResumenFinanciero({super.key, required this.eventos, required this.hoy, this.estilo = EstiloRubro.calido});

  /// Estilo del rubro para el degradado de la tarjeta (solo paleta oficial).
  final EstiloRubro estilo;

  final List<Evento> eventos;

  /// fechaClave de hoy (Ecuador).
  final String hoy;

  @override
  ConsumerState<ResumenFinanciero> createState() => _ResumenFinancieroState();
}

class _ResumenFinancieroState extends ConsumerState<ResumenFinanciero> {
  StreamSubscription<Map<String, List<Gasto>>>? _sub;
  String _ids = '';
  Map<String, List<Gasto>>? _gastos;
  Object? _error;

  List<String> get _delMes => [
        for (final e in widget.eventos)
          if (ResumenMes.cuentaEnMes(e.resumen, widget.hoy)) e.id,
      ]..sort();

  void _suscribir() {
    final ids = _delMes;
    final clave = ids.join(',');
    if (clave == _ids && _sub != null) return;
    _ids = clave;
    _sub?.cancel();
    _error = null;
    _sub = ref.read(proveedorGastosRepositorio).observarVarios(ids).listen(
          (g) => setState(() => _gastos = g),
          onError: (Object e) => setState(() => _error = e),
        );
  }

  @override
  void initState() {
    super.initState();
    _suscribir();
  }

  @override
  void didUpdateWidget(ResumenFinanciero anterior) {
    super.didUpdateWidget(anterior);
    _suscribir();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final mes = Fechas.nombreMes(int.parse(widget.hoy.substring(5, 7)));
    final gastos = _gastos;
    final resumen = ResumenMes.calcular(
      eventos: {for (final e in widget.eventos) e.id: e.resumen},
      gastosPorEvento: {
        for (final MapEntry(:key, :value) in (gastos ?? const <String, List<Gasto>>{}).entries)
          key: value.map((g) => g.movimiento).toList(),
      },
      hoy: widget.hoy,
    );
    final cargando = gastos == null && _error == null;
    final mover = hayMovimiento(context, ref);
    return TarjetaProfunda(
      key: const ValueKey('resumen-financiero'),
      estilo: widget.estilo,
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Finanzas de $mes', style: textos.titleMedium),
            const SizedBox(height: 12),
            Text('Ganancia Neta Real', style: textos.bodySmall),
            if (cargando)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: LinearProgressIndicator(),
              )
            else
              FittedBox(
                alignment: Alignment.centerLeft,
                fit: BoxFit.scaleDown,
                child: _error != null
                    ? Text('—', key: const ValueKey('finanzas-ganancia'), style: textos.headlineMedium)
                    : CifraAnimada(
                        centavos: resumen.gananciaCentavos,
                        activo: mover,
                        claveTexto: const ValueKey('finanzas-ganancia'),
                        estilo: textos.headlineMedium?.copyWith(fontWeight: FontWeight.w700, color: context.colorTexto),
                      ),
              ),
            if (_error != null)
              Text('No pudimos leer los gastos: ${ErroresApp.mensajeFirebase(_error!)}', style: textos.bodySmall),
            const SizedBox(height: 12),
            FilaMonto('Cobrado', Dinero.formatear(resumen.cobradoCentavos), clave: 'finanzas-cobrado'),
            FilaMonto(
              'Gastos y ayudantes',
              cargando ? '…' : '− ${Dinero.formatear(resumen.gastosCentavos)}',
              clave: 'finanzas-gastos',
            ),
            const SizedBox(height: 12),
            if (!cargando && _error == null) IndicadorGanancia(rentabilidad: resumen.comoRentabilidad),
            const SizedBox(height: 8),
            Text(
              resumen.eventos == 0
                  ? 'Aún no hay eventos confirmados o finalizados este mes.'
                  : '${resumen.eventos} ${resumen.eventos == 1 ? 'evento confirmado o finalizado' : 'eventos confirmados o finalizados'} este mes.',
              style: textos.bodySmall,
            ),
          ],
      ),
    );
  }
}
