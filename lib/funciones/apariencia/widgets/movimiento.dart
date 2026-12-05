// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/utilidades/dinero.dart';

/// Micro-interacciones reutilizables. Todas reciben [activo]: sin
/// movimiento (accesibilidad, interruptor o pruebas) muestran el estado
/// final directamente.

/// Entrada escalonada: aparece con fundido y un leve desplazamiento.
class EntradaEscalonada extends StatelessWidget {
  const EntradaEscalonada({super.key, required this.indice, required this.activo, required this.child});

  final int indice;
  final bool activo;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!activo) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 380 + indice * 80),
      curve: Curves.easeOutCubic,
      child: child,
      builder: (_, v, hijo) => Opacity(
        opacity: v,
        child: Transform.translate(offset: Offset(0, 18 * (1 - v)), child: hijo),
      ),
    );
  }
}

/// Monto que cuenta suavemente desde cero hasta su valor.
class CifraAnimada extends StatelessWidget {
  const CifraAnimada({super.key, required this.centavos, required this.activo, this.estilo, this.claveTexto});

  final int centavos;
  final bool activo;
  final TextStyle? estilo;

  /// Clave del [Text] final (las pruebas leen su contenido).
  final Key? claveTexto;

  @override
  Widget build(BuildContext context) {
    if (!activo) return Text(Dinero.formatear(centavos), key: claveTexto, style: estilo);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: centavos.toDouble()),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (_, v, _) => Text(Dinero.formatear(v.round()), key: claveTexto, style: estilo),
    );
  }
}

/// Rebote táctil: se encoge un poco al presionar y vuelve con un rebote.
class Rebote extends StatefulWidget {
  const Rebote({super.key, required this.activo, required this.child});

  final bool activo;
  final Widget child;

  @override
  State<Rebote> createState() => _ReboteState();
}

class _ReboteState extends State<Rebote> {
  var _presionado = false;

  void _presionar(bool v) {
    if (widget.activo && v != _presionado) setState(() => _presionado = v);
  }

  @override
  Widget build(BuildContext context) => Listener(
        onPointerDown: (_) => _presionar(true),
        onPointerUp: (_) => _presionar(false),
        onPointerCancel: (_) => _presionar(false),
        child: AnimatedScale(
          scale: _presionado ? 0.94 : 1,
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutBack,
          child: widget.child,
        ),
      );
}

/// Crecimiento con curva elástica para barras de progreso.
class CrecimientoElastico extends StatelessWidget {
  const CrecimientoElastico({super.key, required this.activo, required this.child});

  final bool activo;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!activo) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutBack,
      child: child,
      builder: (_, v, hijo) => ClipRect(
        child: Align(alignment: Alignment.centerLeft, widthFactor: v.clamp(0.0, 1.0), child: hijo),
      ),
    );
  }
}

/// Pulso vivo (anillo que se expande) mientras [activo] es verdadero.
class Pulso extends StatefulWidget {
  const Pulso({super.key, required this.activo, required this.color, required this.child});

  final bool activo;
  final Color color;
  final Widget child;

  @override
  State<Pulso> createState() => _PulsoState();
}

class _PulsoState extends State<Pulso> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));

  @override
  void didUpdateWidget(Pulso old) {
    super.didUpdateWidget(old);
    _ajustar();
  }

  @override
  void initState() {
    super.initState();
    _ajustar();
  }

  void _ajustar() {
    if (widget.activo && !_c.isAnimating) _c.repeat();
    if (!widget.activo) _c.reset();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        child: widget.child,
        builder: (_, hijo) => Stack(alignment: Alignment.center, clipBehavior: Clip.none, children: [
          if (widget.activo)
            Transform.scale(
              scale: 1 + _c.value * 0.6,
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.color.withValues(alpha: 0.45 * (1 - _c.value)),
                ),
              ),
            ),
          hijo!,
        ]),
      );
}
