// Nombre de plantilla de la Maqueta (DERCAS 22.1 v2.31): de 1 a 40 caracteres,
// igual que las reglas de Firestore, para que la sincronización no falle.
import 'dart:io';

import 'package:eventaflex/core/tema/tema_app.dart';
import 'package:eventaflex/datos/servicios/maqueta_local.dart';
import 'package:eventaflex/datos/servicios/maqueta_sincronizada.dart';
import 'package:eventaflex/datos/servicios/migracion_sincronizacion.dart';
import 'package:eventaflex/funciones/maqueta/maqueta_controlador.dart';
import 'package:eventaflex/funciones/maqueta/widgets/dialogos_maqueta.dart';
import 'package:eventaflex/logica/maqueta/plantilla_maqueta.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'sincronizacion_test.dart' show ImagenesFalsas, MarcasFalsas, uid;

PlantillaMaqueta _plantilla(String nombre) =>
    PlantillaMaqueta(nombre: nombre, presupuestoCentavos: 0, envioCentavos: 0, colocaciones: const []);

Future<void> _abrirDialogo(WidgetTester tester, {required bool sincronizada}) async {
  await tester.pumpWidget(MaterialApp(
    theme: TemaEventa.claro,
    home: Scaffold(body: DialogoGuardar(controlador: MaquetaControlador(), sincronizada: sincronizada)),
  ));
}

void main() {
  group('nombrePlantillaValido', () {
    test('deja igual un nombre corto y quita espacios', () {
      expect(nombrePlantillaValido('  Boda en jardín  '), 'Boda en jardín');
    });
    test('recorta a 40 caracteres', () {
      final largo = 'Decoración de quince años con arco de globos dorados';
      final r = nombrePlantillaValido(largo);
      expect(r.runes.length, lessThanOrEqualTo(maxNombrePlantilla));
      expect(largo.startsWith(r), isTrue);
    });
    test('cuenta los emojis como lo hacen las reglas', () {
      final r = nombrePlantillaValido('🎈' * 45);
      expect(r.runes.length, maxNombrePlantilla);
    });
    test('un nombre vacío no bloquea el guardado', () {
      expect(nombrePlantillaValido('   '), 'Plantilla');
    });
  });

  test('Firestore recibe el nombre recortado', () async {
    final db = FakeFirebaseFirestore();
    final nube = MaquetaSincronizada(uid: uid, firestore: db, imagenes: ImagenesFalsas());
    await nube.guardarPlantillas([_plantilla('x' * 60)]);
    final doc = (await db.collection('Negocios/$uid/Maqueta').get()).docs.single.data();
    expect((doc['nombre'] as String).length, maxNombrePlantilla);
  });

  test('migración: una plantilla local de nombre largo sube recortada y no se duplica', () async {
    final carpeta = await Directory.systemTemp.createTemp('nombre_plantilla_');
    addTearDown(() => carpeta.delete(recursive: true));
    final local = MaquetaLocal(carpeta);
    final largo = 'Boda campestre con mesa imperial y arco de flores naturales';
    await local.guardarPlantillas([_plantilla(largo), _plantilla('XV')]);
    final db = FakeFirebaseFirestore();
    final nube = MaquetaSincronizada(uid: uid, firestore: db, imagenes: ImagenesFalsas(), fondos: local);

    expect(await MigracionSincronizacion(uid: uid, marcas: MarcasFalsas()).maqueta(local, nube), (subidos: 2, omitidos: 0));
    final nombres = (await nube.cargarPlantillas()).map((p) => p.nombre).toList();
    expect(nombres, containsAll([nombrePlantillaValido(largo), 'XV']));
    expect(nombres.every((n) => n.runes.length <= maxNombrePlantilla), isTrue);
    expect((await local.cargarPlantillas()).first.nombre, largo, reason: 'la copia local no cambia');

    // Otro teléfono sin la marca: no vuelve a copiarla.
    await MigracionSincronizacion(uid: uid, marcas: MarcasFalsas()).maqueta(local, nube);
    expect(await nube.cargarPlantillas(), hasLength(2));
  });

  testWidgets('diálogo: el campo admite hasta 40 caracteres', (tester) async {
    await _abrirDialogo(tester, sincronizada: false);
    await tester.enterText(find.byKey(const ValueKey('maqueta-nombre-plantilla')), 'a' * 55);
    await tester.pump();
    final campo = tester.widget<TextField>(find.byKey(const ValueKey('maqueta-nombre-plantilla')));
    expect(campo.controller!.text.length, maxNombrePlantilla);
    expect(find.text('$maxNombrePlantilla/$maxNombrePlantilla'), findsOneWidget);
  });

  testWidgets('diálogo: el texto dice dónde se guarda', (tester) async {
    await _abrirDialogo(tester, sincronizada: false);
    expect(find.textContaining('solo en este teléfono'), findsOneWidget);
    await _abrirDialogo(tester, sincronizada: true);
    expect(find.textContaining('solo en este teléfono'), findsNothing);
    expect(find.textContaining('en el teléfono y en la computadora'), findsOneWidget);
  });
}
