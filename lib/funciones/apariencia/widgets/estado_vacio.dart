import 'dart:math' as math;

// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/tema/colores.dart';
import '../../../core/tema/colores_contexto.dart';
import '../../../core/tema/medidas.dart';
import 'escena_viva.dart' show hayMovimiento;

/// Estado vacío común de la app: ilustración vectorial animada (un halo
/// Lila con chispas que flotan alrededor del ícono), mensaje y acción.
class EstadoVacio extends ConsumerStatefulWidget {
  const EstadoVacio({super.key, required this.icono, required this.mensaje, this.titulo, this.accion});

  final IconData icono;
  final String? titulo;
  final String mensaje;
  final Widget? accion;

  @override
  ConsumerState<EstadoVacio> createState() => _EstadoVacioState();
}

class _EstadoVacioState extends ConsumerState<EstadoVacio> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(seconds: 4), value: 0.25);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mover = hayMovimiento(context, ref);
    if (mover && !_c.isAnimating) _c.repeat();
    if (!mover && _c.isAnimating) _c.stop();
    final textos = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(Medidas.espacioL),
      decoration: BoxDecoration(
        color: context.colorTarjeta,
        borderRadius: BorderRadius.circular(Medidas.radioTarjeta),
        border: Border.all(color: context.colorBorde),
      ),
      child: Column(children: [
        SizedBox(
          width: 96,
          height: 96,
          child: CustomPaint(
            painter: _Ilustracion(_c, oscuro: context.modoOscuro),
            child: Center(child: Icon(widget.icono, size: 36, color: context.colorTexto)),
          ),
        ),
        const SizedBox(height: Medidas.espacioS),
        if (widget.titulo != null) ...[
          Text(widget.titulo!, style: textos.titleMedium, textAlign: TextAlign.center),
          const SizedBox(height: Medidas.espacioXs),
        ],
        Text(widget.mensaje, textAlign: TextAlign.center),
        if (widget.accion != null) ...[const SizedBox(height: Medidas.espacioM), widget.accion!],
      ]),
    );
  }
}

class _Ilustracion extends CustomPainter {
  _Ilustracion(this.a, {required this.oscuro}) : super(repaint: a);
  final Animation<double> a;
  final bool oscuro;

  @override
  void paint(Canvas canvas, Size s) {
    final c = s.center(Offset.zero);
    final t = a.value * math.pi * 2;
    canvas.drawCircle(
      c,
      s.shortestSide * (0.36 + 0.02 * math.sin(t)),
      Paint()..color = ColoresEventa.secundario.withValues(alpha: oscuro ? 0.3 : 0.35),
    );
    for (var i = 0; i < 3; i++) {
      final angulo = t + i * 2.1;
      final o = c + Offset(math.cos(angulo), math.sin(angulo)) * s.shortestSide * 0.44;
      final r = 3.0 + i;
      final pintura = Paint()..color = (i == 1 ? ColoresEventa.terciario : ColoresEventa.secundario);
      canvas.drawPath(
        Path()
          ..moveTo(o.dx, o.dy - r)
          ..quadraticBezierTo(o.dx, o.dy, o.dx + r, o.dy)
          ..quadraticBezierTo(o.dx, o.dy, o.dx, o.dy + r)
          ..quadraticBezierTo(o.dx, o.dy, o.dx - r, o.dy)
          ..quadraticBezierTo(o.dx, o.dy, o.dx, o.dy - r),
        pintura,
      );
    }
  }

  @override
  bool shouldRepaint(_Ilustracion old) => old.oscuro != oscuro;
}
