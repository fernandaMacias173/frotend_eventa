import 'dart:math' as math;

// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/tema/colores.dart';
import '../../../core/tema/paleta_rubro.dart';
import '../../../logica/apariencia.dart';

/// Partícula con posición y ritmo fijos (semilla constante): la escena es
/// siempre la misma para un estilo y no depende del azar en cada cuadro.
class _Particula {
  _Particula(math.Random r)
      : x = r.nextDouble(),
        y = r.nextDouble(),
        velocidad = 0.35 + r.nextDouble() * 0.65,
        tamano = 0.6 + r.nextDouble() * 0.8,
        fase = r.nextDouble();
  final double x, y, velocidad, tamano, fase;
}

final _particulas = () {
  final r = math.Random(11);
  return List.generate(18, (_) => _Particula(r), growable: false);
}();
final _festivas = () {
  final r = math.Random(29);
  return List.generate(8, (_) => _Particula(r), growable: false);
}();

/// Escena ambiental: orbes difuminados que respiran, figuras del rubro que
/// flotan hacia arriba y, si hay temporada, sus partículas festivas.
/// [t] va de 0 a 1 y vuelve a empezar (bucle continuo sin saltos).
class PintorEscena extends CustomPainter {
  PintorEscena({
    required this.estilo,
    required this.temporada,
    required this.oscuro,
    required Animation<double> animacion,
  })  : _animacion = animacion,
        super(repaint: animacion);

  final EstiloRubro estilo;
  final Temporada? temporada;
  final bool oscuro;
  final Animation<double> _animacion;

  static const _dosPi = math.pi * 2;

  @override
  void paint(Canvas canvas, Size size) {
    final t = _animacion.value;
    final p = PaletaRubro.de(estilo);
    canvas.clipRect(Offset.zero & size);
    _orbes(canvas, size, t, p);
    for (final (i, q) in _particulas.indexed) {
      _figura(canvas, size, t, q, i, p);
    }
    if (temporada != null) {
      for (final q in _festivas) {
        _festiva(canvas, size, t, q);
      }
    }
  }

