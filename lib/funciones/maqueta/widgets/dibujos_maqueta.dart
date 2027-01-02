import 'dart:math' as math;

// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/tema/colores.dart';
import '../../../logica/maqueta/dibujo_sugerido.dart';

// Colores de las ilustraciones: todos salen de la paleta oficial (DERCAS
// 19.3), con mezclas y transparencias para dar volumen. Sin códigos sueltos.
const _az = ColoresEventa.primario;
const _li = ColoresEventa.secundario;
const _me = ColoresEventa.terciario;
const _am = ColoresEventa.ambar;
const _co = ColoresEventa.coral;
const _bl = ColoresEventa.superficie;
const _hu = ColoresEventa.fondo;
final _oro = _am;
final _oroClaro = Color.lerp(_am, _bl, .45)!;
final _bronce = _az;
const _blanco = _bl;
const _crema = _hu;
final _grisTela = Color.lerp(_hu, _li, .3)!;
final _sombra = _az.withValues(alpha: .2);
final _madera = Color.lerp(_li, _az, .35)!;
final _maderaOscura = Color.lerp(_li, _az, .6)!;
final _rosa = Color.lerp(_co, _bl, .45)!;
final _rosaFuerte = _co;
final _rosaPalido = Color.lerp(_co, _bl, .75)!;
final _champan = Color.lerp(_am, _bl, .65)!;
final _hoja = _me;
final _hojaOscura = Color.lerp(_me, _az, .35)!;
final _luz = Color.lerp(_am, _bl, .4)!;
final _llama = _am;

/// Dibujo vectorial de un artículo (respaldo sin foto y modo rápido, 12.7).
/// Con [tonos] (adornos rápidos, v2.36), los ramos, globos y lazos usan esos
/// colores de la paleta en vez de los de siempre.
class PintorElemento extends CustomPainter {
  const PintorElemento(this.tipo, {this.tonos, this.conLazo = false});
  final Dibujo tipo;
  final List<Color>? tonos;

  /// Adorno armado (v2.37): un lazo pequeño en la base del ramo o los globos.
  final bool conLazo;

  /// Variaciones (claras) de los colores elegidos, alternadas.
  List<Color>? get _variados {
    final t = tonos;
    if (t == null || t.isEmpty) return null;
    return [
      for (final f in const [0.0, .35, .6, .15]) for (final c in t) Color.lerp(c, _bl, f)!,
    ];
  }

  @override
  void paint(Canvas c, Size s) {
    switch (tipo) {
      case Dibujo.silla:
        _silla(c, s);
      case Dibujo.mesaRedonda:
        _mesaRedonda(c, s);
      case Dibujo.mantel:
        _mantel(c, s);
      case Dibujo.mesaRectangular:
        _mesaRectangular(c, s);
      case Dibujo.arco:
        _arco(c, s);
      case Dibujo.panelFondo:
        _panel(c, s);
      case Dibujo.centroMesa:
        _centroMesa(c, s);
      case Dibujo.arregloFloral:
        _arregloPiso(c, s, _variados);
      case Dibujo.guirnaldaFloral:
        _guirnaldaFloral(c, s);
      case Dibujo.columnaGlobos:
        _columnaGlobos(c, s, _variados);
      case Dibujo.racimoGlobos:
        _racimo(c, s, _variados);
      case Dibujo.guirnaldaGlobos:
        _guirnaldaGlobos(c, s, _variados);
      case Dibujo.lazo:
        _lazo(c, s, tonos);
      case Dibujo.serieLuces:
        _serieLuces(c, s);
      case Dibujo.farol:
        _farol(c, s);
      case Dibujo.velas:
        _velas(c, s);
      case Dibujo.pastel:
        _pastel(c, s);
    }
    if (conLazo && tipo != Dibujo.lazo) _lazoEnBase(c, s, tipo, tonos);
  }

  @override
  bool shouldRepaint(PintorElemento old) => old.tipo != tipo || old.conLazo != conLazo || !_mismos(old.tonos, tonos);
}

