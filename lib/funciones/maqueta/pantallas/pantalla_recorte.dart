import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/tema/colores.dart';
import '../../../core/tema/colores_contexto.dart';
import '../../../logica/maqueta/fondo_liso.dart';
import '../../../logica/maqueta/recorte_maqueta.dart';

/// Recorte listo: PNG con transparencia en la carpeta temporal.
class ResultadoRecorte {
  const ResultadoRecorte(this.ruta, this.proporcion);
  final String ruta;

  /// Ancho / alto de la imagen final.
  final double proporcion;
}

/// Lado máximo de la imagen que se edita: con 800 px el borrador va fluido
/// en teléfonos de gama media.
const ladoMaximoRecorte = 800;

Future<ui.Image> _imagenDesde(Uint8List pixelesPremultiplicados, int ancho, int alto) {
  final c = Completer<ui.Image>();
  ui.decodeImageFromPixels(pixelesPremultiplicados, ancho, alto, ui.PixelFormat.rgba8888, c.complete);
  return c.future;
}

typedef QuitarFondo = Future<FondoLiso> Function(Uint8List rgba, int ancho, int alto, int tolerancia);

FondoLiso _fondoLisoAislado(({Uint8List rgba, int ancho, int alto, int tolerancia}) a) =>
    quitarFondoLiso(a.rgba, a.ancho, a.alto, tolerancia: a.tolerancia);

/// Corre el fondo automático en otro hilo para no congelar la pantalla.
Future<FondoLiso> quitarFondoEnSegundoPlano(Uint8List rgba, int ancho, int alto, int tolerancia) =>
    compute(_fondoLisoAislado, (rgba: rgba, ancho: ancho, alto: alto, tolerancia: tolerancia));

/// "Quitar fondo" (DERCAS 12.7): automático para fondos lisos (v2.29) y
/// borrador manual para retocar. Todo ocurre en el teléfono: la imagen no
/// se sube a ningún servicio.
class PantallaRecorte extends StatefulWidget {
  const PantallaRecorte({
    super.key,
    required this.titulo,
    required this.cargarBytes,
    this.carpetaTemporal = getTemporaryDirectory,
    this.quitarFondo = quitarFondoEnSegundoPlano,
  });

  /// Nombre del artículo al que pertenece el recorte.
  final String titulo;

  /// Bytes de la foto (galería, cámara o foto del catálogo ya descargada).
  final Future<Uint8List> Function() cargarBytes;
  final Future<Directory> Function() carpetaTemporal;

  /// En las pruebas se ejecuta en el mismo hilo.
  final QuitarFondo quitarFondo;

  @override
  State<PantallaRecorte> createState() => _PantallaRecorteState();
}

class _PantallaRecorteState extends State<PantallaRecorte> {
  Uint8List? _rgba;

  /// Máscara con los trazos ya aplicados: cada trazo nuevo se suma aquí en
  /// lugar de recalcular todos (eso trababa el borrador).
  Uint8List? _mascaraActual;

  /// Repinta solo el área de dibujo mientras se pasa el dedo.
  final _repintar = ValueNotifier<int>(0);
  int _ancho = 0, _alto = 0;

  /// Máscara del fondo automático (null = foto completa).
  Uint8List? _base;
  int _tolerancia = toleranciaFondoPorDefecto;

  /// Resultado del automático para mostrar al dueño.
  String? _estadoAuto;
  final _trazos = <Trazo>[];
  Trazo? _actual;
  ui.Image? _vista;
  double _pincel = 22;
  bool _restaurar = false, _ocupado = true;
  String? _error;
  int _version = 0;
  Rect _destino = Rect.zero;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  @override
  void dispose() {
    _vista?.dispose();
    _repintar.dispose();
    super.dispose();
  }

