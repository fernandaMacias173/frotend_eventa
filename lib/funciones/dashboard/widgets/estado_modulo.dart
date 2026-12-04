// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/tema/colores.dart';

/// Contenido de presentación de cada pestaña aún no implementada (DERCAS 5).
/// Solo describe lo que el DERCAS define para el módulo; no muestra datos.
class DescripcionModulo {
  const DescripcionModulo({
    required this.icono,
    required this.titulo,
    required this.descripcion,
  });
  final IconData icono;
  final String titulo;
  final String descripcion;
}

const descripcionesModulos = <DescripcionModulo>[
  DescripcionModulo(
    icono: Icons.dashboard_outlined,
    titulo: 'Tu resumen del día',
    descripcion:
        'Aquí verás tus eventos próximos, las alertas importantes y la '
        'ganancia del mes en curso.',
  ),
  DescripcionModulo(
    icono: Icons.calendar_month_outlined,
    titulo: 'Tu calendario de eventos',
    descripcion:
        'Aquí verás la ocupación de cada día (disponible, casi lleno o '
        'bloqueado) y la ficha logística de cada evento.',
  ),
  DescripcionModulo(
    icono: Icons.calculate_outlined,
    titulo: 'Proformas en segundos',
    descripcion:
        'Aquí elegirás ítems de tu catálogo, aplicarás descuentos y '
        'generarás la proforma en PDF con el logo de tu negocio.',
  ),
  DescripcionModulo(
    icono: Icons.collections_bookmark_outlined,
    titulo: 'Tu catálogo y portafolio',
    descripcion:
        'Aquí registrarás tus productos y servicios con sus precios, y '
        'guardarás fotos de tus mejores trabajos para compartirlas.',
  ),
  DescripcionModulo(
    icono: Icons.people_outline,
    titulo: 'Tus clientes y finanzas',
    descripcion:
        'Aquí verás a tus clientes con su historial y la ganancia neta real '
        'de cada evento.',
  ),
];

/// Estado vacío profesional para un módulo en preparación.
class EstadoModulo extends StatelessWidget {
  const EstadoModulo({super.key, required this.modulo, this.accion});
  final DescripcionModulo modulo;
  final Widget? accion;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ExcludeSemantics(
                    child: CircleAvatar(
                      radius: 40,
                      backgroundColor: ColoresEventa.fondo,
                      foregroundColor: ColoresEventa.primario,
                      child: Icon(modulo.icono, size: 40),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    modulo.titulo,
                    style: textos.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    modulo.descripcion,
                    style: textos.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  // Texto Azul noche sobre Lila suave (DERCAS 19.3).
                  Chip(
                    avatar: const Icon(
                      Icons.schedule,
                      size: 18,
                      color: ColoresEventa.primario,
                    ),
                    label: const Text('Módulo en preparación'),
                    labelStyle: textos.labelLarge?.copyWith(
                      color: ColoresEventa.primario,
                    ),
                    backgroundColor: ColoresEventa.secundario,
                    side: BorderSide.none,
                  ),
                  if (accion != null) ...[
                    const SizedBox(height: 16),
                    accion!,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
