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
import 'package:eventaflex/funciones/cotizador/proforma_pdf.dart';
import 'package:eventaflex/funciones/dashboard/pantallas/pantalla_principal.dart';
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

  @override
  Future<Map<String, RecorteArticulo>> cargarRecortes() async => {};
  @override
  Future<List<String>> cargarFondos() async => [];
  @override
  Future<List<PlantillaMaqueta>> cargarPlantillas() async => plantillas;
  @override
  Future<void> guardarPlantillas(List<PlantillaMaqueta> p) async => plantillas = List.of(p);
}

/// Maqueta Visual desde el Cotizador (DERCAS 12.7).
void main() {
  const silla = ItemInventario(
    id: 'silla', nombre: 'Silla Tiffany', categoria: 'Mobiliario', precioCentavos: 200, control: 'stock', stockTotal: 2,
  );
  const torta = ItemInventario(id: 'torta', nombre: 'Torta de chocolate', categoria: 'Tortas', precioCentavos: 2500, control: 'produccion');

  Future<_LocalEnMemoria> abrir(WidgetTester tester, {Size tamano = const Size(1080, 2340), double letra = 1}) async {
    tester.view
      ..physicalSize = tamano
      ..devicePixelRatio = 2.75;
    tester.platformDispatcher.textScaleFactorTestValue = letra;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.view.reset);
    final local = _LocalEnMemoria();
    final clientes = ClientesFalso([const Cliente(id: 'k1', nombre: 'Ana Vera', whatsapp: '+593991111111')]);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        proveedorPerfilRepositorio.overrideWithValue(PerfilFalso(negocio: negocioPrueba(categorias: const ['Tortas', 'Mobiliario']))),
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
}