  Future<void> _cargar() async {
    try {
      final bytes = await widget.cargarBytes();
      var codec = await ui.instantiateImageCodec(bytes);
      var imagen = (await codec.getNextFrame()).image;
      if (imagen.width > ladoMaximoRecorte || imagen.height > ladoMaximoRecorte) {
        final horizontal = imagen.width >= imagen.height;
        imagen.dispose();
        codec = await ui.instantiateImageCodec(bytes,
            targetWidth: horizontal ? ladoMaximoRecorte : null, targetHeight: horizontal ? null : ladoMaximoRecorte);
        imagen = (await codec.getNextFrame()).image;
      }
      final datos = await imagen.toByteData(format: ui.ImageByteFormat.rawStraightRgba);
      _ancho = imagen.width;
      _alto = imagen.height;
      imagen.dispose();
      _rgba = datos!.buffer.asUint8List();
      await _recomponer();
    } catch (_) {
      if (mounted) setState(() => _error = 'No se pudo abrir la imagen. Revisa tu conexión o prueba con otra foto.');
    }
  }

  Future<File> _escribirPng(Uint8List premultiplicado, int ancho, int alto, String nombre) async {
    final imagen = await _imagenDesde(premultiplicado, ancho, alto);
    final png = await imagen.toByteData(format: ui.ImageByteFormat.png);
    imagen.dispose();
    final carpeta = await widget.carpetaTemporal();
    final archivo = File('${carpeta.path}/${nombre}_${DateTime.now().microsecondsSinceEpoch}.png');
    await archivo.writeAsBytes(png!.buffer.asUint8List());
    return archivo;
  }

  /// Máscara desde cero: la del fondo automático (o opaca) más todos los
  /// trazos. Solo al deshacer, restablecer o cambiar la tolerancia.
  Uint8List _mascaraDesdeCero() {
    final base = _base;
    final m = base != null ? Uint8List.fromList(base) : (Uint8List(_ancho * _alto)..fillRange(0, _ancho * _alto, 255));
    for (final t in _trazos) {
      aplicarTrazo(m, _ancho, _alto, t);
    }
    return m;
  }

  Uint8List _mascara() => _mascaraActual ??= _mascaraDesdeCero();

  /// Vuelve a armar la vista previa; descarta resultados viejos.
  /// [desdeCero] recalcula la máscara (si no, usa la guardada).
  Future<void> _recomponer({bool desdeCero = true}) async {
    if (desdeCero) _mascaraActual = null;
    final version = ++_version;
    final imagen = await _imagenDesde(componerPremultiplicado(_rgba!, _mascara()), _ancho, _alto);
    if (!mounted || version != _version) {
      imagen.dispose();
      return;
    }
    setState(() {
      _vista?.dispose();
      _vista = imagen;
      _ocupado = false;
    });
  }

  void _deshacer() {
    if (_trazos.isEmpty) return;
    _trazos.removeLast();
    _recomponer();
  }

  void _restablecer() {
    _trazos.clear();
    _base = null;
    _estadoAuto = null;
    _tolerancia = toleranciaFondoPorDefecto;
    _recomponer();
  }

  /// "Quitar fondo automático": los retoques del borrador se conservan.
  Future<void> _automatico() async {
    final rgba = _rgba;
    if (rgba == null) return;
    setState(() => _ocupado = true);
    try {
      final r = await widget.quitarFondo(rgba, _ancho, _alto, _tolerancia);
      if (!mounted) return;
      _base = r.encontrado ? r.mascara : null;
      _estadoAuto = r.encontrado
          ? 'Fondo quitado. Si quedó algo, sube la tolerancia o retoca con el borrador.'
          : 'No encontré un fondo liso en esta foto. Usa el borrador manual.';
      await _recomponer();
    } catch (_) {
      if (mounted) setState(() => _ocupado = false);
      _aviso('No se pudo quitar el fondo. Usa el borrador manual.');
    }
  }

  ({double x, double y}) _aImagen(Offset p) => (
        x: (p.dx - _destino.left) * _ancho / _destino.width,
        y: (p.dy - _destino.top) * _alto / _destino.height,
      );

  Future<void> _listo() async {
    if (_rgba == null) return;
    setState(() => _ocupado = true);
    try {
      final recorte = recortarAlContenido(componerPremultiplicado(_rgba!, _mascara()), _ancho, _alto);
      if (recorte == null) {
        setState(() => _ocupado = false);
        _aviso('No quedó nada visible. Toca Restablecer o usa Restaurar.');
        return;
      }
      final archivo = await _escribirPng(recorte.rgba, recorte.ancho, recorte.alto, 'recorte');
      if (mounted) Navigator.pop(context, ResultadoRecorte(archivo.path, recorte.ancho / recorte.alto));
    } catch (_) {
      if (mounted) setState(() => _ocupado = false);
      _aviso('No se pudo guardar la imagen. Inténtalo de nuevo.');
    }
  }

