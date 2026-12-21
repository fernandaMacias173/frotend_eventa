// Catálogo en computadora (DERCAS 5.1, etapa 6): en la App Web con 1024 px o
// más, tarjetas compactas (4 o 5 por fila en vitrina) y filtros de categoría
// en una sola línea. La ventana angosta y el teléfono no cambian.
import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:eventaflex/core/escritorio.dart';
import 'package:eventaflex/core/plataforma.dart';
import 'package:eventaflex/core/tema/tema_app.dart';
import 'package:eventaflex/datos/modelos/item_inventario.dart';
import 'package:eventaflex/datos/modelos/negocio.dart';
import 'package:eventaflex/datos/repositorios/autenticacion_repositorio.dart';
import 'package:eventaflex/datos/repositorios/catalogo_repositorio.dart';
import 'package:eventaflex/datos/repositorios/clientes_repositorio.dart';
import 'package:eventaflex/datos/repositorios/eventos_repositorio.dart';
import 'package:eventaflex/datos/repositorios/gastos_repositorio.dart';
import 'package:eventaflex/datos/repositorios/logo_repositorio.dart';
import 'package:eventaflex/datos/repositorios/perfil_repositorio.dart';
import 'package:eventaflex/datos/repositorios/recordatorios_repositorio.dart';
import 'package:eventaflex/datos/servicios/notificaciones_servicio.dart';
import 'package:eventaflex/funciones/catalogo/widgets/filtro_categorias.dart';
import 'package:eventaflex/funciones/cotizador/proforma_pdf.dart';
import 'package:eventaflex/funciones/dashboard/pantallas/pantalla_principal.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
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

const _categorias = ['Tortas', 'Mesa de dulces', 'Decoración'];

final _items = [
  for (var i = 0; i < 10; i++)
    ItemInventario(id: 'i$i', nombre: 'Artículo $i', categoria: _categorias[i % 3], precioCentavos: 1000 + i),
];

Negocio _negocio(String rubro) {
  final f = Timestamp.fromMillisecondsSinceEpoch(1000);
  return Negocio(
    nombre: 'Negocio de prueba', correo: 'prueba@example.com', telefono: '0000000000', rubro: rubro,
    categorias: _categorias, ultimoAcceso: f, consentimientos: {'terminos': f}, creadoEn: f, actualizadoEn: f,
  );
}

Future<void> abrirCatalogo(WidgetTester tester, {required Size tamano, required bool web, String rubro = 'Repostería y Postres'}) async {
  SharedPreferences.setMockInitialValues({});
  tester.view
    ..physicalSize = tamano
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      proveedorCapacidades.overrideWithValue(Capacidades(web: web)),
      proveedorPerfilRepositorio.overrideWithValue(PerfilFalso(negocio: _negocio(rubro))),
      proveedorLogoRepositorio.overrideWithValue(LogoFalso()),
      proveedorCatalogoRepositorio.overrideWithValue(CatalogoFalso(_items)),
      proveedorClientesRepositorio.overrideWithValue(ClientesFalso()),
      proveedorEventosRepositorio.overrideWithValue(EventosFalso()),
      proveedorGastosRepositorio.overrideWithValue(GastosFalso()),
      proveedorRecordatoriosRepositorio.overrideWithValue(RecordatoriosFalso()),
      proveedorSalidaPdf.overrideWithValue(SalidaPdfFalsa()),
      proveedorAutenticacionRepositorio.overrideWithValue(AutenticacionRepositorioFalso()),
      if (!web) proveedorServicioNotificaciones.overrideWithValue(NotificacionesFalsas()),
    ],
    child: MaterialApp(
      theme: TemaEventa.claro,
      builder: web ? (context, child) => ModoWeb(child: child!) : null,
      home: const PantallaPrincipal(),
    ),
  ));
  await tester.pumpAndSettle();
  final escritorio = web && tamano.width >= Escritorio.anchoMinimo;
  await pulsar(tester, find.byKey(ValueKey(escritorio ? 'lateral-3' : 'destino-3')));
}

/// Tarjetas en la primera fila (misma altura que la primera).
int _porFila(WidgetTester tester) {
  final tops = [for (var i = 0; i < _items.length; i++) tester.getTopLeft(find.byKey(ValueKey('item-i$i'))).dy];
  return tops.where((t) => t == tops.first).length;
}

/// ¿El nombre de la categoría se ve completo en una línea?
bool _nombreCompleto(WidgetTester tester, String nombre) {
  final p = tester.renderObject<RenderParagraph>(
    find.descendant(of: find.byKey(ValueKey('filtro-$nombre')), matching: find.text(nombre)),
  );
  return !p.didExceedMaxLines && p.size.height < 2 * p.preferredLineHeight;
}

void main() {
  testWidgets('computadora: 4 o 5 tarjetas de vitrina por fila y filtros en una línea', (tester) async {
    await abrirCatalogo(tester, tamano: const Size(1600, 1000), web: true);
    expect(_porFila(tester), inInclusiveRange(4, 5));
    final ancho = tester.getSize(find.byKey(const ValueKey('item-i0'))).width;
    expect(ancho, inInclusiveRange(200, 260));
    expect(_nombreCompleto(tester, 'Mesa de dulces'), isTrue);
    expect(tester.getSize(find.byKey(const ValueKey('filtro-Mesa de dulces'))).width, greaterThan(76));
    // Las tres acciones en una fila.
    final pdf = tester.getTopLeft(find.byKey(const ValueKey('generar-catalogo-pdf')));
    final flyer = tester.getTopLeft(find.byKey(const ValueKey('crear-flyer')));
    expect(flyer.dy, pdf.dy);
    // El filtro sigue funcionando.
    await pulsar(tester, find.byKey(const ValueKey('filtro-Mesa de dulces')));
    expect(find.byKey(const ValueKey('item-i1')), findsOneWidget);
    expect(find.byKey(const ValueKey('item-i0')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('computadora, rubro de lista (mobiliario): 3 tarjetas por fila', (tester) async {
    await abrirCatalogo(tester, tamano: const Size(1600, 1000), web: true, rubro: 'Eventos y Alquiler de Mobiliario');
    expect(find.byKey(const ValueKey('catalogo-lista')), findsOneWidget);
    expect(_porFila(tester), 3);
    expect(tester.takeException(), isNull);
  });

  testWidgets('web en ventana angosta: 2 por fila y botones de 76 px, como siempre', (tester) async {
    await abrirCatalogo(tester, tamano: const Size(900, 1000), web: true);
    expect(_porFila(tester), 2);
    expect(tester.getSize(find.byKey(const ValueKey('filtro-Mesa de dulces'))).width, 76);
  });

  testWidgets('app móvil en pantalla ancha: sin cambios', (tester) async {
    await abrirCatalogo(tester, tamano: const Size(1600, 1000), web: false);
    expect(_porFila(tester), 2);
    expect(tester.getSize(find.byKey(const ValueKey('filtro-Mesa de dulces'))).width, 76);
    expect(find.byType(FiltroCategorias), findsOneWidget);
  });
}
