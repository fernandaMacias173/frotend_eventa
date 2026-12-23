import 'dart:async';

// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/tema/colores_contexto.dart';
import '../../../core/textos_app.dart';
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
import '../../clientes_finanzas/widgets/indicador_ganancia.dart' show IndicadorGanancia;

/// Finanzas del mes en el Dashboard (DERCAS 9 y 11): cobrado, gastos y
/// Ganancia Neta del mes de los eventos Confirmados o Finalizados.
class ResumenFinanciero extends ConsumerStatefulWidget {
  const ResumenFinanciero({super.key, required this.eventos, required this.hoy, this.estilo = EstiloRubro.calido, this.pie});

  /// Contenido al final de la tarjeta (en Inicio, la fila de la Caja).
  final Widget? pie;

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
    final t = context.textos;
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
    final cifras = textos.titleMedium?.copyWith(
      fontWeight: FontWeight.w700,
      color: context.colorTexto,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return TarjetaProfunda(
      key: const ValueKey('resumen-financiero'),
      estilo: widget.estilo,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            Expanded(child: Text(t.gananciaNetaReal, style: textos.labelLarge)),
            Text(mes, style: textos.bodySmall),
          ]),
          if (cargando)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: LinearProgressIndicator(minHeight: 4),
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
                      estilo: textos.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: context.colorTexto,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
            ),
          if (_error != null)
            Text(t.errorLeerGastos(ErroresApp.mensajeFirebase(_error!)), style: textos.bodySmall),
          const SizedBox(height: 12),
          // Cobrado y Gastos lado a lado, separados por una línea fina.
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _Dato(
                    t.finanzasCobrado,
                    Dinero.formatear(resumen.cobradoCentavos),
                    clave: 'finanzas-cobrado',
                    estilo: cifras,
                  ),
                ),
                VerticalDivider(width: 24, thickness: 1, color: context.colorBorde),
                Expanded(
                  child: _Dato(
                    t.finanzasGastos,
                    cargando ? '…' : '− ${Dinero.formatear(resumen.gastosCentavos)}',
                    clave: 'finanzas-gastos',
                    estilo: cifras,
                  ),
                ),
              ],
            ),
          ),
          if (!cargando && _error == null && resumen.eventos > 0) ...[
            const SizedBox(height: 12),
            IndicadorGanancia(rentabilidad: resumen.comoRentabilidad),
          ],
          if (widget.pie case final pie?) ...[
            const SizedBox(height: 8),
            Divider(height: 1, color: context.colorBorde),
            pie,
          ],
        ],
      ),
    );
  }
}

/// Etiqueta pequeña sobre una cifra de ancho fijo.
class _Dato extends StatelessWidget {
  const _Dato(this.etiqueta, this.valor, {required this.clave, this.estilo});

  final String etiqueta;
  final String valor;
  final String clave;
  final TextStyle? estilo;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(etiqueta, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(valor, key: ValueKey<String>(clave), style: estilo),
          ),
        ],
      );
}