  void _aviso(String texto) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(texto)));

  @override
  Widget build(BuildContext context) {
    final cargada = _vista != null;
    return Scaffold(
      appBar: AppBar(
        title: Text('Recortar: ${widget.titulo}', maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          TextButton(key: const ValueKey('recorte-restablecer'), onPressed: cargada ? _restablecer : null, child: const Text('Restablecer')),
        ],
      ),
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: _error != null
                    ? Center(child: Text(_error!, textAlign: TextAlign.center))
                    : !cargada
                        ? const Center(child: CircularProgressIndicator())
                        : _area(),
              ),
            ),
          ),
          if (_ocupado && cargada) const LinearProgressIndicator(minHeight: 2),
          Container(
            color: context.colorTarjeta,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              ..._controlesAutomatico(cargada),
              ..._controlesManual(),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(
                  child: OutlinedButton(
                    key: const ValueKey('recorte-cancelar'),
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancelar'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    key: const ValueKey('recorte-listo'),
                    onPressed: cargada && !_ocupado ? _listo : null,
                    child: const Text('Guardar recorte'),
                  ),
                ),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }

  /// Imagen sobre un fondo a cuadros (para ver la transparencia) y, en el
  /// modo manual, el área donde se pasa el dedo.
  Widget _area() => LayoutBuilder(builder: (context, limites) {
        final tam = limites.biggest;
        final ajuste = applyBoxFit(BoxFit.contain, Size(_ancho.toDouble(), _alto.toDouble()), tam);
        _destino = Alignment.center.inscribe(ajuste.destination, Offset.zero & tam);
                return GestureDetector(
          key: const ValueKey('recorte-area-recorte'),
          onPanStart: (d) {
                  // El pincel se mide en la pantalla; el trazo, en píxeles de la imagen.
                  _actual = Trazo(radio: _pincel * _ancho / _destino.width, restaurar: _restaurar)
                    ..puntos.add(_aImagen(d.localPosition));
                  _repintar.value++;
                },
          onPanUpdate: (d) {
                  final t = _actual;
                  if (t == null) return;
                  final p = _aImagen(d.localPosition), u = t.puntos.last;
                  // Se ignoran movimientos de menos de ~1 px de la imagen.
                  if ((p.x - u.x).abs() + (p.y - u.y).abs() < 1) return;
                  t.puntos.add(p);
                  _repintar.value++;
                },
          onPanEnd: (_) {
                  final t = _actual;
                  if (t == null) return;
                  _trazos.add(t);
                  // Solo el trazo nuevo se suma a la máscara guardada.
                  aplicarTrazo(_mascara(), _ancho, _alto, t);
                  _recomponer(desdeCero: false).then((_) {
                    if (identical(_actual, t)) {
                      _actual = null;
                      _repintar.value++;
                    }
                  });
                  setState(() {}); // habilita Deshacer
                },
          child: Stack(fit: StackFit.expand, children: [
            // La cuadrícula no cambia: se pinta una vez, en su propia capa.
            const RepaintBoundary(child: CustomPaint(painter: _PintorCuadros())),
            RepaintBoundary(
              child: CustomPaint(
                painter: _PintorRecorte(
                  imagen: _vista!,
                  destino: _destino,
                  trazo: () => _actual,
                  escala: _destino.width / _ancho,
                  repintar: _repintar,
                ),
              ),
            ),
          ]),
        );
      });

  List<Widget> _controlesAutomatico(bool cargada) => [
        FilledButton.tonalIcon(
          key: const ValueKey('recorte-automatico'),
          onPressed: cargada && !_ocupado ? _automatico : null,
          icon: const Icon(Icons.auto_fix_high),
          label: const Text('Quitar fondo automático'),
        ),
        if (_estadoAuto != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(_estadoAuto!,
                key: const ValueKey('recorte-estado-automatico'),
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: context.colorTexto, height: 1.35)),
          ),
        if (_base != null)
          Row(children: [
            const Text('Tolerancia', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            Expanded(
              child: Slider(
                key: const ValueKey('recorte-tolerancia'),
                value: _tolerancia.toDouble(),
                max: 100,
                divisions: 20,
                label: '$_tolerancia',
                onChanged: _ocupado ? null : (v) => setState(() => _tolerancia = v.round()),
                // Se recalcula al soltar, no en cada movimiento del dedo.
                onChangeEnd: _ocupado ? null : (_) => _automatico(),
              ),
            ),
          ]),
        const SizedBox(height: 8),
      ];

  List<Widget> _controlesManual() => [
        Row(children: [
          Expanded(
            child: SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: false, icon: Icon(Icons.auto_fix_normal, size: 18), label: Text('Borrar')),
                ButtonSegment(value: true, icon: Icon(Icons.brush_outlined, size: 18), label: Text('Restaurar', key: ValueKey('recorte-modo-restaurar'))),
              ],
              selected: {_restaurar},
              onSelectionChanged: (s) => setState(() => _restaurar = s.first),
            ),
          ),
          const SizedBox(width: 8),
          IconButton.outlined(
            key: const ValueKey('recorte-deshacer-trazo'),
            tooltip: 'Deshacer el último trazo',
            onPressed: _trazos.isEmpty ? null : _deshacer,
            icon: const Icon(Icons.undo),
          ),
        ]),
        Row(children: [
          const Text('Pincel', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          Expanded(
            child: Slider(
              value: _pincel,
              min: 4,
              max: 80,
              label: '${_pincel.round()}',
              onChanged: (v) => setState(() => _pincel = v),
            ),
          ),
        ]),
        Text('Pasa el dedo sobre lo que sobra. Con Restaurar recuperas lo que borraste de más.',
            style: TextStyle(fontSize: 12, color: context.colorTexto.withValues(alpha: .7), height: 1.35)),
      ];
}

