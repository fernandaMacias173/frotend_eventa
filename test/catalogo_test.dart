import 'package:eventaflex/core/tema/tema_app.dart';
import 'package:eventaflex/datos/modelos/item_inventario.dart';
import 'package:eventaflex/datos/repositorios/catalogo_repositorio.dart';
import 'package:eventaflex/datos/repositorios/logo_repositorio.dart';
import 'package:eventaflex/datos/repositorios/perfil_repositorio.dart';
import 'package:eventaflex/funciones/catalogo/pantallas/pantalla_catalogo.dart';
import 'package:eventaflex/funciones/catalogo/pantallas/pantalla_item.dart';
import 'package:eventaflex/logica/catalogo.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'apoyo/catalogo_falso.dart';
import 'apoyo/perfil_falso.dart';

ItemInventario item(
  String id,
  String nombre,
  String categoria, {
  int precio = 2550,
  String control = 'ninguno',
  int? stock,
}) => ItemInventario(
  id: id,
  nombre: nombre,
  categoria: categoria,
  precioCentavos: precio,
  control: control,
  stockTotal: stock,
);

Widget marco(CatalogoFalso catalogo, {List<String>? categorias}) {
  final perfil = PerfilFalso(
    negocio: negocioPrueba(categorias: categorias ?? const ['Tortas']),
  );
  return ProviderScope(
    overrides: [
      proveedorPerfilRepositorio.overrideWithValue(perfil),
      proveedorCatalogoRepositorio.overrideWithValue(catalogo),
      proveedorLogoRepositorio.overrideWithValue(LogoFalso()),
    ],
    child: MaterialApp(
      theme: TemaEventa.claro,
      home: Scaffold(body: PantallaCatalogo(alAbrirPerfil: () {})),
    ),
  );
}

Future<void> pulsar(WidgetTester tester, Finder f) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