bool _mismos(List<Color>? a, List<Color>? b) {
  if (a == null || b == null) return a == b;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

Paint _relleno(Color color) => Paint()..color = color;
Paint _trazo(Color color, double ancho) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = ancho
  ..strokeCap = StrokeCap.round;

void _silla(Canvas c, Size s) {
  final w = s.width, h = s.height;
  final grueso = _trazo(_oro, w * 0.075), fino = _trazo(_oro, w * 0.045);
  // Patas traseras, más cortas por la perspectiva.
  c.drawLine(Offset(w * .26, h * .58), Offset(w * .3, h * .93), fino);
  c.drawLine(Offset(w * .74, h * .58), Offset(w * .7, h * .93), fino);
  // Respaldo: postes, travesaños y barrotes.
  c.drawLine(Offset(w * .2, h * .04), Offset(w * .18, h * .6), grueso);
  c.drawLine(Offset(w * .8, h * .04), Offset(w * .82, h * .6), grueso);
  c.drawLine(Offset(w * .2, h * .05), Offset(w * .8, h * .05), grueso);
  c.drawLine(Offset(w * .2, h * .31), Offset(w * .8, h * .31), fino);
  for (final x in [.36, .5, .64]) {
    c.drawLine(Offset(w * x, h * .07), Offset(w * x, h * .3), fino);
  }
  // Patas delanteras y travesaño.
  c.drawLine(Offset(w * .12, h * .62), Offset(w * .09, h * .985), grueso);
  c.drawLine(Offset(w * .88, h * .62), Offset(w * .91, h * .985), grueso);
  c.drawLine(Offset(w * .12, h * .84), Offset(w * .88, h * .84), fino);
  // Asiento con cojín blanco.
  final asiento = RRect.fromRectAndRadius(Rect.fromLTRB(w * .05, h * .54, w * .95, h * .65), Radius.circular(w * .07));
  c.drawRRect(asiento.shift(Offset(0, h * .015)), _relleno(_sombra));
  c.drawRRect(asiento, _relleno(_blanco));
  c.drawRRect(asiento, _trazo(_grisTela, w * .02));
}

void _mesaRedonda(Canvas c, Size s) {
  final w = s.width, h = s.height;
  final base = Rect.fromLTRB(w * .26, h * .84, w * .74, h * .98);
  c.drawOval(base.shift(Offset(0, h * .01)), _relleno(_sombra));
  c.drawOval(base, _relleno(_maderaOscura));
  c.drawRect(Rect.fromLTRB(w * .45, h * .3, w * .55, h * .9), _relleno(_maderaOscura));
  final tapa = Rect.fromLTRB(w * .02, h * .06, w * .98, h * .38);
  c.drawOval(tapa.shift(Offset(0, h * .06)), _relleno(_maderaOscura));
  c.drawOval(tapa, _relleno(_madera));
  c.drawOval(tapa.deflate(w * .06), _trazo(_maderaOscura.withValues(alpha: .25), w * .01));
}

void _mantel(Canvas c, Size s) {
  final w = s.width, h = s.height;
  final caida = Path()
    ..moveTo(w * .06, h * .13)
    ..cubicTo(w * .0, h * .45, w * .0, h * .75, w * .03, h * .95);
  // Basta ondulada.
  const ondas = 6;
  for (var i = 0; i < ondas; i++) {
    final x0 = w * (.03 + .94 * i / ondas), x1 = w * (.03 + .94 * (i + 1) / ondas);
    caida.quadraticBezierTo((x0 + x1) / 2, h * (i.isEven ? 1.0 : .93), x1, h * .95);
  }
  caida
    ..cubicTo(w * 1.0, h * .75, w * 1.0, h * .45, w * .94, h * .13)
    ..close();
  c.drawPath(caida.shift(Offset(w * .015, h * .015)), _relleno(_sombra));
  c.drawPath(caida, _relleno(_blanco));
  final pliegue = _trazo(_grisTela, w * .012);
  for (final x in [.2, .38, .56, .74, .88]) {
    c.drawLine(Offset(w * x, h * .3), Offset(w * (x + (x - .5) * .08), h * .94), pliegue);
  }
  c.drawPath(caida, _trazo(_grisTela, w * .012));
  final tapa = Rect.fromLTRB(w * .06, h * .02, w * .94, h * .24);
  c.drawOval(tapa, _relleno(_crema));
  c.drawOval(tapa, _trazo(_grisTela, w * .012));
}

void _mesaRectangular(Canvas c, Size s) {
  final w = s.width, h = s.height;
  final pata = _relleno(_maderaOscura);
  c.drawRect(Rect.fromLTRB(w * .13, h * .4, w * .17, h * .86), pata);
  c.drawRect(Rect.fromLTRB(w * .83, h * .4, w * .87, h * .86), pata);
  final tapa = Path()
    ..moveTo(w * .1, h * .08)
    ..lineTo(w * .9, h * .08)
    ..lineTo(w, h * .4)
    ..lineTo(0, h * .4)
    ..close();
  c.drawPath(tapa, _relleno(_madera));
  for (final y in [.18, .28]) {
    c.drawLine(Offset(w * .06, h * y + h * .02), Offset(w * .94, h * y + h * .02), _trazo(_maderaOscura.withValues(alpha: .3), h * .015));
  }
  c.drawRect(Rect.fromLTRB(0, h * .4, w, h * .5), _relleno(_maderaOscura));
  c.drawRect(Rect.fromLTRB(w * .03, h * .5, w * .08, h * .99), pata);
  c.drawRect(Rect.fromLTRB(w * .92, h * .5, w * .97, h * .99), pata);
}

void _arco(Canvas c, Size s) {
  final w = s.width, h = s.height;
  final r = w * .42, cx = w / 2, cy = r + w * .06;
  final camino = Path()
    ..moveTo(cx - r, h * .97)
    ..lineTo(cx - r, cy)
    ..arcTo(Rect.fromCircle(center: Offset(cx, cy), radius: r), math.pi, math.pi, false)
    ..lineTo(cx + r, h * .97);
  c.drawPath(camino.shift(Offset(w * .012, w * .012)), _trazo(_sombra, w * .06));
  c.drawPath(camino, _trazo(_oro, w * .06));
  c.drawPath(camino.shift(Offset(-w * .01, -w * .006)), _trazo(_oroClaro, w * .016));
  for (final x in [cx - r, cx + r]) {
    c.drawRRect(
      RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x, h * .975), width: w * .16, height: h * .035), Radius.circular(w * .02)),
      _relleno(_oro),
    );
  }
}