/// Cuadrícula para ver la transparencia.
class _PintorCuadros extends CustomPainter {
  const _PintorCuadros();

  @override
  void paint(Canvas canvas, Size size) {
    const lado = 12.0;
    final oscuro = Paint()..color = ColoresEventa.secundario.withValues(alpha: .45);
    canvas.drawRect(Offset.zero & size, Paint()..color = ColoresEventa.superficie);
    for (var y = 0.0; y < size.height; y += lado) {
      for (var x = ((y ~/ lado).isEven ? 0.0 : lado); x < size.width; x += lado * 2) {
        canvas.drawRect(Rect.fromLTWH(x, y, lado, lado), oscuro);
      }
    }
  }

  @override
  bool shouldRepaint(_PintorCuadros old) => false;
}

class _PintorRecorte extends CustomPainter {
  _PintorRecorte({
    required this.imagen,
    required this.destino,
    required this.trazo,
    required this.escala,
    required Listenable repintar,
  }) : super(repaint: repintar);
  final ui.Image imagen;
  final Rect destino;
  final Trazo? Function() trazo;
  final double escala;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.saveLayer(destino, Paint());
    canvas.drawImageRect(
      imagen,
      Rect.fromLTWH(0, 0, imagen.width.toDouble(), imagen.height.toDouble()),
      destino,
      Paint()..filterQuality = FilterQuality.medium,
    );
    final t = trazo();
    if (t != null && t.puntos.isNotEmpty) {
      final camino = Path()..moveTo(destino.left + t.puntos.first.x * escala, destino.top + t.puntos.first.y * escala);
      for (final p in t.puntos.skip(1)) {
        camino.lineTo(destino.left + p.x * escala, destino.top + p.y * escala);
      }
      if (t.puntos.length == 1) camino.relativeLineTo(0.1, 0);
      canvas.drawPath(
        camino,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = t.radio * 2 * escala
          // Borrar: vista previa transparente; restaurar: marca lila.
          ..blendMode = t.restaurar ? BlendMode.srcOver : BlendMode.clear
          ..color = t.restaurar ? ColoresEventa.secundario.withValues(alpha: 0.6) : ColoresEventa.primario,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PintorRecorte old) => old.imagen != imagen || old.destino != destino || old.escala != escala;
}
