import 'dart:io';

import 'package:eventaflex/core/tema/tema_app.dart';
import 'package:eventaflex/core/utilidades/dinero.dart';
import 'package:eventaflex/datos/modelos/cliente.dart';
import 'package:eventaflex/datos/modelos/item_inventario.dart';
import 'package:eventaflex/datos/repositorios/catalogo_repositorio.dart';
import 'package:eventaflex/datos/repositorios/clientes_repositorio.dart';
import 'package:eventaflex/datos/repositorios/eventos_repositorio.dart';
import 'package:eventaflex/datos/repositorios/gastos_repositorio.dart';
import 'package:eventaflex/datos/repositorios/perfil_repositorio.dart';
import 'package:eventaflex/datos/repositorios/recordatorios_repositorio.dart';
import 'package:eventaflex/datos/servicios/maqueta_local.dart';
import 'package:eventaflex/datos/servicios/notificaciones_servicio.dart';
import 'package:eventaflex/funciones/maqueta/maqueta_controlador.dart';
import 'package:eventaflex/funciones/maqueta/widgets/dialogo_pieza.dart';
import 'package:eventaflex/funciones/cotizador/proforma_pdf.dart';
import 'package:eventaflex/funciones/dashboard/pantallas/pantalla_principal.dart';
import 'package:eventaflex/logica/maqueta/pieza_maqueta.dart';
import 'package:eventaflex/logica/maqueta/plantilla_maqueta.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'apoyo/catalogo_falso.dart';
import 'apoyo/clientes_falso.dart';
import 'apoyo/eventos_falso.dart';
import 'apoyo/gastos_falso.dart';
import 'apoyo/perfil_falso.dart';
import 'apoyo/recordatorios_falso.dart';
import 'modulo4_test.dart' show pulsar;

/// Almacén de la maqueta sin disco: las pruebas de pantalla no hacen IO real.
class _LocalEnMemoria extends MaquetaLocal {
  _LocalEnMemoria() : super(Directory('no-se-usa'));
  List<PlantillaMaqueta> plantillas = [];
  List<PiezaMaqueta> piezas = [];

  @override
  Future<Map<String, RecorteArticulo>> cargarRecortes() async => {};
  @override
  Future<List<String>> cargarFondos() async => [];
  @override
  Future<List<PlantillaMaqueta>> cargarPlantillas() async => plantillas;
  @override
  Future<void> guardarPlantillas(List<PlantillaMaqueta> p) async => plantillas = List.of(p);
  @override
  Future<List<PiezaMaqueta>> cargarPiezas() async => piezas;
  @override
  Future<void> actualizarPieza(PiezaMaqueta p) async => piezas = [for (final o in piezas) o.id == p.id ? p : o];
  @override
  String rutaPieza(PiezaMaqueta p) => 'no-existe/${p.archivo}';
}

