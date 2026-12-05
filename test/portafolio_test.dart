import 'dart:io';
import 'dart:typed_data';

import 'package:eventaflex/core/tema/tema_app.dart';
import 'package:eventaflex/datos/repositorios/catalogo_repositorio.dart';
import 'package:eventaflex/datos/repositorios/logo_repositorio.dart';
import 'package:eventaflex/datos/repositorios/perfil_repositorio.dart';
import 'package:eventaflex/datos/repositorios/portafolio_repositorio.dart';
import 'package:eventaflex/funciones/catalogo/pantallas/pantalla_catalogo.dart';
import 'package:eventaflex/logica/portafolio.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'apoyo/catalogo_falso.dart';
import 'apoyo/perfil_falso.dart';
import 'apoyo/portafolio_falso.dart';
import 'catalogo_test.dart' show pulsar;

List<String> ids(List<TrabajoPortafolio> l) => [for (final t in l) t.id];

void main() {
  group('Reglas del portafolio', () {
    final lista = [trabajo('a', 'A', 0), trabajo('b', 'B', 1), trabajo('c', 'C', 2), trabajo('d', 'D', 3)];

    test('mover al primer lugar destaca el trabajo y renumera', () {
      final r = PortafolioReglas.mover(lista, 2, 0);
      expect(ids(r), ['c', 'a', 'b', 'd']);
      expect([for (final t in r) t.orden], [0, 1, 2, 3]);
    });

    test('mover hacia abajo usa la posición final (onReorderItem)', () {
      expect(ids(PortafolioReglas.mover(lista, 0, 3)), ['b', 'c', 'd', 'a']);
      expect(ids(PortafolioReglas.mover(lista, 1, 2)), ['a', 'c', 'b', 'd']);
    });

    test('índices fuera de rango no rompen el orden', () {
      expect(ids(PortafolioReglas.mover(lista, 9, 0)), ['a', 'b', 'c', 'd']);
      expect(ids(PortafolioReglas.mover(lista, 0, 99)), ['b', 'c', 'd', 'a']);
    });

    test('ordenar por orden y luego por id; el nuevo va al final', () {
      final desordenada = [trabajo('z', 'Z', 1), trabajo('b', 'B', 0), trabajo('a', 'A', 1)];
      expect(ids(PortafolioReglas.ordenar(desordenada)), ['b', 'a', 'z']);
      expect(PortafolioReglas.siguienteOrden(desordenada), 2);
      expect(PortafolioReglas.siguienteOrden(const []), 0);
    });

    test('validaciones: título y categoría obligatorios y con límite', () {
      expect(PortafolioReglas.validarTitulo('  '), isNotNull);
      expect(PortafolioReglas.validarTitulo('Boda en jardín'), isNull);
      expect(PortafolioReglas.validarTitulo('x' * 61), 'Máximo 60 caracteres.');
      expect(PortafolioReglas.validarCategoria(''), isNotNull);
      expect(PortafolioReglas.validarCategoria('x' * 41), 'Máximo 40 caracteres.');
    });

    test('desdeMapa tolera datos dañados y fechas inválidas', () {
      expect(TrabajoPortafolio.desdeMapa('texto'), isNull);
      expect(TrabajoPortafolio.desdeMapa({'id': 'a'}), isNull);
      final t = TrabajoPortafolio.desdeMapa(
        {'id': 'a', 'titulo': 'T', 'categoria': 'C', 'fotoPath': 'a.jpg', 'orden': 'x', 'fechaClave': '15/03/2026'},
      )!;
      expect((t.orden, t.fechaClave), (0, ''));
      final ida = trabajo('b', 'B', 4, fecha: '2026-03-15');
      final vuelta = TrabajoPortafolio.desdeMapa(ida.aMapa())!;
      expect((vuelta.id, vuelta.orden, vuelta.fechaClave, vuelta.fotoPath), ('b', 4, '2026-03-15', 'b.jpg'));
    });
  });

  group('Portafolio guardado en el teléfono', () {
    late Directory base;
    setUp(() => base = Directory.systemTemp.createTempSync('portafolio_'));
    tearDown(() => base.deleteSync(recursive: true));

    PortafolioLocal repo(String? uid) => PortafolioLocal(uid: () => uid, carpetaBase: () async => base);

    test('agrega, reordena y conserva el orden al volver a abrir', () async {
      final r = repo('uidA');
      await r.agregar(foto: Uint8List.fromList([1, 2, 3]), titulo: ' Boda ', categoria: 'Bodas', fechaClave: '2026-03-15');
      await r.agregar(foto: Uint8List.fromList([4]), titulo: 'XV años', categoria: 'Quinceañeras');
      await r.agregar(foto: Uint8List.fromList([5]), titulo: 'Bautizo', categoria: 'Infantil');
      final antes = await r.observar().first;
      expect([for (final t in antes) t.titulo], ['Boda', 'XV años', 'Bautizo']);

      await r.reordenar(PortafolioReglas.mover(antes, 2, 0));
      final otra = await repo('uidA').observar().first;
      expect([for (final t in otra) t.titulo], ['Bautizo', 'Boda', 'XV años']);
      expect([for (final t in otra) t.orden], [0, 1, 2]);
      expect(otra[1].fechaClave, '2026-03-15');
      expect(await r.foto(otra[1]), [1, 2, 3]);
    });

    test('editar con foto nueva reemplaza el archivo; eliminar lo borra', () async {
      final r = repo('uidA');
      await r.agregar(foto: Uint8List.fromList([1]), titulo: 'Boda', categoria: 'Bodas');
      final t = (await r.observar().first).single;
      await r.actualizar(t.copiar(titulo: 'Boda civil'), foto: Uint8List.fromList([9, 9]));
      final editado = (await r.observar().first).single;
      expect(editado.titulo, 'Boda civil');
      expect(editado.fotoPath, isNot(t.fotoPath));
      expect(await r.foto(editado), [9, 9]);
      expect(File('${base.path}/portafolio/uidA/${t.fotoPath}').existsSync(), isFalse);

      await r.eliminar(editado.id);
      expect(await r.observar().first, isEmpty);
      expect(File('${base.path}/portafolio/uidA/${editado.fotoPath}').existsSync(), isFalse);
    });

    test('cada cuenta ve solo su portafolio y sin sesión falla', () async {
      await repo('uidA').agregar(foto: Uint8List.fromList([1]), titulo: 'Boda', categoria: 'Bodas');
      expect(await repo('uidB').observar().first, isEmpty);
      await expectLater(repo(null).observar().first, throwsA(anything));
      await expectLater(repo('../uidA').observar().first, throwsA(anything));
    });

    test('un índice dañado no cierra la app', () async {
      Directory('${base.path}/portafolio/uidA').createSync(recursive: true);
      File('${base.path}/portafolio/uidA/indice.json').writeAsStringSync('{no es json');
      expect(await repo('uidA').observar().first, isEmpty);
    });
  });

  group('Pestaña Portafolio del Catálogo', () {
    late PortafolioFalso portafolio;

    Future<void> abrir(WidgetTester tester, List<TrabajoPortafolio> trabajos) async {
      portafolio = PortafolioFalso(trabajos);
      tester.view.physicalSize = const Size(1080, 2400);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(ProviderScope(
        overrides: [
          proveedorPerfilRepositorio.overrideWithValue(PerfilFalso(negocio: negocioPrueba())),
          proveedorCatalogoRepositorio.overrideWithValue(CatalogoFalso()),
          proveedorLogoRepositorio.overrideWithValue(LogoFalso()),
          proveedorPortafolioRepositorio.overrideWithValue(portafolio),
        ],
        child: MaterialApp(theme: TemaEventa.claro, home: Scaffold(body: PantallaCatalogo(alAbrirPerfil: () {}))),
      ));
      await tester.pumpAndSettle();
      await pulsar(tester, find.byKey(const ValueKey('pestana-portafolio')));
    }

    testWidgets('dos pestañas; el portafolio vacío invita a agregar', (tester) async {
      await abrir(tester, const []);
      expect(find.text('Productos /\nServicios'), findsOneWidget);
      expect(find.textContaining('Tu vitrina de trabajos'), findsOneWidget);
      expect(find.byKey(const ValueKey('nuevo-trabajo')), findsOneWidget);
    });

    testWidgets('agregar exige foto y título; no pide precio', (tester) async {
      await abrir(tester, const []);
      await pulsar(tester, find.byKey(const ValueKey('nuevo-trabajo')));
      expect(find.textContaining('Precio'), findsNothing);
      await pulsar(tester, find.byKey(const ValueKey('guardar-trabajo')));
      expect(find.text('Escribe un título breve.'), findsOneWidget);
      await tester.enterText(find.byKey(const ValueKey('titulo-trabajo')), 'Boda en jardín');
      await pulsar(tester, find.text('Tortas'));
      await pulsar(tester, find.byKey(const ValueKey('guardar-trabajo')));
      expect(find.text('Elige la foto del trabajo.'), findsOneWidget);
      expect(portafolio.trabajos, isEmpty);
    });

    testWidgets('arrastrar el asa reordena y guarda el nuevo orden', (tester) async {
      await abrir(tester, [trabajo('a', 'Boda', 0), trabajo('b', 'XV años', 1), trabajo('c', 'Bautizo', 2)]);
      expect(find.text('Boda'), findsOneWidget);
      final asa = find.descendant(of: find.byKey(const ValueKey('trabajo-c')), matching: find.byIcon(Icons.drag_indicator));
      final alto = tester.getSize(find.byKey(const ValueKey('trabajo-a'))).height;
      final gesto = await tester.startGesture(tester.getCenter(asa));
      await tester.pump(const Duration(milliseconds: 100));
      for (var i = 0; i < 10; i++) {
        await gesto.moveBy(Offset(0, -alto * 0.3));
        await tester.pump(const Duration(milliseconds: 50));
      }
      await gesto.up();
      await tester.pumpAndSettle();
      expect(portafolio.ordenes.single, ['c', 'a', 'b']);
      final y = [for (final id in ['c', 'a', 'b']) tester.getTopLeft(find.byKey(ValueKey('trabajo-$id'))).dy];
      expect(y[0] < y[1] && y[1] < y[2], isTrue, reason: 'el primero queda destacado arriba');
    });
  });
}