void _panel(Canvas c, Size s) {
  final w = s.width, h = s.height;
  final r = w * .45, cx = w / 2;
  final panel = Path()
    ..moveTo(cx - r, h)
    ..lineTo(cx - r, r + w * .03)
    ..arcTo(Rect.fromCircle(center: Offset(cx, r + w * .03), radius: r), math.pi, math.pi, false)
    ..lineTo(cx + r, h)
    ..close();
  c.drawPath(panel.shift(Offset(w * .02, w * .02)), _relleno(_sombra));
  c.drawPath(panel, _relleno(_champan));
  c.drawPath(panel, _trazo(_oro, w * .025));
}

void _globo(Canvas c, Offset centro, double r, Color color) {
  final ovalo = Rect.fromCenter(center: centro, width: r * 2, height: r * 2.2);
  c.drawOval(ovalo.shift(Offset(r * .12, r * .14)), _relleno(_sombra));
  c.drawOval(ovalo, _relleno(color));
  c.drawOval(
    Rect.fromCenter(center: centro + Offset(-r * .38, -r * .45), width: r * .5, height: r * .36),
    _relleno(_blanco.withValues(alpha: .55)),
  );
}

void _flor(Canvas c, Offset centro, double r, Color color) {
  c.drawCircle(centro + Offset(r * .1, r * .12), r, _relleno(_sombra));
  c.drawCircle(centro, r, _relleno(color));
  final p = _trazo(Color.lerp(color, _rosaFuerte, .45)!, r * .18);
  c.drawArc(Rect.fromCircle(center: centro, radius: r * .55), .4, 4.2, false, p);
  c.drawCircle(centro, r * .18, _relleno(Color.lerp(color, _rosaFuerte, .6)!));
}

void _hojaEn(Canvas c, Offset centro, double largo, double angulo, {bool oscura = false}) {
  c.save();
  c.translate(centro.dx, centro.dy);
  c.rotate(angulo);
  c.drawOval(Rect.fromCenter(center: Offset(largo / 2, 0), width: largo, height: largo * .42), _relleno(oscura ? _hojaOscura : _hoja));
  c.restore();
}

