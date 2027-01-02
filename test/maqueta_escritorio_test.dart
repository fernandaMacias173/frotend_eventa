// Maqueta visual en computadora (DERCAS 5.1 y 12.7, etapa 6): en la App Web
// con 1024 px o más, el lienzo 4:3 va a la izquierda y los artículos en una
// columna fija a la derecha. La ventana angosta y el teléfono no cambian; el
// texto de ayuda en la web habla del mouse.
import 'dart:typed_data';

import 'package:eventaflex/core/escritorio.dart';
import 'package:eventaflex/core/plataforma.dart';
import 'package:eventaflex/core/tema/tema_app.dart';
import 'package:eventaflex/datos/modelos/item_inventario.dart';
import 'package:eventaflex/datos/repositorios/catalogo_repositorio.dart';
import 'package:eventaflex/datos/repositorios/clientes_repositorio.dart';
import 'package:eventaflex/datos/repositorios/eventos_repositorio.dart';
import 'package:eventaflex/datos/repositorios/gastos_repositorio.dart';
import 'package:eventaflex/datos/repositorios/perfil_repositorio.dart';
import 'package:eventaflex/datos/repositorios/recordatorios_repositorio.dart';
import 'package:eventaflex/datos/servicios/maqueta_local.dart';
import 'package:eventaflex/datos/servicios/notificaciones_servicio.dart';
import 'package:eventaflex/funciones/cotizador/proforma_pdf.dart';
import 'package:eventaflex/funciones/dashboard/pantallas/pantalla_principal.dart';
import 'package:eventaflex/funciones/maqueta/widgets/lienzo.dart';
import 'package:eventaflex/funciones/maqueta/widgets/panel_articulos.dart';
import 'package:eventaflex/logica/maqueta/pieza_maqueta.dart';
import 'package:eventaflex/logica/maqueta/plantilla_maqueta.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'apoyo/catalogo_falso.dart';
import 'apoyo/clientes_falso.dart';
import 'apoyo/eventos_falso.dart';
import 'apoyo/gastos_falso.dart';
import 'apoyo/perfil_falso.dart';
import 'apoyo/recordatorios_falso.dart';
import 'modulo4_test.dart' show pulsar;

/// Almacén vacío en memoria: la prueba no usa disco ni red.
class _AlmacenVacio implements AlmacenMaqueta {
  var _plantillas = <PlantillaMaqueta>[];
  @override
  Future<Map<String, RecorteArticulo>> cargarRecortes() async => {};
  @override
  Future<RecorteArticulo> guardarRecorte(String inventarioId, Uint8List png, double proporcion) => throw UnimplementedError();
  @override
  Future<void> quitarRecorte(String inventarioId) async {}
  @override
  Future<List<String>> cargarFondos() async => [];
  @override
  Future<String> guardarFondo(Uint8List foto) => throw UnimplementedError();
  @override
  String rutaPieza(PiezaMaqueta p) => p.archivo;
  @override
  Future<List<PiezaMaqueta>> cargarPiezas() async => [];
  @override
  Future<PiezaMaqueta> crearPieza({
    required String? inventarioId,
    String categoria = '',
    int? tope,
    required String nombre,
    required int precioCentavos,
    required Uint8List png,
    required double proporcion,
  }) =>
      throw UnimplementedError();
  @override
  Future<void> actualizarPieza(PiezaMaqueta pieza) async {}
  @override
  Future<void> quitarPieza(PiezaMaqueta pieza) async {}
  @override
  Future<List<PlantillaMaqueta>> cargarPlantillas() async => _plantillas;
  @override
  Future<void> guardarPlantillas(List<PlantillaMaqueta> plantillas) async => _plantillas = List.of(plantillas);
}

const _silla = ItemInventario(id: 'silla', nombre: 'Silla Tiffany', categoria: 'Mobiliario', precioCentavos: 200, control: 'stock', stockTotal: 4);
const _torta = ItemInventario(id: 'torta', nombre: 'Torta de chocolate', categoria: 'Tortas', precioCentavos: 2500, control: 'produccion');

