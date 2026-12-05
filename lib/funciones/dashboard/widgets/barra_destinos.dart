// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/tema/colores.dart';
import '../../../core/tema/colores_contexto.dart';

const etiquetasDestinos = [
  'Dashboard',
  'Agenda',
  'Cotizador',
  'Catálogo',
  'Clientes',
];
const titulosDestinos = [
  'Dashboard',
  'Agenda',
  'Cotizador',
  'Catálogo y Portafolio',
  'Clientes y Finanzas',
];
const iconosDestinos = [
  Icons.dashboard_outlined,
  Icons.calendar_month_outlined,
  Icons.calculate_outlined,
  Icons.collections_bookmark_outlined,
  Icons.people_outline,
];

class BarraDestinos extends StatelessWidget {
  const BarraDestinos({
    super.key,
    required this.indice,
    required this.seleccionar,
  });
  final int indice;
  final ValueChanged<int> seleccionar;

  @override
  Widget build(BuildContext context) => Material(
    color: context.colorTarjeta,
    child: LayoutBuilder(
      builder: (context, limites) {
        final estilo = Theme.of(context).textTheme.bodyMedium!;
        final escala = MediaQuery.textScalerOf(context);
        final anchos = etiquetasDestinos.map((texto) {
          final pintor = TextPainter(
            text: TextSpan(text: texto, style: estilo),
            textDirection: TextDirection.ltr,
            textScaler: escala,
          )..layout();
          final ancho = pintor.width + 32;
          pintor.dispose();
          return ancho < limites.maxWidth / 5 ? limites.maxWidth / 5 : ancho;
        }).toList();
        // Desplazamiento local: conserva etiquetas completas incluso con texto 2x.
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (var i = 0; i < 5; i++)
                Semantics(
                  selected: indice == i,
                  label: titulosDestinos[i],
                  button: true,
                  child: Tooltip(
                    message: titulosDestinos[i],
                    child: SizedBox(
                      width: anchos[i],
                      child: TextButton(
                        key: ValueKey('destino-$i'),
                        style: TextButton.styleFrom(
                          // Activo: Azul noche (Lila en modo oscuro).
                          backgroundColor: indice == i
                              ? (context.modoOscuro ? ColoresEventa.secundario : ColoresEventa.primario)
                              : context.colorTarjeta,
                          foregroundColor: indice == i
                              ? (context.modoOscuro ? ColoresEventa.primario : ColoresEventa.superficie)
                              : context.colorTexto,
                          padding: const EdgeInsets.symmetric(
                            vertical: 16,
                            horizontal: 8,
                          ),
                          shape: const RoundedRectangleBorder(),
                          textStyle: estilo,
                        ),
                        onPressed: () => seleccionar(i),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(iconosDestinos[i]),
                            const SizedBox(height: 8),
                            Text(etiquetasDestinos[i]),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    ),
  );
}