/// Ramillete reutilizado por centros de mesa y arreglos de piso.
void _ramillete(Canvas c, Offset centro, double radio, [List<Color>? tonos]) {
  final azar = math.Random(7);
  for (var i = 0; i < 9; i++) {
    final a = -math.pi + i * math.pi / 8;
    _hojaEn(c, centro + Offset(math.cos(a), math.sin(a)) * radio * .55, radio * .7, a, oscura: i.isOdd);
  }
  final colores = tonos ?? [_rosa, _blanco, _rosaPalido, _rosaFuerte, _blanco, _rosa, _champan];
  for (var i = 0; i < 9; i++) {
    final a = azar.nextDouble() * math.pi * 2, d = azar.nextDouble() * radio * .55;
    _flor(c, centro + Offset(math.cos(a) * d, math.sin(a) * d * .8), radio * (.26 + azar.nextDouble() * .12), colores[i % colores.length]);
  }
}

void _centroMesa(Canvas c, Size s) {
  final w = s.width, h = s.height;
  final florero = Path()
    ..moveTo(w * .34, h * .62)
    ..lineTo(w * .66, h * .62)
    ..lineTo(w * .6, h)
    ..lineTo(w * .4, h)
    ..close();
  c.drawPath(florero, _relleno(_li.withValues(alpha: .25)));
  c.drawPath(florero, _trazo(_blanco, w * .025));
  _ramillete(c, Offset(w * .5, h * .4), w * .46);
}

void _arregloPiso(Canvas c, Size s, [List<Color>? tonos]) {
  final w = s.width, h = s.height;
  final urna = Path()
    ..moveTo(w * .3, h * .58)
    ..quadraticBezierTo(w * .22, h * .75, w * .4, h * .88)
    ..lineTo(w * .36, h)
    ..lineTo(w * .64, h)
    ..lineTo(w * .6, h * .88)
    ..quadraticBezierTo(w * .78, h * .75, w * .7, h * .58)
    ..close();
  c.drawPath(urna, _relleno(_oro));
  c.drawPath(urna, _trazo(_oroClaro, w * .015));
  _ramillete(c, Offset(w * .5, h * .34), w * .5, tonos);
}

Offset _cuadratica(Offset a, Offset ctrl, Offset b, double t) =>
    a * ((1 - t) * (1 - t)) + ctrl * (2 * (1 - t) * t) + b * (t * t);

void _guirnaldaFloral(Canvas c, Size s) {
  final w = s.width, h = s.height;
  final a = Offset(w * .04, h * .22), ctrl = Offset(w * .5, h * 1.25), b = Offset(w * .96, h * .22);
  final colores = [_rosa, _blanco, _rosaPalido, _rosaFuerte];
  for (var i = 0; i <= 16; i++) {
    final p = _cuadratica(a, ctrl, b, i / 16);
    _hojaEn(c, p, h * .32, i.isEven ? -.8 : 2.4, oscura: i % 3 == 0);
  }
  for (var i = 0; i <= 12; i++) {
    _flor(c, _cuadratica(a, ctrl, b, i / 12), h * (i.isEven ? .17 : .13), colores[i % colores.length]);
  }
}

void _columnaGlobos(Canvas c, Size s, [List<Color>? tonos]) {
  final w = s.width, h = s.height;
  c.drawOval(Rect.fromLTRB(w * .1, h * .955, w * .9, h), _relleno(_oro));
  c.drawLine(Offset(w * .5, h * .12), Offset(w * .5, h * .97), _trazo(_bronce, w * .04));
  final colores = tonos ?? [_rosa, _blanco, _champan];
  final n = colores.length;
  var fila = 0;
  for (var y = h * .9; y > h * .2; y -= w * .34, fila++) {
    _globo(c, Offset(w * (fila.isEven ? .3 : .7), y), w * .24, colores[fila % n]);
    _globo(c, Offset(w * (fila.isEven ? .7 : .3), y - w * .06), w * .24, colores[(fila + 1) % n]);
  }
  _globo(c, Offset(w * .5, h * .1), w * .3, tonos?.first ?? _rosaFuerte);
}

