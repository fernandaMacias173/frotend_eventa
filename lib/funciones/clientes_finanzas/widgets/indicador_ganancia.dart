// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/tema/colores.dart';
import '../../../core/tema/colores_contexto.dart';
import '../../apariencia/widgets/escena_viva.dart';
import '../../apariencia/widgets/movimiento.dart';
import '../../../logica/finanzas.dart';
import '../../../core/textos_app.dart';

/// Barra de lo cobrado repartida en gastos (Coral) y ganancia (Menta), con
/// una insignia de margen. Nunca depende solo del color: lleva ícono y texto.
class IndicadorGanancia extends ConsumerWidget {
  const IndicadorGanancia({super.key, required this.rentabilidad});

  final Rentabilidad rentabilidad;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = rentabilidad;
    final cobrado = r.cobradoCentavos;
    final gastos = r.gastosCentavos;
    // Si los gastos superan lo cobrado, la barra entera es gasto.
    final tramoGastos = cobrado <= 0 ? (gastos > 0 ? 1 : 0) : gastos.clamp(0, cobrado);
    final tramoGanancia = cobrado <= 0 ? 0 : (cobrado - tramoGastos).clamp(0, cobrado);
    final margen = r.margenPorcentaje;
    final t = context.textos;
    final (icono, texto, fondo) = switch (margen) {
      null when gastos == 0 => (Icons.hourglass_empty, t.sinCobrosNiGastos, ColoresEventa.fondo),
      null => (Icons.trending_down, t.perdidaSinCobros, ColoresEventa.coral),
      final m when r.hayPerdida => (Icons.trending_down, t.perdidaMargen('$m'), ColoresEventa.coral),
      final m => (Icons.trending_up, t.margenEtiqueta('$m'), ColoresEventa.terciario),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          label: tramoGastos == 0 ? t.gastosSinRegistrar(texto) : t.gastosRegistrados(texto),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: SizedBox(
              height: 12,
              child: tramoGastos + tramoGanancia == 0
                  ? ColoredBox(color: context.colorSuave, child: const SizedBox.expand())
                  // La barra crece con una curva elástica al aparecer.
                  : CrecimientoElastico(activo: hayMovimiento(context, ref), child: Row(children: [
                      if (tramoGastos > 0)
                        Expanded(flex: tramoGastos, child: const ColoredBox(color: ColoresEventa.coral)),
                      if (tramoGastos > 0 && tramoGanancia > 0) const SizedBox(width: 2),
                      if (tramoGanancia > 0)
                        Expanded(flex: tramoGanancia, child: const ColoredBox(color: ColoresEventa.terciario)),
                    ])),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          key: const ValueKey('indicador-margen'),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(color: fondo, borderRadius: BorderRadius.circular(999)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icono, size: 16, color: ColoresEventa.primario),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  texto,
                  style: const TextStyle(color: ColoresEventa.primario, fontWeight: FontWeight.w600, fontSize: 13),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Fila "concepto ........ monto" de un desglose.
class FilaMonto extends StatelessWidget {
  const FilaMonto(this.etiqueta, this.valor, {super.key, this.clave, this.destacada = false});

  final String etiqueta;
  final String valor;
  final String? clave;
  final bool destacada;

  @override
  Widget build(BuildContext context) {
    final estilo = destacada
        ? Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)
        : Theme.of(context).textTheme.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(children: [
        Expanded(child: Text(etiqueta, style: estilo)),
        Text(valor, key: clave == null ? null : ValueKey<String>(clave!), style: estilo),
      ]),
    );
  }
}