Future<void> abrirMaqueta(WidgetTester tester, {required Size tamano, required bool web, double letra = 1}) async {
  SharedPreferences.setMockInitialValues({});
  tester.view
    ..physicalSize = tamano
    ..devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = letra;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  addTearDown(tester.view.reset);
  final clientes = ClientesFalso();
  await tester.pumpWidget(ProviderScope(
    overrides: [
      proveedorCapacidades.overrideWithValue(Capacidades(web: web, sincronizacion: web)),
      proveedorPerfilRepositorio.overrideWithValue(PerfilFalso(negocio: negocioPrueba(categorias: const ['Tortas', 'Mobiliario'], rubro: 'Decoración'))),
      proveedorCatalogoRepositorio.overrideWithValue(CatalogoFalso([_torta, _silla])),
      proveedorClientesRepositorio.overrideWithValue(clientes),
      proveedorEventosRepositorio.overrideWithValue(EventosFalso(null, clientes)),
      proveedorGastosRepositorio.overrideWithValue(GastosFalso()),
      proveedorRecordatoriosRepositorio.overrideWithValue(RecordatoriosFalso()),
      proveedorSalidaPdf.overrideWithValue(SalidaPdfFalsa()),
      if (!web) proveedorServicioNotificaciones.overrideWithValue(NotificacionesFalsas()),
      proveedorAbrirAlmacenMaqueta.overrideWithValue((_) async => _AlmacenVacio()),
    ],
    child: MaterialApp(
      theme: TemaEventa.claro,
      builder: web ? (context, child) => ModoWeb(child: child!) : null,
      home: const PantallaPrincipal(),
    ),
  ));
  await tester.pumpAndSettle();
  final escritorio = web && tamano.width >= Escritorio.anchoMinimo;
  await pulsar(tester, find.byKey(ValueKey(escritorio ? 'lateral-2' : 'destino-2')));
  await pulsar(tester, find.byKey(const ValueKey('cotizacion-maqueta')));
  expect(find.text('Maqueta visual'), findsOneWidget);
}

String _ayuda(WidgetTester tester) => tester
    .widgetList<Text>(find.descendant(of: find.byType(Lienzo), matching: find.byType(Text)))
    .map((t) => t.data ?? '')
    .firstWhere((t) => t.contains('artículo'), orElse: () => '');

void main() {
  testWidgets('computadora: lienzo 4:3 a la izquierda y artículos en columna a la derecha', (tester) async {
    await abrirMaqueta(tester, tamano: const Size(1600, 1000), web: true);

    final lienzo = tester.getRect(find.byType(Lienzo));
    final panel = tester.getRect(find.byType(PanelArticulos));
    expect(lienzo.width / lienzo.height, closeTo(4 / 3, 0.01), reason: 'proporción cómoda, no una franja');
    expect(lienzo.height, greaterThan(500), reason: 'aprovecha el alto disponible');
    expect(panel.width, Escritorio.anchoPanelMaqueta);
    expect(panel.left, greaterThan(lienzo.right), reason: 'panel a la derecha del lienzo');
    expect(panel.height, greaterThan(600), reason: 'columna de alto completo');
    expect(find.byType(GridView), findsOneWidget, reason: 'artículos con scroll vertical');

    // Las tres acciones, una debajo de otra y a lo ancho de la columna.
    final guardar = tester.getRect(find.byKey(const ValueKey('maqueta-guardar')));
    final exportar = tester.getRect(find.byKey(const ValueKey('maqueta-exportar')));
    final cotizar = tester.getRect(find.byKey(const ValueKey('maqueta-cotizar')));
    expect(guardar.bottom, lessThanOrEqualTo(exportar.top));
    expect(exportar.bottom, lessThanOrEqualTo(cotizar.top));
    expect(cotizar.width, greaterThan(300));

    // Ayuda pensada para el mouse, sin "dos dedos".
    expect(_ayuda(tester), contains('mouse'));
    expect(_ayuda(tester), contains('de la derecha'));
    expect(_ayuda(tester), isNot(contains('dedo')));

    // Colocar un artículo sigue funcionando y la ayuda desaparece.
    await pulsar(tester, find.byKey(const ValueKey('maqueta-articulo-silla')));
    expect(find.byKey(const ValueKey('elemento-1')), findsOneWidget);
    expect(tester.takeException(), isNull);

    // "Mis plantillas" usa todo el ancho, sin la columna de artículos.
    await pulsar(tester, find.byKey(const ValueKey('maqueta-modo-plantillas')));
    expect(find.byType(PanelArticulos), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('computadora con texto grande (x2): sin desbordes', (tester) async {
    await abrirMaqueta(tester, tamano: const Size(1600, 1000), web: true, letra: 2);
    expect(find.byType(GridView), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('web en ventana angosta: panel inferior de siempre, ayuda con mouse', (tester) async {
    await abrirMaqueta(tester, tamano: const Size(900, 1000), web: true);
    final lienzo = tester.getRect(find.byType(Lienzo));
    final panel = tester.getRect(find.byType(PanelArticulos));
    expect(panel.top, greaterThan(lienzo.bottom), reason: 'el panel sigue abajo');
    expect(find.byType(GridView), findsNothing);
    expect(_ayuda(tester), contains('mouse'));
    expect(_ayuda(tester), contains('de abajo'));
  });

  testWidgets('app móvil (aunque la pantalla sea ancha): todo igual que antes', (tester) async {
    await abrirMaqueta(tester, tamano: const Size(1600, 1000), web: false);
    final lienzo = tester.getRect(find.byType(Lienzo));
    final panel = tester.getRect(find.byType(PanelArticulos));
    expect(panel.top, greaterThan(lienzo.bottom));
    expect(find.byType(GridView), findsNothing);
    expect(_ayuda(tester),
        'Toca un artículo de abajo para colocarlo. Arrástralo con un dedo; con dos dedos cambias su tamaño y lo giras.');
  });
}
