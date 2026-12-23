// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/tema/colores.dart';
import '../../../logica/ocupacion_dia.dart';
import '../../../core/textos_app.dart';
import '../textos_agenda.dart';

/// Color e ícono del semáforo (DERCAS 14 y 19.3). El ícono distingue cada
/// nivel aunque no se perciba el color; el texto lo da [OcupacionDia.etiqueta].
(Color, IconData) estiloNivel(OcupacionDia? dia) {
  if (dia == null) return (ColoresEventa.terciario, Icons.check);
  if (dia.conflicto) return (ColoresEventa.coral, Icons.priority_high);
  return switch (dia.nivel) {
    NivelDia.verde => (ColoresEventa.terciario, Icons.check),
    NivelDia.amarillo => (ColoresEventa.ambar, Icons.timelapse),
    NivelDia.rojo => (ColoresEventa.coral, Icons.block),
  };
}

/// Círculo con el ícono del nivel; el ícono siempre es Azul noche.
class SenalDia extends StatelessWidget {
  const SenalDia({super.key, required this.dia, this.tamano = 16});
  final OcupacionDia? dia;
  final double tamano;

  @override
  Widget build(BuildContext context) {
    final (color, icono) = estiloNivel(dia);
    return Container(
      width: tamano,
      height: tamano,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: Icon(icono, size: tamano * 0.7, color: ColoresEventa.primario),
    );
  }
}

/// Chip con ícono y texto del nivel del día seleccionado.
class ChipNivel extends StatelessWidget {
  const ChipNivel({super.key, required this.dia});
  final OcupacionDia? dia;

  @override
  Widget build(BuildContext context) {
    final (color, icono) = estiloNivel(dia);
    final d = dia;
    final t = context.textos;
    final texto = d == null
        ? t.nivelDisponible
        : d.porcentaje > 0
        ? t.nivelPorcentaje(nivelDia(t, d), '${d.porcentaje}')
        : nivelDia(t, d);
    return _Pastilla(
      key: const ValueKey('nivel-dia'),
      color: color,
      icono: icono,
      texto: texto,
    );
  }
}

/// Pastilla de producción del día: `Producción 3/3 · Lleno`.
class ChipProduccion extends StatelessWidget {
  const ChipProduccion({super.key, required this.pedidos, required this.limite});
  final int pedidos;
  final int limite;

  @override
  Widget build(BuildContext context) {
    final lleno = pedidos >= limite;
    return _Pastilla(
      color: lleno ? ColoresEventa.coral : ColoresEventa.fondo,
      icono: Icons.cake_outlined,
      texto: lleno
          ? context.textos.produccionDiaLlena('$pedidos', '$limite')
          : context.textos.produccionDia('$pedidos', '$limite'),
    );
  }
}

class _Pastilla extends StatelessWidget {
  const _Pastilla({
    super.key,
    required this.color,
    required this.icono,
    required this.texto,
  });
  final Color color;
  final IconData icono;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, size: 16, color: ColoresEventa.primario),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              texto,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: ColoresEventa.primario,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