/// Maqueta Visual desde el Cotizador (DERCAS 12.7).
void main() {
  const silla = ItemInventario(
    id: 'silla', nombre: 'Silla Tiffany', categoria: 'Mobiliario', precioCentavos: 200, control: 'stock', stockTotal: 2,
  );
  const torta = ItemInventario(id: 'torta', nombre: 'Torta de chocolate', categoria: 'Tortas', precioCentavos: 2500, control: 'produccion');

  Future<_LocalEnMemoria> abrir(
    WidgetTester tester, {
    Size tamano = const Size(1080, 2340),
    double letra = 1,
    List<PiezaMaqueta> piezas = const [],
  }) async {
    tester.view
      ..physicalSize = tamano
      ..devicePixelRatio = 2.75;
    tester.platformDispatcher.textScaleFactorTestValue = letra;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.view.reset);
    final local = _LocalEnMemoria()..piezas = List.of(piezas);
    final clientes = ClientesFalso([const Cliente(id: 'k1', nombre: 'Ana Vera', whatsapp: '+593991111111')]);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        proveedorPerfilRepositorio.overrideWithValue(PerfilFalso(negocio: negocioPrueba(categorias: const ['Tortas', 'Mobiliario'], rubro: 'Decoración'))),
        proveedorCatalogoRepositorio.overrideWithValue(CatalogoFalso([torta, silla])),
        proveedorClientesRepositorio.overrideWithValue(clientes),
        proveedorEventosRepositorio.overrideWithValue(EventosFalso(null, clientes)),
        proveedorGastosRepositorio.overrideWithValue(GastosFalso()),
        proveedorRecordatoriosRepositorio.overrideWithValue(RecordatoriosFalso()),
        proveedorServicioNotificaciones.overrideWithValue(NotificacionesFalsas()),
        proveedorSalidaPdf.overrideWithValue(SalidaPdfFalsa()),
        proveedorAbrirMaquetaLocal.overrideWithValue((_) async => local),
      ],
      child: MaterialApp(theme: TemaEventa.claro, home: const PantallaPrincipal()),
    ));
    await tester.pumpAndSettle();
    await pulsar(tester, find.byKey(const ValueKey('destino-2')));
    return local;
  }

  testWidgets('stock por fecha, Agotado y Añadir a Cotización con envío', (tester) async {
    await abrir(tester);
    await pulsar(tester, find.byKey(const ValueKey('elegir-fecha')));
    await pulsar(tester, find.text('OK'));
    await pulsar(tester, find.byKey(const ValueKey('cotizacion-maqueta')));

    expect(find.text('Maqueta visual'), findsOneWidget);
    expect(find.byKey(const ValueKey('maqueta-produccion-llena')), findsNothing);
    final colocarSilla = find.byKey(const ValueKey('maqueta-articulo-silla'));
    expect(tester.widget<Text>(find.descendant(of: find.byKey(const ValueKey('maqueta-disp-silla')), matching: find.byType(Text))).data, 'Disp: 2');
    await pulsar(tester, colocarSilla);
    await pulsar(tester, colocarSilla);
    expect(find.byKey(const ValueKey('maqueta-agotado-silla')), findsOneWidget);
    await pulsar(tester, colocarSilla);
    expect(find.text('Stock agotado: no puedes añadir más unidades de Silla Tiffany (máximo disponible: 2).'), findsOneWidget);

    // Producción sin límite: la torta se coloca.
    await pulsar(tester, find.byKey(const ValueKey('maqueta-articulo-torta')));
    // Medidor: $4,00 + $25,00 = $29,00 en artículos; total con envío $89,00.
    expect(find.textContaining(Dinero.formatear(2900)), findsWidgets);

    // Modo rápido: alterna sin perder lo colocado.
    await pulsar(tester, find.byKey(const ValueKey('maqueta-modo-rapido')));
    expect(find.text('Modo rápido: todo se dibuja sin fotos.'), findsOneWidget);
    expect(find.byKey(const ValueKey('elemento-1')), findsOneWidget);

    await pulsar(tester, find.byKey(const ValueKey('maqueta-cotizar')));
    expect(find.byKey(const ValueKey('cotizacion-maqueta')), findsOneWidget, reason: 'volvió al Cotizador');
    expect(find.byKey(const ValueKey('resumen-silla')), findsOneWidget);
    expect(find.byKey(const ValueKey('resumen-torta')), findsOneWidget);
    expect(find.text('Envío y montaje'), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const ValueKey('resumen-envio'))).data, Dinero.formatear(6000));
    // $4,00 + $25,00 + $60,00 de envío.
    expect(tester.widget<Text>(find.byKey(const ValueKey('cotizacion-total'))).data, Dinero.formatear(8900));
  });

  testWidgets('sin fecha usa el stock total; plantilla guardada en el teléfono', (tester) async {
    final local = await abrir(tester);
    await pulsar(tester, find.byKey(const ValueKey('cotizacion-maqueta')));
    expect(find.text('Sin fecha: se usa el stock total'), findsOneWidget);

    // Categoría Mobiliario: solo la silla.
    await pulsar(tester, find.byKey(const ValueKey('maqueta-categoria-Mobiliario')));
    expect(find.byKey(const ValueKey('maqueta-articulo-torta')), findsNothing);
    await pulsar(tester, find.byKey(const ValueKey('maqueta-articulo-silla')));

    await pulsar(tester, find.byKey(const ValueKey('maqueta-guardar')));
    await tester.enterText(find.byKey(const ValueKey('maqueta-nombre-plantilla')), 'Jardín');
    await pulsar(tester, find.byKey(const ValueKey('maqueta-confirmar-guardar')));
    expect(local.plantillas.single.colocaciones.single.inventarioId, 'silla');

    await pulsar(tester, find.byKey(const ValueKey('maqueta-modo-plantillas')));
    expect(find.byKey(const ValueKey('maqueta-plantilla-Jardín')), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const ValueKey('maqueta-total-plantilla-Jardín'))).data, 'Total: ${Dinero.formatear(6200)}');
    await pulsar(tester, find.byKey(const ValueKey('maqueta-usar-Jardín')));
    expect(find.byKey(const ValueKey('maqueta-articulos')), findsOneWidget, reason: 'vuelve a Mi espacio');

    // Presupuesto inválido: explica el error y no guarda.
    await pulsar(tester, find.byKey(const ValueKey('maqueta-ajustes-presupuesto')));
    await tester.enterText(find.byKey(const ValueKey('maqueta-campo-envio')), '400');
    await tester.pumpAndSettle();
    expect(find.text('El envío y montaje debe ser menor que el presupuesto.'), findsOneWidget);
  });

  testWidgets('teléfono pequeño con letra grande: sin desbordes', (tester) async {
    await abrir(tester, tamano: const Size(990, 1760), letra: 1.3);
    await pulsar(tester, find.byKey(const ValueKey('cotizacion-maqueta')));
    expect(tester.takeException(), isNull, reason: 'al abrir');
    await pulsar(tester, find.byKey(const ValueKey('maqueta-articulo-silla')));
    expect(tester.takeException(), isNull, reason: 'al colocar');
    await pulsar(tester, find.byKey(const ValueKey('maqueta-articulo-silla')));
    expect(find.byKey(const ValueKey('maqueta-agotado-silla')), findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'agotado');
    await pulsar(tester, find.byKey(const ValueKey('maqueta-modo-plantillas')));
    expect(find.byKey(const ValueKey('maqueta-sin-plantillas')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('pieza con precio propio: comparte stock, se edita y entra como línea aparte', (tester) async {
    const dorada = PiezaMaqueta(id: '7', inventarioId: 'silla', nombre: 'Silla dorada', precioCentavos: 350, archivo: 'p.png', proporcion: .6);
    const empanadas = PiezaMaqueta(id: '9', categoria: 'Tortas', nombre: 'Empanadas', precioCentavos: 150, archivo: 'e.png', proporcion: 1);
    final local = await abrir(tester, piezas: const [dorada, empanadas]);
    await pulsar(tester, find.byKey(const ValueKey('cotizacion-maqueta')));

    await pulsar(tester, find.byKey(const ValueKey('maqueta-categoria-piezas')));
    expect(find.byKey(const ValueKey('maqueta-articulo-silla')), findsNothing);
    final pieza = find.byKey(const ValueKey('maqueta-articulo-pieza:7'));

    // Editar el precio: solo cambia la pieza, no el catálogo.
    await tester.longPress(pieza);
    await tester.pumpAndSettle();
    await pulsar(tester, find.byKey(const ValueKey('maqueta-opcion-editar')));
    await tester.enterText(find.byKey(const ValueKey('maqueta-pieza-precio')), '0');
    await pulsar(tester, find.byKey(const ValueKey('maqueta-pieza-guardar')));
    expect(find.text('Escribe el precio de la pieza (mayor que 0).'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('maqueta-pieza-precio')), '4,25');
    await tester.enterText(find.byKey(const ValueKey('maqueta-pieza-nombre')), '');
    await pulsar(tester, find.byKey(const ValueKey('maqueta-pieza-guardar')));
    expect(local.piezas.first.precioCentavos, 425);
    expect(local.piezas.first.nombre, 'Silla Tiffany', reason: 'sin nombre se usa el del artículo');
    expect(local.piezas.first.inventarioId, 'silla');

    // Pieza nueva (sin artículo en el Inventario): sin límite de stock.
    final pEmpanadas = find.byKey(const ValueKey('maqueta-articulo-pieza:9'));
    await pulsar(tester, pEmpanadas);
    await pulsar(tester, pEmpanadas);
    expect(find.byKey(const ValueKey('maqueta-disp-pieza:9')), findsNothing);

    // Stock compartido: 2 sillas libres (sin fecha, stock total).
    await pulsar(tester, pieza);
    await pulsar(tester, find.byKey(const ValueKey('maqueta-categoria-todas')));
    await pulsar(tester, find.byKey(const ValueKey('maqueta-articulo-silla')));
    expect(find.byKey(const ValueKey('maqueta-agotado-silla')), findsOneWidget);
    expect(find.byKey(const ValueKey('maqueta-agotado-pieza:7')), findsOneWidget);

    await pulsar(tester, find.byKey(const ValueKey('maqueta-cotizar')));
    expect(find.byKey(const ValueKey('cotizacion-pieza-pieza:7')), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const ValueKey('resumen-pieza:7'))).data, Dinero.formatear(425));
    expect(tester.widget<Text>(find.byKey(const ValueKey('resumen-silla'))).data, Dinero.formatear(200));
    expect(find.byKey(const ValueKey('cotizacion-pieza-pieza:9')), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const ValueKey('resumen-pieza:9'))).data, Dinero.formatear(300));
    // $2,00 + $4,25 + 2 × $1,50 + $60,00 de envío.
    expect(tester.widget<Text>(find.byKey(const ValueKey('cotizacion-total'))).data, Dinero.formatear(6925));

    // Quitar la pieza de la cotización deja la silla normal.
    await pulsar(tester, find.byKey(const ValueKey('quitar-pieza-pieza:7')));
    expect(find.byKey(const ValueKey('cotizacion-piezas')), findsOneWidget, reason: 'quedan las empanadas');
    expect(tester.widget<Text>(find.byKey(const ValueKey('cotizacion-total'))).data, Dinero.formatear(6500));
  });

  testWidgets('tope de una pieza nueva: Agotado en la maqueta y en el Cotizador', (tester) async {
    const empanadas = PiezaMaqueta(id: '9', categoria: 'Tortas', tope: 2, nombre: 'Empanadas', precioCentavos: 150, archivo: 'e.png', proporcion: 1);
    await abrir(tester, piezas: const [empanadas]);
    await pulsar(tester, find.byKey(const ValueKey('cotizacion-maqueta')));
    final pieza = find.byKey(const ValueKey('maqueta-articulo-pieza:9'));
    expect(tester.widget<Text>(find.descendant(of: find.byKey(const ValueKey('maqueta-disp-pieza:9')), matching: find.byType(Text))).data, 'Disp: 2');
    await pulsar(tester, pieza);
    await pulsar(tester, pieza);
    expect(find.byKey(const ValueKey('maqueta-agotado-pieza:9')), findsOneWidget);
    await pulsar(tester, pieza);
    expect(find.text('Stock agotado: no puedes añadir más unidades de Empanadas (máximo disponible: 2).'), findsOneWidget);

    await pulsar(tester, find.byKey(const ValueKey('maqueta-cotizar')));
    expect(find.byKey(const ValueKey('cotizacion-pieza-agotado-pieza:9')), findsOneWidget);
    expect(tester.widget<IconButton>(find.byKey(const ValueKey('mas-pieza-pieza:9'))).onPressed, isNull);
    await pulsar(tester, find.byKey(const ValueKey('menos-pieza-pieza:9')));
    expect(tester.widget<Text>(find.byKey(const ValueKey('cantidad-pieza-pieza:9'))).data, '1');
    expect(find.byKey(const ValueKey('cotizacion-pieza-agotado-pieza:9')), findsNothing);
    await pulsar(tester, find.byKey(const ValueKey('mas-pieza-pieza:9')));
    expect(find.byKey(const ValueKey('cotizacion-pieza-agotado-pieza:9')), findsOneWidget);
    // 2 × $1,50 + $60,00 de envío.
    expect(tester.widget<Text>(find.byKey(const ValueKey('cotizacion-total'))).data, Dinero.formatear(6300));
  });

  group('Diálogo de pieza', () {
    final silla0 = (MaquetaControlador()..actualizarDatos(items: const [silla], libres: const {})).buscar('silla')!;

    Future<List<DatosPieza?>> abrirDialogo(WidgetTester tester, {List<ArticuloMaqueta>? articulos}) async {
      final resultados = <DatosPieza?>[];
      await tester.pumpWidget(MaterialApp(
        theme: TemaEventa.claro,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => resultados.add(await showDialog<DatosPieza>(
              context: context,
              builder: (_) => DialogoPieza(categorias: const ['Bocaditos', 'Mobiliario'], articulos: articulos ?? [silla0]),
            )),
            child: const Text('abrir'),
          ),
        ),
      ));
      await pulsar(tester, find.text('abrir'));
      return resultados;
    }

    testWidgets('pieza nueva: categoría, nombre y precio desde cero', (tester) async {
      final r = await abrirDialogo(tester);
      expect(tester.widget<TextField>(find.byKey(const ValueKey('maqueta-pieza-precio'))).controller!.text, isEmpty);
      await pulsar(tester, find.byKey(const ValueKey('maqueta-pieza-guardar')));
      expect(find.text('Escribe el nombre de la pieza.'), findsOneWidget);
      expect(find.text('Escribe el precio de la pieza (mayor que 0).'), findsOneWidget);
      await tester.enterText(find.byKey(const ValueKey('maqueta-pieza-nombre')), 'Empanadas');
      await tester.enterText(find.byKey(const ValueKey('maqueta-pieza-precio')), '1,50');
      await pulsar(tester, find.byKey(const ValueKey('maqueta-pieza-guardar')));
      expect(r.single, (inventarioId: null, categoria: 'Bocaditos', nombre: 'Empanadas', precioCentavos: 150, tope: null));
    });

    testWidgets('basada en un artículo: precio libre, con atajo al del catálogo', (tester) async {
      final r = await abrirDialogo(tester);
      await pulsar(tester, find.byKey(const ValueKey('maqueta-pieza-tipo-articulo')));
      await pulsar(tester, find.byKey(const ValueKey('maqueta-pieza-guardar')));
      expect(find.text('Elige el artículo del Inventario.'), findsOneWidget);
      await pulsar(tester, find.byKey(const ValueKey('maqueta-pieza-articulo')));
      await pulsar(tester, find.text('Silla Tiffany · \$2,00').last);
      expect(tester.widget<TextField>(find.byKey(const ValueKey('maqueta-pieza-precio'))).controller!.text, isEmpty,
          reason: 'el precio no se jala del artículo');
      await pulsar(tester, find.byKey(const ValueKey('maqueta-pieza-usar-precio-catalogo')));
      expect(tester.widget<TextField>(find.byKey(const ValueKey('maqueta-pieza-precio'))).controller!.text, '2,00');
      await pulsar(tester, find.byKey(const ValueKey('maqueta-pieza-limpiar-precio')));
      await tester.enterText(find.byKey(const ValueKey('maqueta-pieza-precio')), '3');
      await pulsar(tester, find.byKey(const ValueKey('maqueta-pieza-guardar')));
      expect(find.byKey(const ValueKey('maqueta-pieza-tope')), findsNothing, reason: 'el tope es solo para pieza nueva');
      expect(r.single, (inventarioId: 'silla', categoria: 'Mobiliario', nombre: 'Silla Tiffany', precioCentavos: 300, tope: null));
    });

    testWidgets('pieza nueva con tope: valida el número y lo devuelve', (tester) async {
      final r = await abrirDialogo(tester);
      await tester.enterText(find.byKey(const ValueKey('maqueta-pieza-nombre')), 'Empanadas');
      await tester.enterText(find.byKey(const ValueKey('maqueta-pieza-precio')), '1,50');
      await tester.enterText(find.byKey(const ValueKey('maqueta-pieza-tope')), '0');
      await pulsar(tester, find.byKey(const ValueKey('maqueta-pieza-guardar')));
      expect(find.text('Escribe una cantidad entera de 1 a 9999, o déjalo vacío.'), findsOneWidget);
      expect(r, isEmpty);
      await tester.enterText(find.byKey(const ValueKey('maqueta-pieza-tope')), '50');
      await pulsar(tester, find.byKey(const ValueKey('maqueta-pieza-guardar')));
      expect(r.single, (inventarioId: null, categoria: 'Bocaditos', nombre: 'Empanadas', precioCentavos: 150, tope: 50));
    });

    testWidgets('sin artículos en el Inventario solo se puede crear pieza nueva', (tester) async {
      await abrirDialogo(tester, articulos: const []);
      final boton = tester.widget<SegmentedButton<bool>>(find.byType(SegmentedButton<bool>));
      expect(boton.segments.last.enabled, isFalse);
    });
  });
}
