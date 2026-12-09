import 'package:eventaflex/core/tema/tema_app.dart';
import 'package:eventaflex/datos/modelos/item_inventario.dart';
import 'package:eventaflex/datos/repositorios/catalogo_repositorio.dart';
import 'package:eventaflex/datos/repositorios/logo_repositorio.dart';
import 'package:eventaflex/datos/repositorios/perfil_repositorio.dart';
import 'package:eventaflex/datos/repositorios/portafolio_repositorio.dart';
import 'package:eventaflex/funciones/catalogo/pantallas/pantalla_catalogo.dart';
import 'package:eventaflex/funciones/cotizador/proforma_pdf.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'apoyo/catalogo_falso.dart';
import 'apoyo/eventos_falso.dart';
import 'apoyo/perfil_falso.dart';
import 'apoyo/portafolio_falso.dart';
import 'catalogo_test.dart' show pulsar;

void main() {
  late SalidaPdfFalsa salida;
  // Apariencia (temporada) se lee del teléfono: preferencias en memoria.
  setUp(() => SharedPreferences.setMockInitialValues({}));

  const items = [
    ItemInventario(id: 'a', nombre: 'Torta tres leches', categoria: 'Tortas', precioCentavos: 2500),
    ItemInventario(id: 'b', nombre: 'Cupcakes', categoria: 'Tortas', precioCentavos: 150),
    ItemInventario(id: 'c', nombre: 'Torta vieja', categoria: 'Tortas', precioCentavos: 900, activo: false),
  ];

  Future<void> abrir(WidgetTester tester, List<ItemInventario> lista, {PortafolioFalso? portafolio}) async {
    salida = SalidaPdfFalsa();
    tester.view.physicalSize = const Size(1080, 2400);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        proveedorPerfilRepositorio.overrideWithValue(PerfilFalso(negocio: negocioPrueba())),
        proveedorCatalogoRepositorio.overrideWithValue(CatalogoFalso(lista)),
        proveedorLogoRepositorio.overrideWithValue(LogoFalso()),
        proveedorSalidaPdf.overrideWithValue(salida),
        proveedorPortafolioRepositorio.overrideWithValue(portafolio ?? PortafolioFalso()),
      ],
      child: MaterialApp(theme: TemaEventa.claro, home: Scaffold(body: PantallaCatalogo(alAbrirPerfil: () {}))),
    ));
    await tester.pumpAndSettle();
  }

  /// El PDF se genera de verdad (fuentes y motor PDF), fuera del reloj falso.
  Future<void> generarCon(WidgetTester tester, String boton) async {
    await tester.ensureVisible(find.byKey(ValueKey(boton)));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.byKey(ValueKey(boton)));
      for (var i = 0; i < 40 && salida.generados.isEmpty && find.text('Vista previa').evaluate().length < 2; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
        await tester.pump();
      }
    });
    await tester.pumpAndSettle();
  }

  testWidgets('sin productos activos no aparece el botón', (tester) async {
    await abrir(tester, const [ItemInventario(id: 'x', nombre: 'X', categoria: 'Tortas', precioCentavos: 1, activo: false)]);
    expect(find.byKey(const ValueKey('generar-catalogo-pdf')), findsNothing);
  });

  testWidgets('todo el catálogo activo: precios por defecto y se comparte un PDF', (tester) async {
    await abrir(tester, items);
    await pulsar(tester, find.byKey(const ValueKey('generar-catalogo-pdf')));
    expect(find.text('Incluye tus 2 productos activos.'), findsOneWidget);
    expect(tester.widget<SwitchListTile>(find.byKey(const ValueKey('mostrar-precios'))).value, isTrue);
    await generarCon(tester, 'compartir-catalogo');
    final (nombre, bytes, compartido) = salida.generados.single;
    expect((nombre, compartido), ('catalogo_negocio_de_prueba.pdf', true));
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
  });

  testWidgets('selección personalizada: sin marcar nada no se genera y se avisa', (tester) async {
    await abrir(tester, items);
    await pulsar(tester, find.byKey(const ValueKey('generar-catalogo-pdf')));
    await pulsar(tester, find.byKey(const ValueKey('alcance-seleccion')));
    expect(find.byKey(const ValueKey('marcar-c')), findsNothing, reason: 'los inactivos no se ofrecen');
    await pulsar(tester, find.byKey(const ValueKey('compartir-catalogo')));
    expect(find.text('Marca al menos un producto para crear el catálogo.'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    await pulsar(tester, find.byKey(const ValueKey('marcar-b')));
    expect(tester.widget<CheckboxListTile>(find.byKey(const ValueKey('marcar-b'))).value, isTrue);
    await tester.drag(find.byType(ListView).last, const Offset(0, 800));
    await tester.pumpAndSettle();
    expect(find.text('1 de 2 productos marcados.'), findsOneWidget);
    await pulsar(tester, find.byKey(const ValueKey('mostrar-precios')));
    await tester.enterText(find.byKey(const ValueKey('titulo-portada')), 'Propuesta para Boda');
    await pulsar(tester, find.byKey(const ValueKey('plantilla-galaNocturna')));
    await generarCon(tester, 'ver-vista-previa');
    expect(find.textContaining('Vista previa ('), findsOneWidget);
    await pulsar(tester, find.byKey(const ValueKey('compartir-desde-vista')));
    expect(salida.generados.single.$3, isTrue);
  });

  testWidgets('con portafolio: interruptor para incluir trabajos (apagado por defecto)', (tester) async {
    await abrir(tester, items, portafolio: PortafolioFalso([trabajo('t1', 'Boda en jardín', 0)]));
    await pulsar(tester, find.byKey(const ValueKey('generar-catalogo-pdf')));
    final interruptor = find.byKey(const ValueKey('incluir-portafolio'));
    expect(tester.widget<SwitchListTile>(interruptor).value, isFalse);
    await pulsar(tester, interruptor);
    expect(tester.widget<SwitchListTile>(interruptor).value, isTrue);
    await pulsar(tester, find.byKey(const ValueKey('plantilla-temporadaFestividades')));
    await generarCon(tester, 'compartir-catalogo');
    expect(String.fromCharCodes(salida.generados.single.$2.take(5)), '%PDF-');
  });

  testWidgets('sin trabajos no aparece el interruptor', (tester) async {
    await abrir(tester, items);
    await pulsar(tester, find.byKey(const ValueKey('generar-catalogo-pdf')));
    expect(find.byKey(const ValueKey('incluir-portafolio')), findsNothing);
  });
}
