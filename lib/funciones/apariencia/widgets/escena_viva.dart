// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/tema/colores_contexto.dart';
import '../../../datos/servicios/apariencia_servicio.dart';
import '../../../logica/apariencia.dart';
import 'pintor_escena.dart';

/// ¿Hay movimiento? Interruptor de Apariencia + "Quitar animaciones" del
/// sistema (accesibilidad) + pruebas automáticas.
bool hayMovimiento(BuildContext context, WidgetRef ref) =>
    ref.watch(proveedorMovimiento) && !MediaQuery.disableAnimationsOf(context);

/// Fondo ambiental animado detrás de [child]. El bucle es lento (24 s) y se
/// detiene solo cuando la pantalla no está visible (TickerMode). Sin
/// movimiento permitido, la escena se dibuja quieta.
class EscenaViva extends ConsumerStatefulWidget {
  const EscenaViva({super.key, required this.estilo, this.temporada, this.child, this.radio = 0});

  final EstiloRubro estilo;
  final Temporada? temporada;
  final Widget? child;
  final double radio;

  @override
  ConsumerState<EscenaViva> createState() => _EscenaVivaState();
}

class _EscenaVivaState extends ConsumerState<EscenaViva> with SingleTickerProviderStateMixin {
  late final _ciclo = AnimationController(vsync: this, duration: const Duration(seconds: 24), value: 0.3);

  @override
  void dispose() {
    _ciclo.dispose();
    super.dispose();
  }

  void _ajustar(bool mover) {
    if (mover && !_ciclo.isAnimating) _ciclo.repeat();
    if (!mover && _ciclo.isAnimating) _ciclo.stop();
  }

  @override
  Widget build(BuildContext context) {
    _ajustar(hayMovimiento(context, ref));
    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.radio),
      child: CustomPaint(
        key: const ValueKey('escena-viva'),
        painter: PintorEscena(
          estilo: widget.estilo,
          temporada: widget.temporada,
          oscuro: context.modoOscuro,
          animacion: _ciclo,
        ),
        child: RepaintBoundary(child: widget.child ?? const SizedBox.expand()),
      ),
    );
  }
}
