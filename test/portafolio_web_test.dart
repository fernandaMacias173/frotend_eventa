// Portafolio en la App Web (DERCAS 12.2 y 22.2 v2.31): solo se suben JPEG de
// hasta 1 MB, los errores dicen qué pasó y, en computadora, el formulario
// muestra la foto completa en una columna junto a los campos.
import 'dart:typed_data';

import 'package:eventaflex/core/escritorio.dart';
import 'package:eventaflex/core/plataforma.dart';
import 'package:eventaflex/core/tema/tema_app.dart';
import 'package:eventaflex/core/utilidades/foto_jpeg.dart';
import 'package:eventaflex/datos/repositorios/portafolio_repositorio.dart';
import 'package:eventaflex/datos/repositorios/portafolio_sincronizado.dart';
import 'package:eventaflex/datos/servicios/imagenes_privadas.dart';
import 'package:eventaflex/funciones/catalogo/pantallas/pantalla_trabajo.dart';
import 'package:eventaflex/logica/portafolio.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'apoyo/portafolio_falso.dart';
import 'catalogo_test.dart' show pulsar;
import 'sincronizacion_test.dart' show ImagenesFalsas, jpg, uid;

const _trabajo = TrabajoPortafolio(id: 't1', titulo: 'Boda en jardín', categoria: 'Bodas', fotoPath: 't1.jpg', orden: 0);

/// Portafolio cuyo guardado falla con el error indicado.
class _PortafolioQueFalla extends PortafolioFalso {
  _PortafolioQueFalla(this.error) : super([_trabajo]);
  final Object error;
  @override
  Future<void> actualizar(TrabajoPortafolio trabajo, {Uint8List? foto}) async => throw error;
}

Future<void> _abrir(WidgetTester tester, {required Size tamano, required bool web, PortafolioRepositorio? repo}) async {
  tester.view
    ..physicalSize = tamano
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      proveedorCapacidades.overrideWithValue(Capacidades(web: web, sincronizacion: true)),
      proveedorPortafolioRepositorio.overrideWithValue(repo ?? PortafolioFalso([_trabajo])),
    ],
    child: MaterialApp(
      theme: TemaEventa.claro,
      builder: web ? (context, child) => ModoWeb(child: child!) : null,
      home: const PantallaTrabajo(categorias: ['Bodas'], trabajo: _trabajo),
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  group('Fotos JPEG', () {
    test('reconoce un JPEG por su cabecera', () {
      expect(esJpeg(jpg(1)), isTrue);
      expect(esJpeg(pngPrueba), isFalse);
      expect(esJpeg(Uint8List(0)), isFalse);
    });

    test('en el teléfono (y en las pruebas) la conversión no cambia los bytes', () async {
      expect(await fotoComoJpeg(pngPrueba), pngPrueba);
    });

    test('un PNG o una foto de más de 1 MB no se envían al Worker', () async {
      final img = ImagenesFalsas();
      final repo = PortafolioSincronizado(uid: uid, firestore: FakeFirebaseFirestore(), imagenes: img);
      await expectLater(
        repo.agregar(foto: pngPrueba, titulo: 'A', categoria: 'B'),
        throwsA(isA<ErrorImagenPrivada>().having((e) => e.mensaje, 'mensaje', contains('JPG'))),
      );
      final pesada = Uint8List(maxBytesFotoPortafolio + 1)..setAll(0, [0xFF, 0xD8, 0xFF]);
      await expectLater(
        repo.agregar(foto: pesada, titulo: 'A', categoria: 'B'),
        throwsA(isA<ErrorImagenPrivada>().having((e) => e.mensaje, 'mensaje', contains('1 MB'))),
      );
      expect(img.guardadas, isEmpty);
    });
  });

  group('Formulario del trabajo', () {
    testWidgets('computadora: foto en su columna y campos a la derecha', (tester) async {
      await _abrir(tester, tamano: const Size(1600, 1000), web: true);
      final columna = find.byKey(const ValueKey('trabajo-columna-foto'));
      expect(columna, findsOneWidget);
      expect(tester.getSize(columna).width, Escritorio.anchoFotoTrabajo);
      final foto = tester.getRect(find.byKey(const ValueKey('elegir-foto-trabajo')));
      expect(foto.height, lessThan(400), reason: 'un recuadro equilibrado, no a todo el ancho');
      final titulo = tester.getRect(find.byKey(const ValueKey('titulo-trabajo')));
      expect(titulo.left, greaterThan(foto.right));
      expect(titulo.top, lessThan(foto.bottom));
      expect(tester.takeException(), isNull);
    });

    testWidgets('teléfono: la foto ocupa el ancho arriba, como siempre', (tester) async {
      await _abrir(tester, tamano: const Size(400, 900), web: false);
      expect(find.byKey(const ValueKey('trabajo-columna-foto')), findsNothing);
      final foto = tester.getRect(find.byKey(const ValueKey('elegir-foto-trabajo')));
      final titulo = tester.getRect(find.byKey(const ValueKey('titulo-trabajo')));
      expect(titulo.top, greaterThan(foto.bottom));
    });

    testWidgets('el error del servicio de imágenes se muestra tal cual', (tester) async {
      await _abrir(tester, tamano: const Size(1600, 1000), web: true,
          repo: _PortafolioQueFalla(const ErrorImagenPrivada('La foto es muy pesada (máximo 1 MB). Elige otra foto.')));
      await pulsar(tester, find.byKey(const ValueKey('guardar-trabajo')));
      expect(find.text('La foto es muy pesada (máximo 1 MB). Elige otra foto.'), findsOneWidget);
      expect(find.textContaining('este teléfono'), findsNothing);
    });

    testWidgets('con sincronización, un fallo de red no habla del teléfono', (tester) async {
      await _abrir(tester, tamano: const Size(1600, 1000), web: true, repo: _PortafolioQueFalla(Exception('red')));
      await pulsar(tester, find.byKey(const ValueKey('guardar-trabajo')));
      expect(find.text('No se pudo guardar el trabajo. Revisa tu conexión e inténtalo de nuevo.'), findsOneWidget);
    });
  });
}