  void _orbes(Canvas canvas, Size s, double t, PaletaRubro p) {
    final alfa = oscuro ? 0.30 : 0.34;
    final orbes = [
      (const Offset(0.12, 0.25), p.acentoA, 0.0),
      (const Offset(0.88, 0.15), p.acentoB, 0.33),
      (const Offset(0.62, 1.0), p.acentoA, 0.66),
    ];
    for (final (base, color, fase) in orbes) {
      // En modo claro el Azul noche se suaviza más para no apagar el texto.
      final c = color == ColoresEventa.primario && !oscuro ? ColoresEventa.secundario : color;
      final centro = Offset(
        (base.dx + 0.06 * math.sin(_dosPi * (t + fase))) * s.width,
        (base.dy + 0.08 * math.cos(_dosPi * (t + fase))) * s.height,
      );
      final radio = s.shortestSide * 0.62 * (1 + 0.1 * math.sin(_dosPi * (2 * t + fase)));
      canvas.drawCircle(
        centro,
        radio,
        Paint()
          ..color = c.withValues(alpha: alfa)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 42),
      );
    }
  }

  /// Posición flotante: sube despacio y oscila de lado a lado.
  Offset _pos(Size s, double t, _Particula q) {
    final y = (q.y - t * q.velocidad) % 1.0;
    final x = q.x + 0.025 * math.sin(_dosPi * (2 * t + q.fase));
    return Offset(x * s.width, y * s.height);
  }

  double _respira(double t, _Particula q) => 0.35 + 0.35 * (1 + math.sin(_dosPi * (3 * t + q.fase))) / 2;

  void _figura(Canvas canvas, Size s, double t, _Particula q, int i, PaletaRubro p) {
    final o = _pos(s, t, q);
    final color = (i.isEven ? p.acentoA : p.destello);
    final c = (color == ColoresEventa.primario && !oscuro ? ColoresEventa.secundario : color)
        .withValues(alpha: _respira(t, q));
    final r = 4.0 * q.tamano;
    final pintura = Paint()..color = c;
    final trazo = Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;
    switch (estilo) {
      case EstiloRubro.dulce:
        i % 3 == 0 ? canvas.drawCircle(o, r * 0.6, pintura) : canvas.drawPath(_chispa(o, r * 1.3), pintura);
      case EstiloRubro.ritmo:
        canvas.drawPath(_destello(o, r * 1.2), trazo..strokeWidth = 1.6);
      case EstiloRubro.floral:
        canvas.save();
        canvas.translate(o.dx, o.dy);
        canvas.rotate(_dosPi * (t + q.fase));
        i % 3 == 0
            ? canvas.drawArc(Rect.fromCircle(center: Offset.zero, radius: r * 2), 0, math.pi * 0.8, false, trazo)
            : canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: r * 1.2, height: r * 2.6), pintura);
        canvas.restore();
      case EstiloRubro.geometrico:
        canvas.save();
        canvas.translate(o.dx, o.dy);
        canvas.rotate(_dosPi * (t * 0.5 + q.fase));
        i % 2 == 0
            ? canvas.drawRect(Rect.fromCenter(center: Offset.zero, width: r * 2, height: r * 2), trazo)
            : canvas.drawPath(_triangulo(r * 1.4), trazo);
        canvas.restore();
      case EstiloRubro.calido:
        i % 2 == 0 ? canvas.drawCircle(o, r * 0.7, pintura) : canvas.drawCircle(o, r * 1.4, trazo);
    }
    if (i == 0) _ondas(canvas, s, t, p);
  }

  /// Ondas suaves (dulce) o rítmicas (ritmo) en la parte baja.
  void _ondas(Canvas canvas, Size s, double t, PaletaRubro p) {
    if (estilo != EstiloRubro.dulce && estilo != EstiloRubro.ritmo) return;
    final ritmo = estilo == EstiloRubro.ritmo;
    for (var k = 0; k < (ritmo ? 2 : 1); k++) {
      final camino = Path();
      final amplitud = ritmo ? 7.0 + 3 * math.sin(_dosPi * (4 * t + k * 0.3)) : 6.0;
      final base = s.height * (0.82 + k * 0.08);
      for (var x = 0.0; x <= s.width; x += 6) {
        final y = base + amplitud * math.sin(_dosPi * (x / (ritmo ? 60 : 140) + t * (ritmo ? 2 : 1) + k * 0.5));
        x == 0 ? camino.moveTo(x, y) : camino.lineTo(x, y);
      }
      canvas.drawPath(
        camino,
        Paint()
          ..color = (k == 0 ? p.acentoA : ColoresEventa.terciario).withValues(alpha: 0.4)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  void _festiva(Canvas canvas, Size s, double t, _Particula q) {
    final o = _pos(s, t * 0.8, q);
    final r = 5.0 * q.tamano;
    final alfa = _respira(t, q) + 0.2;
    switch (temporada!) {
      case Temporada.navidad:
        final trazo = Paint()
          ..color = (oscuro ? ColoresEventa.superficie : ColoresEventa.secundario).withValues(alpha: alfa)
          ..strokeWidth = 1.4
          ..strokeCap = StrokeCap.round;
        for (var k = 0; k < 3; k++) {
          final a = math.pi / 3 * k + _dosPi * t * 0.3;
          final d = Offset(math.cos(a), math.sin(a)) * r * 1.5;
          canvas.drawLine(o - d, o + d, trazo);
        }
      case Temporada.sanValentin:
        canvas.drawPath(_corazon(o, r * 1.4), Paint()..color = ColoresEventa.secundario.withValues(alpha: alfa));
      case Temporada.diaMadre:
        final petalo = Paint()..color = ColoresEventa.secundario.withValues(alpha: alfa);
        for (var k = 0; k < 5; k++) {
          final a = _dosPi / 5 * k + _dosPi * t * 0.2;
          canvas.drawCircle(o + Offset(math.cos(a), math.sin(a)) * r * 0.9, r * 0.6, petalo);
        }
        canvas.drawCircle(o, r * 0.45, Paint()..color = ColoresEventa.terciario.withValues(alpha: alfa));
    }
  }

  static Path _chispa(Offset c, double r) => Path()
    ..moveTo(c.dx, c.dy - r)
    ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
    ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
    ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
    ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
    ..close();

  static Path _destello(Offset c, double r) => Path()
    ..moveTo(c.dx - r, c.dy)
    ..lineTo(c.dx + r, c.dy)
    ..moveTo(c.dx, c.dy - r)
    ..lineTo(c.dx, c.dy + r);

  static Path _triangulo(double r) => Path()
    ..moveTo(0, -r)
    ..lineTo(r * 0.87, r * 0.5)
    ..lineTo(-r * 0.87, r * 0.5)
    ..close();

  static Path _corazon(Offset c, double r) => Path()
    ..moveTo(c.dx, c.dy + r)
    ..cubicTo(c.dx - r * 1.6, c.dy - r * 0.2, c.dx - r * 0.6, c.dy - r * 1.3, c.dx, c.dy - r * 0.4)
    ..cubicTo(c.dx + r * 0.6, c.dy - r * 1.3, c.dx + r * 1.6, c.dy - r * 0.2, c.dx, c.dy + r)
    ..close();

  @override
  bool shouldRepaint(PintorEscena old) =>
      old.estilo != estilo || old.temporada != temporada || old.oscuro != oscuro;
}
