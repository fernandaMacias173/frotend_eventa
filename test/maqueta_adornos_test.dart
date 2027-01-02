// Maqueta por rubro y adornos rápidos (DERCAS 12.7 y 22.1, v2.36).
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
import 'package:eventaflex/funciones/maqueta/maqueta_controlador.dart';
import 'package:eventaflex/logica/cotizacion.dart';
import 'package:eventaflex/logica/maqueta/adorno_maqueta.dart';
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
  @override
  Future<List<PiezaMaqueta>> cargarPiezas() async => [];
}

const silla = ItemInventario(
  id: 'silla', nombre: 'Silla Tiffany', categoria: 'Mobiliario', precioCentavos: 200, control: 'stock', stockTotal: 1,
);
const globos = ItemInventario(id: 'globos', nombre: 'Arco de globos', categoria: 'Globos', precioCentavos: 4000);

void main() {
  group('nivel por rubro', () {
    test('tabla de 12.7', () {
      expect(MaquetaPorRubro.nivel('Decoración'), NivelMaqueta.completa);
      expect(MaquetaPorRubro.nivel('Eventos y Alquiler de Mobiliario'), NivelMaqueta.ligera);
      expect(MaquetaPorRubro.nivel('Otro personalizado'), NivelMaqueta.ligera);
      expect(MaquetaPorRubro.nivel('Fotografía de eventos'), NivelMaqueta.ligera);
      expect(MaquetaPorRubro.nivel('Repostería y Postres'), NivelMaqueta.oculta);
      expect(MaquetaPorRubro.nivel('Catering y Banquetes'), NivelMaqueta.oculta);
      expect(MaquetaPorRubro.nivel('Bocaditos para fiestas'), NivelMaqueta.oculta);
    });

    test('con varios rubros gana el más completo; el flag abre todo', () {
      expect(MaquetaPorRubro.nivel('Repostería y Postres · Decoración'), NivelMaqueta.completa);
      expect(MaquetaPorRubro.nivel('Catering y Banquetes · Eventos y Alquiler de Mobiliario'), NivelMaqueta.ligera);
      expect(MaquetaPorRubro.nivel('Repostería y Postres · Catering y Banquetes'), NivelMaqueta.oculta);
      expect(MaquetaPorRubro.nivel('Repostería y Postres', todosLosRubros: true), NivelMaqueta.completa);
    });
  });

  group('adorno', () {
    test('valida colores, artículo y precio', () {
      expect(AdornoMaqueta.validar(colores: const [], modo: ModoAdorno.visual), 'colores');
      expect(AdornoMaqueta.validar(colores: ColorAdorno.values.take(3).toList(), modo: ModoAdorno.visual), 'colores');
      expect(AdornoMaqueta.validar(colores: const [ColorAdorno.lila], modo: ModoAdorno.enlazado), 'articulo');
      expect(AdornoMaqueta.validar(colores: const [ColorAdorno.lila], modo: ModoAdorno.estimado, precioCentavos: 0), 'precio');
      expect(AdornoMaqueta.validar(colores: const [ColorAdorno.lila], modo: ModoAdorno.estimado, precioCentavos: maxPrecioAdorno + 1), 'precio');
      expect(AdornoMaqueta.validar(colores: const [ColorAdorno.lila], modo: ModoAdorno.estimado, precioCentavos: maxPrecioAdorno), isNull);
    });

    test('JSON de la plantilla (22.1) ida y vuelta; uno dañado se descarta', () {
      const a = AdornoMaqueta(id: 'a1', tipo: TipoAdorno.lazo, colores: [ColorAdorno.coral, ColorAdorno.blanco],
          modo: ModoAdorno.estimado, precioCentavos: 1250);
      expect(a.aJson(), {'tipo': 'lazo', 'colores': ['coral', 'blanco'], 'modo': 'estimado', 'precioCentavos': 1250});
      final col = Colocacion.desdeJson(Colocacion('adorno:a1', .5, .5, adorno: a).aJson().cast<String, Object?>());
      expect((col.adorno!.id, col.adorno!.tipo, col.adorno!.precioCentavos), ('a1', TipoAdorno.lazo, 1250));
      expect(AdornoMaqueta.desdeJson('x', {'tipo': 'lazo', 'colores': ['lilaFuerte'], 'modo': 'visual'}), isNull);
      expect(AdornoMaqueta.desdeJson('x', {'tipo': 'nube', 'colores': ['menta'], 'modo': 'visual'}), isNull);
    });
  });

  group('línea estimada', () {
    test('se guarda marcada, se confirma y al reabrir es una línea propia', () {
      const l = LineaCotizacion(inventarioId: 'adorno:a1', nombre: 'Lazo', precioUnitarioCentavos: 1250, estimado: true);
      expect(l.con(cantidad: 2).aMapa()['estimado'], true);
      expect(LineaCotizacion.desdeMapa(l.aMapa()).estimado, isTrue);
      final confirmada = l.con(cantidad: 2).conPrecioConfirmado(1500);
      expect((confirmada.estimado, confirmada.subtotalCentavos, confirmada.aMapa().containsKey('estimado')), (false, 3000, false));
      expect(ClavesLinea.desdeGuardadas([l], const {}).keys, ['linea:0']);
      expect(ClavesLinea.esPropia('adorno:a1'), isTrue);
    });
  });

  group('controlador', () {
    MaquetaControlador nuevo() => MaquetaControlador()
      ..nombreAdorno = ((t) => t.name)
      // Una silla libre ese día.
      ..actualizarDatos(items: const [silla, globos], libres: const {'silla': 1});

    test('visual no suma; estimado suma y pasa marcado; enlazado cuenta como el artículo', () {
      final c = nuevo();
      expect(c.crearAdorno(tipo: TipoAdorno.ramo, colores: const [ColorAdorno.menta], modo: ModoAdorno.visual), isTrue);
      expect(c.materiales, 0);
      expect(c.resultado.lineas, isEmpty);
      expect(c.elementos.length, 1);

      expect(c.crearAdorno(tipo: TipoAdorno.lazo, colores: const [ColorAdorno.coral], modo: ModoAdorno.estimado, precioCentavos: 1250), isTrue);
      expect(c.materiales, 1250);
      final estimada = c.resultado.lineas['adorno:a2']!;
      expect((estimada.estimado, estimada.control, estimada.nombre), (true, 'ninguno', 'lazo'));

      expect(c.crearAdorno(tipo: TipoAdorno.racimoGlobos, colores: const [ColorAdorno.lila], modo: ModoAdorno.enlazado, inventarioId: 'globos'), isTrue);
      c.agregar(c.buscar('globos')!);
      expect(c.resultado.lineas['globos']!.cantidad, 2);
      expect(c.materiales, 1250 + 8000);
    });

    test('enlazado respeta el stock del día', () {
      final c = nuevo();
      expect(c.crearAdorno(tipo: TipoAdorno.columnaGlobos, colores: const [ColorAdorno.ambar], modo: ModoAdorno.enlazado, inventarioId: 'silla'), isTrue);
      expect(c.disponible(c.buscar('silla')!), 0);
      expect(c.crearAdorno(tipo: TipoAdorno.columnaGlobos, colores: const [ColorAdorno.ambar], modo: ModoAdorno.enlazado, inventarioId: 'silla'), isFalse);
      expect(c.adornos.length, 1);
    });

    test('la plantilla guarda y recupera los adornos', () {
      final c = nuevo()
        ..crearAdorno(tipo: TipoAdorno.lazo, colores: const [ColorAdorno.coral], modo: ModoAdorno.estimado, precioCentavos: 1250)
        ..crearAdorno(tipo: TipoAdorno.ramo, colores: const [ColorAdorno.blanco], modo: ModoAdorno.visual);
      c.duplicarSeleccionado();
      final p = PlantillaMaqueta.desdeJson(c.guardarPlantilla('Boda').aJson().cast<String, Object?>());
      expect(c.materialesDe(p), 1250);
      final otro = nuevo();
      expect(otro.usarPlantilla(p), 0);
      expect(otro.elementos.length, 3);
      expect(otro.adornos.length, 2, reason: 'el ramo duplicado comparte configuración');
      expect(otro.materiales, 1250);
    });
  });

  group('pantallas', () {
    Future<void> abrir(WidgetTester tester, String rubro) async {
      tester.view
        ..physicalSize = const Size(1080, 2340)
        ..devicePixelRatio = 2.75;
      addTearDown(tester.view.reset);
      final clientes = ClientesFalso([const Cliente(id: 'k1', nombre: 'Ana Vera', whatsapp: '+593991111111')]);
      final local = _LocalEnMemoria();
      await tester.pumpWidget(ProviderScope(
        overrides: [
          proveedorPerfilRepositorio.overrideWithValue(
              PerfilFalso(negocio: negocioPrueba(categorias: const ['Mobiliario', 'Globos'], rubro: rubro))),
          proveedorCatalogoRepositorio.overrideWithValue(CatalogoFalso(const [silla, globos])),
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
    }

    testWidgets('Repostería no ve la Maqueta; Mobiliario la ve sin adornos', (tester) async {
      await abrir(tester, 'Repostería y Postres');
      expect(find.byKey(const ValueKey('cotizacion-maqueta'), skipOffstage: false), findsNothing);
    });

    testWidgets('Mobiliario: Maqueta ligera sin la pestaña de adornos', (tester) async {
      await abrir(tester, 'Eventos y Alquiler de Mobiliario');
      await pulsar(tester, find.byKey(const ValueKey('cotizacion-maqueta')));
      expect(find.byKey(const ValueKey('maqueta-categoria-adornos'), skipOffstage: false), findsNothing);
    });

    testWidgets('Decoración: lazo con precio estimado llega marcado y se confirma', (tester) async {
      await abrir(tester, 'Decoración');
      await pulsar(tester, find.byKey(const ValueKey('cotizacion-maqueta')));
      await tester.dragUntilVisible(find.byKey(const ValueKey('maqueta-categoria-adornos')),
          find.byKey(const ValueKey('maqueta-categorias')), const Offset(-200, 0));
      await pulsar(tester, find.byKey(const ValueKey('maqueta-categoria-adornos')));
      await pulsar(tester, find.byKey(const ValueKey('maqueta-nuevo-adorno')));
      expect(find.byKey(const ValueKey('hoja-adorno')), findsOneWidget);

      await pulsar(tester, find.byKey(const ValueKey('adorno-tipo-lazo')));
      await pulsar(tester, find.byKey(const ValueKey('adorno-modo-estimado')));
      await pulsar(tester, find.byKey(const ValueKey('adorno-colocar')));
      expect(find.byKey(const ValueKey('adorno-error')), findsOneWidget);
      await tester.enterText(find.byKey(const ValueKey('adorno-precio')), '12,50');
      await pulsar(tester, find.byKey(const ValueKey('adorno-colocar')));
      expect(find.byKey(const ValueKey('hoja-adorno')), findsNothing);
      expect(find.byKey(const ValueKey('elemento-1')), findsOneWidget);

      await pulsar(tester, find.byKey(const ValueKey('maqueta-cotizar')));
      const clave = 'adorno:a1';
      expect(find.byKey(const ValueKey('cotizacion-estimado-$clave')), findsOneWidget);
      expect(find.text('Lazo'), findsWidgets);
      await pulsar(tester, find.byKey(const ValueKey('confirmar-precio-$clave')));
      await tester.enterText(find.byKey(const ValueKey('precio-confirmado')), '15');
      await pulsar(tester, find.byKey(const ValueKey('guardar-precio-confirmado')));
      expect(find.byKey(const ValueKey('cotizacion-estimado-$clave')), findsNothing);
      expect(find.text(Dinero.formatear(1500)), findsWidgets);
    });
  });
}
