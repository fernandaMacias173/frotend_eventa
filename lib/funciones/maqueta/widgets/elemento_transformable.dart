import 'dart:math' as math;

// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/textos_app.dart';
import '../../../core/tema/colores.dart';
import '../maqueta_controlador.dart';
import 'vista_articulo.dart';

typedef Transformar = void Function({Offset? centro, double? escala, double? rotacion});

/// Un elemento del lienzo: un dedo lo arrastra; dos dedos lo escalan y
/// rotan; las manijas (rotar arriba, escalar abajo a la derecha) permiten
/// hacerlo con un solo dedo.
class ElementoTransformable extends StatefulWidget {
  const ElementoTransformable({
    super.key,
    required this.elemento,
    required this.lienzo,
    required this.seleccionado,
    required this.modoRapido,
    required this.aLocal,
    required this.alSeleccionar,
    required this.alTransformar,
  });

  final ElementoLienzo elemento;
  final Size lienzo;
  final bool seleccionado;
  final bool modoRapido;

  /// Convierte una posición global de la pantalla a coordenadas del lienzo.
  final Offset Function(Offset global) aLocal;
  final VoidCallback alSeleccionar;
  final Transformar alTransformar;

  @override
  State<ElementoTransformable> createState() => _ElementoTransformableState();
}

class _ElementoTransformableState extends State<ElementoTransformable> {
  static const _margen = 30.0;
  static const _manija = 26.0;
  Offset _foco = Offset.zero;
  double _escala0 = 1, _rotacion0 = 0, _distancia0 = 1;

  ElementoLienzo get _e => widget.elemento;
  Offset get _centroPx => Offset(_e.centro.dx * widget.lienzo.width, _e.centro.dy * widget.lienzo.height);

  void _inicio(ScaleStartDetails d) {
    widget.alSeleccionar();
    _foco = d.focalPoint;
    _escala0 = _e.escala;
    _rotacion0 = _e.rotacion;
  }

  void _actualizar(ScaleUpdateDetails d) {
    // Se usa la posición global: no la afecta la rotación del elemento.
    final delta = d.focalPoint - _foco;
    _foco = d.focalPoint;
    final dosDedos = d.pointerCount > 1;
    widget.alTransformar(
      centro: _e.centro + Offset(delta.dx / widget.lienzo.width, delta.dy / widget.lienzo.height),
      escala: dosDedos ? _escala0 * d.scale : null,
      rotacion: dosDedos ? _rotacion0 + d.rotation : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = tamanoEn(_e.articulo, _e.escala, widget.lienzo, modoRapido: widget.modoRapido);
    final c = _centroPx;
    final sel = widget.seleccionado;
    return Positioned(
      left: c.dx - t.width / 2 - _margen,
      top: c.dy - t.height / 2 - _margen,
      width: t.width + 2 * _margen,
      height: t.height + 2 * _margen,
      child: Transform.rotate(
        angle: _e.rotacion,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: _margen,
              top: _margen,
              width: t.width,
              height: t.height,
              child: Semantics(
                label: _e.articulo.nombre,
                button: true,
                selected: sel,
                child: GestureDetector(
                  key: ValueKey('elemento-${_e.uid}'),
                  behavior: HitTestBehavior.opaque,
                  onTap: widget.alSeleccionar,
                  onScaleStart: _inicio,
                  onScaleUpdate: _actualizar,
                  child: VistaArticulo(_e.articulo, modoRapido: widget.modoRapido),
                ),
              ),
            ),
            if (sel) ...[
              const Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _MarcoSeleccion(_margen, _manija)))),
              Positioned(
                left: _margen + t.width / 2 - _manija / 2,
                top: 0,
                width: _manija,
                height: _manija,
                child: GestureDetector(
                  key: const ValueKey('manija-rotar'),
                  onPanUpdate: (d) {
                    final p = widget.aLocal(d.globalPosition) - _centroPx;
                    widget.alTransformar(rotacion: math.atan2(p.dy, p.dx) + math.pi / 2);
                  },
                  child: _Manija(Icons.rotate_right, context.textos.maquetaRotar),
                ),
              ),
              Positioned(
                left: _margen + t.width - _manija / 2,
                top: _margen + t.height - _manija / 2,
                width: _manija,
                height: _manija,
                child: GestureDetector(
                  key: const ValueKey('manija-escalar'),
                  onPanStart: (d) {
                    _escala0 = _e.escala;
                    _distancia0 = math.max((widget.aLocal(d.globalPosition) - _centroPx).distance, 1);
                  },
                  onPanUpdate: (d) {
                    final distancia = (widget.aLocal(d.globalPosition) - _centroPx).distance;
                    widget.alTransformar(escala: _escala0 * distancia / _distancia0);
                  },
                  child: _Manija(Icons.open_in_full, context.textos.maquetaCambiarTamano),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Manija extends StatelessWidget {
  const _Manija(this.icono, this.etiqueta);
  final IconData icono;
  final String etiqueta;

  @override
  Widget build(BuildContext context) => Semantics(
        label: etiqueta,
        child: Container(
          decoration: BoxDecoration(
            color: ColoresEventa.superficie,
            shape: BoxShape.circle,
            border: Border.all(color: ColoresEventa.primario, width: 1.2),
            boxShadow: [BoxShadow(color: ColoresEventa.primario.withValues(alpha: .2), blurRadius: 4)],
          ),
          child: Icon(icono, size: 14, color: ColoresEventa.primario),
        ),
      );
}

/// Marco punteado con puntos de agarre, como en el diseño de referencia.
class _MarcoSeleccion extends CustomPainter {
  const _MarcoSeleccion(this.margen, this.manija);
  final double margen;
  final double manija;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Rect.fromLTRB(margen, margen, size.width - margen, size.height - margen);
    final linea = Paint()
      ..color = ColoresEventa.primario.withValues(alpha: 0.75)
      ..strokeWidth = 1.3;
    void punteada(Offset a, Offset b) {
      final total = (b - a).distance;
      final dir = (b - a) / total;
      for (var d = 0.0; d < total; d += 8) {
        canvas.drawLine(a + dir * d, a + dir * math.min(d + 4.5, total), linea);
      }
    }

    punteada(r.topLeft, r.topRight);
    punteada(r.topRight, r.bottomRight);
    punteada(r.bottomRight, r.bottomLeft);
    punteada(r.bottomLeft, r.topLeft);
    canvas.drawLine(Offset(r.center.dx, manija), Offset(r.center.dx, r.top), linea);
    final cuadro = Paint()..color = ColoresEventa.superficie;
    final borde = Paint()
      ..color = ColoresEventa.primario
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    for (final p in [r.topLeft, r.topCenter, r.topRight, r.centerLeft, r.centerRight, r.bottomLeft, r.bottomCenter]) {
      final q = Rect.fromCenter(center: p, width: 8, height: 8);
      canvas
        ..drawRect(q, cuadro)
        ..drawRect(q, borde);
    }
  }

  @override
  bool shouldRepaint(_MarcoSeleccion old) => false;
}
