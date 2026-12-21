import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:eventaflex/core/tema/tema_app.dart';
import 'package:eventaflex/funciones/maqueta/pantallas/pantalla_recorte.dart';
import 'package:eventaflex/logica/maqueta/fondo_liso.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// PNG de 60×40: fondo casi blanco y un rectángulo rojo de 20×10 al centro.
Future<Uint8List> pngDePrueba({bool ruidoso = false}) async {
  const ancho = 60, alto = 40;
  final rgba = Uint8List(ancho * alto * 4);
  for (var y = 0; y < alto; y++) {
    for (var x = 0; x < ancho; x++) {
      final objeto = x >= 20 && x < 40 && y >= 15 && y < 25;
      final color = objeto
          ? [220, 40, 60]
          : ruidoso
              ? [(x * 97 + y * 31) % 256, (x * 13 + y * 151) % 256, (x * 211 + y * 7) % 256]
              : [248, 248, 246];
      rgba.setAll((y * ancho + x) * 4, [...color, 255]);
    }
  }
  final c = Completer<ui.Image>();
  ui.decodeImageFromPixels(rgba, ancho, alto, ui.PixelFormat.rgba8888, c.complete);
  final imagen = await c.future;
  final png = await imagen.toByteData(format: ui.ImageByteFormat.png);
  imagen.dispose();
  return png!.buffer.asUint8List();
}

/// Deja correr la decodificación y la escritura reales (fuera del reloj falso).
Future<void> esperar(WidgetTester tester) async {
  for (var i = 0; i < 15; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump();
  }
}

Future<FondoLiso> sinAislar(Uint8List rgba, int ancho, int alto, int tolerancia) async =>
    quitarFondoLiso(rgba, ancho, alto, tolerancia: tolerancia);

/// "Quitar fondo automático" en la pantalla de recorte (DERCAS 12.7, v2.29).
void main() {
  late Directory carpeta;
  setUp(() async => carpeta = await Directory.systemTemp.createTemp('recorte_'));
  tearDown(() => carpeta.delete(recursive: true));

  Future<List<ResultadoRecorte?>> abrir(WidgetTester tester, Uint8List png) async {
    final resultados = <ResultadoRecorte?>[];
    await tester.pumpWidget(MaterialApp(
      theme: TemaEventa.claro,
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async => resultados.add(await Navigator.of(context).push<ResultadoRecorte>(
              MaterialPageRoute(
                builder: (_) => PantallaRecorte(
                  titulo: 'Nueva pieza',
                  cargarBytes: () async => png,
                  quitarFondo: sinAislar,
                ),
              ),
            )),
            child: const Text('abrir'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('abrir'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await esperar(tester);
    return resultados;
  }

  testWidgets('quita el fondo liso y guarda el recorte ajustado al objeto', (tester) async {
    final png = (await tester.runAsync(pngDePrueba))!;
    final resultados = await abrir(tester, png);
    expect(find.text('Recortar: Nueva pieza'), findsOneWidget);
    expect(find.byKey(const ValueKey('recorte-tolerancia')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('recorte-automatico')));
    await esperar(tester);
    expect(find.text('Fondo quitado. Si quedó algo, sube la tolerancia o retoca con el borrador.'), findsOneWidget);
    expect(find.byKey(const ValueKey('recorte-tolerancia')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('recorte-listo')));
    await esperar(tester);
    final r = resultados.single!;
    // 20×10 del objeto + 2 px de margen por lado.
    expect(r.proporcion, closeTo(24 / 14, 0.001));
    // Sin archivo temporal: el PNG vuelve en memoria (v2.31).
    expect(r.png.sublist(1, 4), 'PNG'.codeUnits);
  });

  testWidgets('fondo recargado: avisa y no cambia la foto; Restablecer limpia', (tester) async {
    final png = (await tester.runAsync(() => pngDePrueba(ruidoso: true)))!;
    await abrir(tester, png);
    await tester.tap(find.byKey(const ValueKey('recorte-automatico')));
    await esperar(tester);
    expect(find.text('No encontré un fondo liso en esta foto. Usa el borrador manual.'), findsOneWidget);
    expect(find.byKey(const ValueKey('recorte-tolerancia')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('recorte-restablecer')));
    await esperar(tester);
    expect(find.byKey(const ValueKey('recorte-estado-automatico')), findsNothing);
  });
}