void _racimo(Canvas c, Size s, [List<Color>? tonos]) {
  final w = s.width, h = s.height;
  final nudo = Offset(w * .5, h * .9);
  final base = tonos ?? [_rosa, _blanco, _rosaFuerte, _champan, _rosaPalido];
  final globos = [
    for (final (i, (x, y)) in const [(.3, .2), (.7, .22), (.5, .1), (.38, .38), (.64, .38)].indexed) (x, y, base[i % base.length]),
  ];
  for (final (x, y, _) in globos) {
    c.drawLine(Offset(w * x, h * y + w * .19), nudo, _trazo(_az.withValues(alpha: .45), w * .012));
  }
  for (final (x, y, color) in globos) {
    _globo(c, Offset(w * x, h * y), w * .17, color);
  }
  c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: nudo + Offset(0, h * .04), width: w * .16, height: h * .08), Radius.circular(w * .03)), _relleno(_oro));
}

void _guirnaldaGlobos(Canvas c, Size s, [List<Color>? tonos]) {
  final w = s.width, h = s.height;
  final azar = math.Random(21);
  final colores = tonos ?? [_rosa, _blanco, _rosaPalido, _champan, _rosaFuerte, _blanco];
  // Curva orgánica: sube por la izquierda, cruza arriba y baja a media altura.
  Offset punto(double t) {
    final a = Offset(w * .1, h * .98), c1 = Offset(w * -.05, h * .2), c2 = Offset(w * .7, h * -.15), b = Offset(w * .92, h * .55);
    final u = 1 - t;
    return a * (u * u * u) + c1 * (3 * u * u * t) + c2 * (3 * u * t * t) + b * (t * t * t);
  }

  for (var i = 0; i < 10; i++) {
    _hojaEn(c, punto(i / 9), w * .09, azar.nextDouble() * math.pi * 2, oscura: i.isOdd);
  }
  for (var i = 0; i < 44; i++) {
    final t = i / 43;
    final jitter = Offset((azar.nextDouble() - .5) * w * .09, (azar.nextDouble() - .5) * w * .09);
    _globo(c, punto(t) + jitter, w * (.035 + azar.nextDouble() * .05), colores[azar.nextInt(colores.length)]);
  }
}

void _brillo(Canvas c, Offset centro, double radio) {
  c.drawCircle(
    centro,
    radio,
    Paint()
      ..shader = RadialGradient(colors: [_luz.withValues(alpha: .75), _luz.withValues(alpha: 0)])
          .createShader(Rect.fromCircle(center: centro, radius: radio)),
  );
}

void _serieLuces(Canvas c, Size s) {
  final w = s.width, h = s.height;
  final cable = _trazo(_az, h * .03);
  const tramos = 3;
  for (var i = 0; i < tramos; i++) {
    final a = Offset(w * i / tramos, h * .12), b = Offset(w * (i + 1) / tramos, h * .12);
    final ctrl = Offset((a.dx + b.dx) / 2, h * 1.3);
    final camino = Path()
      ..moveTo(a.dx, a.dy)
      ..quadraticBezierTo(ctrl.dx, ctrl.dy, b.dx, b.dy);
    c.drawPath(camino, cable);
    for (var j = 1; j < 6; j++) {
      final p = _cuadratica(a, ctrl, b, j / 6);
      _brillo(c, p + Offset(0, h * .14), h * .32);
      c.drawCircle(p + Offset(0, h * .12), h * .085, _relleno(_luz));
      c.drawCircle(p + Offset(0, h * .1), h * .04, _relleno(_blanco));
    }
  }
}

void _farol(Canvas c, Size s) {
  final w = s.width, h = s.height;
  final metal = _relleno(_bronce);
  c.drawCircle(Offset(w * .5, h * .05), w * .1, _trazo(_bronce, w * .05));
  c.drawPath(
    Path()
      ..moveTo(w * .25, h * .1)
      ..lineTo(w * .75, h * .1)
      ..lineTo(w * .92, h * .2)
      ..lineTo(w * .08, h * .2)
      ..close(),
    metal,
  );
  final cuerpo = Rect.fromLTRB(w * .14, h * .2, w * .86, h * .9);
  c.drawRect(cuerpo, _relleno(_blanco.withValues(alpha: .25)));
  _brillo(c, Offset(w * .5, h * .58), w * .55);
  c.drawRect(Rect.fromLTRB(w * .4, h * .58, w * .6, h * .86), _relleno(_crema));
  c.drawOval(Rect.fromCenter(center: Offset(w * .5, h * .53), width: w * .14, height: h * .08), _relleno(_llama));
  c.drawRect(cuerpo, _trazo(_bronce, w * .06));
  c.drawLine(Offset(w * .5, h * .2), Offset(w * .5, h * .42), _trazo(_bronce, w * .03));
  c.drawRect(Rect.fromLTRB(w * .06, h * .9, w * .94, h * .98), metal);
}

