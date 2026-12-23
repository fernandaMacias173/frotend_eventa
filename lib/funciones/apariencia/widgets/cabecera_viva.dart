// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/tema/colores.dart';
import '../../../core/tema/colores_contexto.dart';
import '../../../core/tema/medidas.dart';
import '../../../core/textos_app.dart';
import '../../../core/utilidades/fechas.dart';
import '../../../datos/servicios/apariencia_servicio.dart';
import '../../../logica/apariencia.dart';
import 'controles_apariencia.dart';
import 'escena_viva.dart';
import 'textos_apariencia.dart';

IconData iconoTemporada(Temporada t) => switch (t) {
      Temporada.navidad => Icons.ac_unit,
      Temporada.sanValentin => Icons.favorite_border,
      Temporada.diaMadre => Icons.local_florist_outlined,
    };

/// Cabecera del Dashboard con la escena viva del rubro, saludo, botón
/// Sol/Luna y, si corresponde, el detalle de temporada (19.5). Los colores
/// de alertas y finanzas no cambian con la temporada.
class CabeceraViva extends ConsumerWidget {
  const CabeceraViva({super.key, required this.nombre, required this.rubro, required this.hoy});

  final String nombre;
  final String rubro;
  final String hoy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = ref.watch(proveedorApariencia);
    final temporada = a.temporadaPara(hoy);
    final textos = Theme.of(context).textTheme;
    return Container(
      key: const ValueKey('cabecera-viva'),
      decoration: BoxDecoration(
        color: context.colorTarjeta,
        borderRadius: BorderRadius.circular(Medidas.radioHoja),
        border: Border.all(color: context.colorBorde),
      ),
      child: EscenaViva(
        estilo: a.estiloPara(rubro),
        temporada: temporada,
        radio: Medidas.radioHoja,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 8, 18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(context.textos.saludoNegocio(nombre), style: textos.titleLarge)),
              const BotonSolLuna(),
            ]),
            Text(Fechas.conDiaSemana(hoy), style: textos.bodyMedium),
            if (temporada != null) ...[
              const SizedBox(height: Medidas.espacioS),
              Container(
                key: const ValueKey('detalle-temporada'),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: ColoresEventa.secundario,
                  borderRadius: BorderRadius.circular(Medidas.radioHoja),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(iconoTemporada(temporada), size: 18, color: ColoresEventa.primario),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      temporada.saludoTraducido(context.textos),
                      style: textos.labelLarge?.copyWith(color: ColoresEventa.primario, fontWeight: FontWeight.w600),
                    ),
                  ),
                ]),
              ),
            ],
          ]),
        ),
      ),
    );
  }
}