void main() {
  group('Lógica del catálogo', () {
    test('filtrar por categoría y ordenar por nombre', () {
      final items = [
        item('1', 'mesa redonda', 'Mesas'),
        item('2', 'Silla Tiffany', 'Sillas'),
        item('3', 'Mesa cuadrada', 'Mesas'),
      ];
      List<String> nombres(String? c) => Catalogo.filtrar<ItemInventario>(
        items,
        categoria: c,
        categoriaDe: (i) => i.categoria,
        nombreDe: (i) => i.nombre,
      ).map((i) => i.nombre).toList();
      expect(nombres(null), ['Mesa cuadrada', 'mesa redonda', 'Silla Tiffany']);
      expect(nombres('Mesas'), ['Mesa cuadrada', 'mesa redonda']);
      expect(nombres('Combos'), isEmpty);
    });

    test('iniciales del negocio para el encabezado sin logo', () {
      expect(iniciales('Dulce Tentación'), 'DT');
      expect(iniciales('  eventos   chone  express '), 'EC');
      expect(iniciales('Ñaño'), 'Ñ');
      expect(iniciales(''), '?');
    });

    test('validaciones y stock solo con control stock', () {
      expect(Catalogo.validarNombre(' '), isNotNull);
      expect(Catalogo.validarNombre('Silla'), isNull);
      expect(Catalogo.validarDescripcion('a' * 301), isNotNull);
      expect(Catalogo.validarStock('-1'), isNotNull);
      expect(Catalogo.validarStock('1,5'), isNotNull);
      expect(Catalogo.validarStock('120'), isNull);
      expect(
        item('1', 'Silla', 'Sillas', control: 'stock', stock: 50)
            .camposEditables()['stockTotal'],
        50,
      );
      expect(
        item('1', 'Animación', 'Combos').camposEditables().containsKey('stockTotal'),
        isFalse,
      );
      expect(Catalogo.capacidad('stock', 50), 'Stock: 50 u.');
      expect(Catalogo.capacidad('ninguno', null), 'Sin límite');
    });
  });

  group('Pantalla del catálogo', () {
    testWidgets('encabezado con iniciales, chips y filtro', (tester) async {
      final catalogo = CatalogoFalso([
        item('1', 'Torta de chocolate', 'Tortas', precio: 123456),
        item('2', 'Mini empanadas', 'Bocaditos'),
      ]);
      await tester.pumpWidget(
        marco(catalogo, categorias: ['Tortas', 'Bocaditos']),
      );
      await tester.pumpAndSettle();
      expect(find.text('Negocio de prueba'), findsOneWidget);
      expect(find.text('ND'), findsOneWidget);
      expect(find.text(r'$1.234,56 c/u'), findsOneWidget);
      expect(find.text('Torta de chocolate'), findsOneWidget);
      expect(find.text('Mini empanadas'), findsOneWidget);
      await pulsar(tester, find.byKey(const ValueKey('filtro-Bocaditos')));
      expect(find.text('Torta de chocolate'), findsNothing);
      expect(find.text('Mini empanadas'), findsOneWidget);
      await pulsar(tester, find.byKey(const ValueKey('filtro-todas')));
      expect(find.text('Torta de chocolate'), findsOneWidget);
    });

    testWidgets('sin categorías pide ir al perfil y oculta "Nuevo"', (tester) async {
      await tester.pumpWidget(marco(CatalogoFalso(), categorias: []));
      await tester.pumpAndSettle();
      expect(find.text('Ir al perfil'), findsOneWidget);
      expect(find.byKey(const ValueKey('nuevo-item')), findsNothing);
    });

    testWidgets('crear, desactivar y eliminar con confirmación', (tester) async {
      final catalogo = CatalogoFalso();
      await tester.pumpWidget(marco(catalogo, categorias: ['Sillas', 'Mesas']));
      await tester.pumpAndSettle();
      expect(find.textContaining('Aún no tienes artículos'), findsOneWidget);

      await pulsar(tester, find.byKey(const ValueKey('nuevo-item')));
      await pulsar(tester, find.byKey(const ValueKey('guardar-item')));
      expect(find.text('Escribe el nombre del artículo o servicio.'), findsOneWidget);
      expect(find.text('Elige una categoría.'), findsOneWidget);

      await tester.enterText(find.byKey(const ValueKey('item-nombre')), 'Silla Tiffany');
      await tester.enterText(find.byKey(const ValueKey('item-precio')), '1.234,5');
      await pulsar(tester, find.byKey(const ValueKey('item-categoria')));
      await tester.tap(find.text('Sillas').last);
      await tester.pumpAndSettle();
      await pulsar(tester, find.byKey(const ValueKey('item-control')));
      await tester.tap(find.text('Stock físico (unidades)').last);
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('item-stock')), '80');
      await pulsar(tester, find.byKey(const ValueKey('guardar-item')));

      expect(catalogo.items.single.precioCentavos, 123450);
      expect(catalogo.items.single.stockTotal, 80);
      expect(catalogo.items.single.control, 'stock');
      expect(find.text('Artículo creado.'), findsOneWidget);
      expect(find.text('Silla Tiffany'), findsOneWidget);
      expect(find.text('Stock: 80 u.'), findsOneWidget);

      await pulsar(tester, find.byType(Switch));
      expect(catalogo.items.single.activo, isFalse);
      expect(find.text('Inactivo'), findsOneWidget);

      await pulsar(tester, find.byTooltip('Eliminar Silla Tiffany'));
      await pulsar(tester, find.text('Cancelar'));
      expect(catalogo.items, hasLength(1));
      await pulsar(tester, find.byTooltip('Eliminar Silla Tiffany'));
      await pulsar(tester, find.widgetWithText(TextButton, 'Eliminar'));
      expect(catalogo.items, isEmpty);
      expect(find.text('Artículo eliminado.'), findsOneWidget);
    });

    testWidgets('editar conserva el id y cambia el precio', (tester) async {
      final catalogo = CatalogoFalso([item('a1', 'Mesa', 'Mesas', precio: 1000)]);
      await tester.pumpWidget(marco(catalogo, categorias: ['Mesas']));
      await tester.pumpAndSettle();
      await pulsar(tester, find.byTooltip('Editar Mesa'));
      expect(find.text('Editar artículo'), findsOneWidget);
      await tester.enterText(find.byKey(const ValueKey('item-precio')), '15,75');
      await pulsar(tester, find.byKey(const ValueKey('guardar-item')));
      expect(catalogo.items.single.id, 'a1');
      expect(catalogo.items.single.precioCentavos, 1575);
      expect(find.text(r'$15,75 c/u'), findsOneWidget);
    });
  });

  testWidgets('modalidades de cobro según el rubro del negocio', (tester) async {
    Future<void> abrir(String rubro) async {
      await tester.pumpWidget(ProviderScope(
        child: MaterialApp(
          theme: TemaEventa.claro,
          home: PantallaItem(key: ValueKey(rubro), categorias: const ['Tortas'], rubro: rubro),
        ),
      ));
      await tester.pumpAndSettle();
    }

    // Consumo: precio fijo, sin día ni hora.
    await abrir('Repostería y Postres');
    expect(find.byKey(const ValueKey('regla-unidad')), findsOneWidget);
    expect(find.text('Por unidad / porción'), findsOneWidget);
    expect(find.byKey(const ValueKey('regla-dia')), findsNothing);
    expect(find.byKey(const ValueKey('regla-hora')), findsNothing);

    // Decoración (v2.18): paquete temático o por evento / unidad, sin días.
    await abrir('Decoración');
    expect(find.text('Paquete temático'), findsOneWidget);
    expect(find.text('Por evento / unidad'), findsOneWidget);
    expect(find.byKey(const ValueKey('regla-dia')), findsNothing);

    // Mobiliario: por evento, por día / noche o por horas.
    await abrir('Eventos y Alquiler de Mobiliario');
    expect(find.text('Por día / noche'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('regla-dia')));
    await tester.tap(find.byKey(const ValueKey('regla-dia')));
    await tester.pumpAndSettle();
    expect(tester.widget<ChoiceChip>(find.byKey(const ValueKey('regla-dia'))).selected, isTrue);
    expect(find.byKey(const ValueKey('regla-hora')), findsOneWidget);
  });

  testWidgets('la tarjeta muestra la insignia de precio con su modalidad', (tester) async {
    final catalogo = CatalogoFalso([
      const ItemInventario(id: 'c', nombre: 'Carpa', categoria: 'Tortas', precioCentavos: 1500, reglaCobro: 'dia'),
      const ItemInventario(id: 's', nombre: 'Sonido', categoria: 'Tortas', precioCentavos: 2500, reglaCobro: 'hora'),
      const ItemInventario(id: 'b', nombre: 'Bocadillo', categoria: 'Tortas', precioCentavos: 150),
    ]);
    // Pestañas, categorías circulares (v2.18) y botón del flyer ocupan alto:
    // pantalla de teléfono alto.
    tester.view.physicalSize = const Size(1080, 3000);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(marco(catalogo));
    await tester.pumpAndSettle();
    expect(find.text('\$15,00 / día'), findsOneWidget);
    expect(find.text('\$25,00 / hora'), findsOneWidget);
    expect(find.text('\$1,50 c/u'), findsOneWidget);
  });
}