void _velas(Canvas c, Size s) {
  final w = s.width, h = s.height;
  for (final (x, alto) in [(.22, .5), (.5, .75), (.78, .6)]) {
    final top = h * (1 - alto);
    _brillo(c, Offset(w * x, top - h * .06), w * .2);
    c.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTRB(w * (x - .1), top, w * (x + .1), h * .98), Radius.circular(w * .03)),
      _relleno(_crema),
    );
    c.drawRect(Rect.fromLTRB(w * (x + .04), top, w * (x + .1), h * .98), _relleno(_grisTela.withValues(alpha: .6)));
    c.drawOval(Rect.fromCenter(center: Offset(w * x, top - h * .06), width: w * .07, height: h * .1), _relleno(_llama));
  }
  c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(w * .04, h * .95, w * .96, h), Radius.circular(w * .03)), _relleno(_oro));
}

/// Patio de ejemplo (cuando aún no se sube una foto del espacio).
void _pastel(Canvas c, Size s) {
  final w = s.width, h = s.height;
  // Base / bandeja.
  c.drawOval(Rect.fromLTRB(w * .04, h * .86, w * .96, h * .98), _relleno(_grisTela));
  // Piso inferior, superior y glaseado.
  final abajo = RRect.fromLTRBR(w * .12, h * .52, w * .88, h * .9, Radius.circular(w * .04));
  final arriba = RRect.fromLTRBR(w * .26, h * .24, w * .74, h * .54, Radius.circular(w * .04));
  c.drawRRect(abajo, _relleno(_rosa));
  c.drawRRect(arriba, _relleno(_rosaPalido));
  final goteo = Path()..moveTo(w * .12, h * .58);
  for (var i = 0; i <= 8; i++) {
    final x = w * (.12 + i * .095);
    goteo.quadraticBezierTo(x - w * .02, h * (i.isEven ? .66 : .61), x, h * .58);
  }
  goteo
    ..lineTo(w * .88, h * .52)
    ..lineTo(w * .12, h * .52)
    ..close();
  c.drawPath(goteo, _relleno(_blanco));
  c.drawRect(Rect.fromLTRB(w * .26, h * .44, w * .74, h * .48), _relleno(_rosaFuerte.withValues(alpha: .6)));
  // Frutas y vela.
  for (final x in [.34, .5, .66]) {
    c.drawCircle(Offset(w * x, h * .24), w * .045, _relleno(_rosaFuerte));
  }
  c.drawRect(Rect.fromLTRB(w * .485, h * .06, w * .515, h * .22), _relleno(_li));
  c.drawOval(Rect.fromCenter(center: Offset(w * .5, h * .04), width: w * .05, height: h * .06), _relleno(_llama));
}

class PintorPatio extends CustomPainter {
  const PintorPatio();

  @override
  void paint(Canvas c, Size s) {
    final w = s.width, h = s.height;
    final cielo = Rect.fromLTWH(0, 0, w, h * .5);
    c.drawRect(
      cielo,
      Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color.lerp(_li, _bl, .7)!, _hu]).createShader(cielo),
    );
    // Casa a la izquierda.
    c.drawRect(Rect.fromLTRB(0, h * .16, w * .3, h * .52), _relleno(Color.lerp(_hu, _am, .18)!));
    c.drawPath(
      Path()
        ..moveTo(-w * .02, h * .17)
        ..lineTo(w * .14, h * .06)
        ..lineTo(w * .32, h * .17)
        ..close(),
      _relleno(Color.lerp(_co, _az, .25)!),
    );
    for (final x in [.04, .17]) {
      c.drawRect(Rect.fromLTWH(w * x, h * .24, w * .08, h * .1), _relleno(Color.lerp(_li, _bl, .5)!));
    }
    // Árboles y seto.
    final azar = math.Random(3);
    for (var i = 0; i < 14; i++) {
      final x = w * (.25 + i * .06), y = h * (.3 + azar.nextDouble() * .1);
      c.drawCircle(Offset(x, y), w * (.07 + azar.nextDouble() * .05), _relleno(i.isEven ? _me : Color.lerp(_me, _az, .2)!));
    }
    c.drawRect(Rect.fromLTRB(w * .25, h * .42, w, h * .53), _relleno(Color.lerp(_li, _az, .55)!));
    for (var x = w * .27; x < w; x += w * .035) {
      c.drawLine(Offset(x, h * .42), Offset(x, h * .53), _trazo(Color.lerp(_li, _az, .75)!, 1));
    }
    // Césped y piso de piedra en perspectiva.
    c.drawRect(Rect.fromLTRB(0, h * .52, w, h * .6), _relleno(Color.lerp(_me, _hu, .25)!));
    final piso = Rect.fromLTRB(0, h * .58, w, h);
    c.drawRect(piso, _relleno(Color.lerp(_hu, _li, .22)!));
    final junta = _trazo(Color.lerp(_hu, _li, .45)!, 1.2);
    final fuga = Offset(w * .5, h * .25);
    for (var i = -6; i <= 6; i++) {
      final abajo = Offset(w * .5 + i * w * .16, h);
      final t = (h * .58 - fuga.dy) / (abajo.dy - fuga.dy);
      c.drawLine(Offset.lerp(fuga, abajo, t)!, abajo, junta);
    }
    for (var y = h * .6, paso = h * .025; y < h; y += paso, paso *= 1.35) {
      c.drawLine(Offset(0, y), Offset(w, y), junta);
    }
  }

  @override
  bool shouldRepaint(PintorPatio old) => false;
}

/// Lazo o moño (v2.36): dos alas, dos cintas y el nudo, del primer color
/// elegido (Coral si no hay) con el segundo en las cintas.
void _lazo(Canvas c, Size s, List<Color>? tonos) {
  final w = s.width, h = s.height;
  final color = tonos == null || tonos.isEmpty ? _co : tonos.first;
  final cinta = tonos != null && tonos.length > 1 ? tonos[1] : Color.lerp(color, _az, .2)!;
  final oscuro = Color.lerp(color, _az, .3)!;
  final nudo = Offset(w * .5, h * .42);
  for (final lado in const [-1.0, 1.0]) {
    final cola = Path()
      ..moveTo(nudo.dx, nudo.dy)
      ..lineTo(nudo.dx + lado * w * .22, h * .98)
      ..lineTo(nudo.dx + lado * w * .12, h * .88)
      ..lineTo(nudo.dx + lado * w * .04, h * .96)
      ..close();
    c.drawPath(cola.shift(Offset(w * .01, h * .02)), _relleno(_sombra));
    c.drawPath(cola, _relleno(cinta));
    final ala = Path()
      ..moveTo(nudo.dx, nudo.dy)
      ..cubicTo(nudo.dx + lado * w * .25, h * -.05, nudo.dx + lado * w * .58, h * .12, nudo.dx + lado * w * .46, h * .45)
      ..cubicTo(nudo.dx + lado * w * .38, h * .72, nudo.dx + lado * w * .14, h * .6, nudo.dx, nudo.dy)
      ..close();
    c.drawPath(ala.shift(Offset(w * .012, h * .025)), _relleno(_sombra));
    c.drawPath(ala, _relleno(color));
    c.drawPath(ala, _trazo(oscuro, w * .012));
  }
  c.drawRRect(
    RRect.fromRectAndRadius(Rect.fromCenter(center: nudo, width: w * .16, height: h * .3), Radius.circular(w * .04)),
    _relleno(oscuro),
  );
}

/// Lazo pequeño del adorno armado: en el cuello del florero o en el nudo de
/// los globos. Usa el segundo color (o el primero) para contrastar.
void _lazoEnBase(Canvas c, Size s, Dibujo tipo, List<Color>? tonos) {
  final w = s.width, h = s.height;
  final (cx, cy, ancho) = switch (tipo) {
    Dibujo.arregloFloral => (.5, .6, .42),
    Dibujo.columnaGlobos => (.5, .9, .8),
    _ => (.5, .86, .38),
  };
  final color = tonos == null || tonos.isEmpty ? null : [tonos.length > 1 ? tonos[1] : tonos.first];
  final tam = Size(w * ancho, w * ancho / 1.4);
  c.save();
  c.translate(w * cx - tam.width / 2, h * cy - tam.height * .42);
  _lazo(c, tam, color);
  c.restore();
}
