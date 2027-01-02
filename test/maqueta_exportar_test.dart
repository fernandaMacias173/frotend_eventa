// Exportación de la Maqueta con marca blanca (DERCAS 12.7 y 22.1, v2.37).
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:eventaflex/core/tema/tema_app.dart';
import 'package:eventaflex/core/utilidades/foto_jpeg.dart';
import 'package:eventaflex/datos/modelos/cliente.dart';
import 'package:eventaflex/datos/modelos/item_inventario.dart';
import 'package:eventaflex/datos/modelos/negocio.dart';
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
import 'package:eventaflex/funciones/maqueta/exportar/filas_plano.dart';
import 'package:eventaflex/funciones/maqueta/exportar/imagen_whatsapp.dart';
import 'package:eventaflex/funciones/maqueta/exportar/plano_maqueta_pdf.dart';
import 'package:eventaflex/funciones/maqueta/maqueta_controlador.dart';
import 'package:eventaflex/l10n/textos.dart';
import 'package:eventaflex/logica/maqueta/adorno_maqueta.dart';
import 'package:eventaflex/logica/maqueta/ficha_maqueta.dart';
import 'package:eventaflex/logica/maqueta/pieza_maqueta.dart';
import 'package:eventaflex/logica/maqueta/plantilla_maqueta.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as im;

import 'apoyo/catalogo_falso.dart';
import 'apoyo/clientes_falso.dart';
import 'apoyo/eventos_falso.dart';
import 'apoyo/gastos_falso.dart';
import 'apoyo/perfil_falso.dart';
import 'apoyo/recordatorios_falso.dart';
import 'modulo4_test.dart' show pulsar;

class _LocalEnMemoria extends MaquetaLocal {
  _LocalEnMemoria() : super(Directory('no-se-usa'));
  @override
  Future<Map<String, RecorteArticulo>> cargarRecortes() async => {};
  @override
  Future<List<String>> cargarFondos() async => [];
  @override
  Future<List<PlantillaMaqueta>> cargarPlantillas() async => [];
  @override
  Future<void> guardarPlantillas(List<PlantillaMaqueta> p) async {}
  @override
  Future<List<PiezaMaqueta>> cargarPiezas() async => [];
}

const silla = ItemInventario(
  id: 'silla', nombre: 'Silla Tiffany', categoria: 'Mobiliario', precioCentavos: 200, control: 'stock', stockTotal: 10,
);
const arco = ItemInventario(id: 'arco', nombre: 'Arco de bienvenida', categoria: 'Mobiliario', precioCentavos: 4000);

final es = lookupTextos(const Locale('es'));

MaquetaControlador controladorConTodo() {
  final c = MaquetaControlador()
    ..nombreAdorno = ((t) => nombreTipoAdornoEs(t))
    ..actualizarDatos(items: const [silla, arco], libres: const {'silla': 10});
  c
    ..agregar(c.buscar('silla')!)
    ..agregar(c.buscar('silla')!)
    ..agregar(c.buscar('arco')!)
    ..crearAdorno(
      tipo: TipoAdorno.ramo,
      colores: const [ColorAdorno.blanco, ColorAdorno.coral],
      modo: ModoAdorno.estimado,
      precioCentavos: 1250,
      conLazo: true,
    )
    ..crearAdorno(tipo: TipoAdorno.racimoGlobos, colores: const [ColorAdorno.lila], modo: ModoAdorno.visual);
  return c;
}

String nombreTipoAdornoEs(TipoAdorno t) => switch (t) {
      TipoAdorno.ramo => 'Ramo de flores',
      _ => t.name,
    };

Future<Uint8List> pngDePrueba() async {
  final g = ui.PictureRecorder();
  Canvas(g).drawRect(const Rect.fromLTWH(0, 0, 40, 30), Paint()..color = const Color(0xFF8FD6B4));
  final i = await g.endRecording().toImage(40, 30);
  final b = await i.toByteData(format: ui.ImageByteFormat.png);
  i.dispose();
  return b!.buffer.asUint8List();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('marca y medidas', () {
    test('la firma de EventaFlex va solo sin accesoWeb', () {
      expect(llevaFirmaEventaFlex(accesoWeb: false), isTrue);
      expect(llevaFirmaEventaFlex(accesoWeb: true), isFalse);
      expect(PlanoMaquetaPdf.textosPie(negocioPrueba()), ['Creado con EventaFlex']);
      expect(PlanoMaquetaPdf.textosPie(negocioPrueba(accesoWeb: true)), isEmpty);
    });

    test('accesoWeb se lee del documento y la app nunca lo escribe', () {
      final base = negocioPrueba().aMapa();
      expect(base.containsKey('accesoWeb'), isFalse);
      expect(Negocio.desdeMapa({...base, 'accesoWeb': true}).accesoWeb, isTrue);
      expect(Negocio.desdeMapa(base).accesoWeb, isFalse);
      expect(negocioPrueba(accesoWeb: true).conLogo('x').accesoWeb, isTrue);
      expect(Timestamp, isNotNull);
    });

    test('metros opcionales de 0,5 a 200 m', () {
      expect(MedidasEspacio.leerMetros(''), isNull);
      expect(MedidasEspacio.leerMetros('4,5'), 450);
      expect(MedidasEspacio.leerMetros('6.25'), 625);
      expect(MedidasEspacio.leerMetros('200'), 20000);
      for (final malo in ['0,4', '201', 'seis', '4,555', '-3']) {
        expect(() => MedidasEspacio.leerMetros(malo), throwsFormatException, reason: malo);
      }
    });

    test('zonas: arriba de la foto es el fondo del espacio', () {
      expect(zonaDe(.1, .1), (profundidad: ZonaProfundidad.fondo, lado: ZonaHorizontal.izquierda));
      expect(zonaDe(.5, .5), (profundidad: ZonaProfundidad.centro, lado: ZonaHorizontal.centro));
      expect(zonaDe(.9, .9), (profundidad: ZonaProfundidad.frente, lado: ZonaHorizontal.derecha));
    });
  });

  group('adorno armado', () {
    test('"con lazo" solo en ramo y globos; ida y vuelta en la plantilla', () {
      const a = AdornoMaqueta(id: 'a1', tipo: TipoAdorno.ramo, colores: [ColorAdorno.blanco], modo: ModoAdorno.visual, conLazo: true);
      expect(a.aJson()['conLazo'], true);
      expect(AdornoMaqueta.desdeJson('a1', a.aJson())!.conLazo, isTrue);
      expect(AdornoMaqueta.desdeJson('a1', {'tipo': 'guirnaldaGlobos', 'colores': ['menta'], 'modo': 'visual', 'conLazo': true}), isNull);
      expect(AdornoMaqueta.validar(colores: const [ColorAdorno.menta], modo: ModoAdorno.visual, tipo: TipoAdorno.lazo, conLazo: true), 'lazo');
      const sinLazo = AdornoMaqueta(id: 'a2', tipo: TipoAdorno.ramo, colores: [ColorAdorno.menta], modo: ModoAdorno.visual);
      expect(sinLazo.aJson().containsKey('conLazo'), isFalse, reason: '"solo flores"');
    });
  });

  group('ficha del plano', () {
    test('la maqueta del espacio se conserva y los adornos van aparte como capa extra', () {
      final f = filasPlano(controladorConTodo(), es);
      expect(f.espacio.map((e) => (e.nombre, e.cantidad, e.acabado)), [
        ('Silla Tiffany', 2, 'Del catálogo'),
        ('Arco de bienvenida', 1, 'Del catálogo'),
      ]);
      expect(f.espacio.first.precio, r'$4,00');
      final ramo = f.adornos.first;
      expect((ramo.nombre, ramo.estimado, ramo.precio), ('Ramo de flores', true, r'$12,50'));
      expect(ramo.acabado, 'Blanco + Coral · con lazo');
      expect(f.adornos.last.precio, 'Solo dibujo');
      expect(f.espacio.first.medida, '—', reason: 'sin medidas no hay metros');
      expect(f.espacio.first.ubicacion, isNot(contains(' m')));
    });

    test('con medidas, cada elemento muestra su ancho y su posición en metros', () {
      final f = filasPlano(controladorConTodo(), es, medidas: const MedidasEspacio(anchoCm: 600, fondoCm: 400));
      expect(f.espacio.last.medida, startsWith('≈ '));
      expect(f.espacio.last.medida, endsWith(' m de ancho'));
      expect(f.espacio.last.ubicacion, contains('desde la izquierda'));
      expect(f.espacio.last.ubicacion, contains('desde el fondo'));
    });

    test('el PDF A4 se genera con logo (o iniciales) y Montserrat', () async {
      final c = controladorConTodo();
      final png = await pngDePrueba();
      for (final (negocio, logo) in [(negocioPrueba(), null), (negocioPrueba(accesoWeb: true), png)]) {
        final pdf = await PlanoMaquetaPdf.generar(
          t: es,
          negocio: negocio,
          imagen: png,
          filas: filasPlano(c, es, medidas: const MedidasEspacio(anchoCm: 600)),
          resumen: c.resumen,
          medidas: const MedidasEspacio(anchoCm: 600),
          logo: logo,
        );
        expect(String.fromCharCodes(pdf.take(5)), '%PDF-');
      }
    });
  });

  group('imagen para WhatsApp', () {
    testWidgets('JPEG de 1080 px; el pie de la firma solo sin accesoWeb', (tester) async {
      final (conFirma, sinFirma) = (await tester.runAsync(() async {
        final g = ui.PictureRecorder();
        Canvas(g).drawRect(const Rect.fromLTWH(0, 0, 540, 360), Paint()..color = const Color(0xFFB79CED));
        final maqueta = await g.endRecording().toImage(540, 360);
        final a = await imagenWhatsapp(maqueta: maqueta, nombre: 'Negocio de prueba', accesoWeb: false);
        final b = await imagenWhatsapp(maqueta: maqueta, nombre: 'Negocio de prueba', accesoWeb: true, logo: Uint8List(3));
        maqueta.dispose();
        return (a, b);
      }))!;
      for (final j in [conFirma, sinFirma]) {
        expect(esJpeg(j), isTrue);
      }
      final a = im.decodeJpg(conFirma)!, b = im.decodeJpg(sinFirma)!;
      expect((a.width, a.height), (1080, disenoJpeg(540, 360, firma: true).total));
      expect((b.width, b.height), (1080, disenoJpeg(540, 360, firma: false).total));
      expect(a.height - b.height, 56);
      expect(disenoJpeg(540, 360, firma: true).maqueta, 720, reason: 'la maqueta completa, sin recortes');
    });
  });

  group('pantalla', () {
    Future<SalidaPdfFalsa> abrir(WidgetTester tester, {bool accesoWeb = false}) async {
      tester.view
        ..physicalSize = const Size(1080, 2340)
        ..devicePixelRatio = 2.75;
      addTearDown(tester.view.reset);
      final clientes = ClientesFalso([const Cliente(id: 'k1', nombre: 'Ana Vera', whatsapp: '+593991111111')]);
      final salida = SalidaPdfFalsa();
      final local = _LocalEnMemoria();
      await tester.pumpWidget(ProviderScope(
        overrides: [
          proveedorPerfilRepositorio.overrideWithValue(PerfilFalso(
              negocio: negocioPrueba(categorias: const ['Mobiliario'], rubro: 'Decoración', accesoWeb: accesoWeb))),
          proveedorCatalogoRepositorio.overrideWithValue(CatalogoFalso(const [silla, arco])),
          proveedorClientesRepositorio.overrideWithValue(clientes),
          proveedorEventosRepositorio.overrideWithValue(EventosFalso(null, clientes)),
          proveedorGastosRepositorio.overrideWithValue(GastosFalso()),
          proveedorRecordatoriosRepositorio.overrideWithValue(RecordatoriosFalso()),
          proveedorServicioNotificaciones.overrideWithValue(NotificacionesFalsas()),
          proveedorSalidaPdf.overrideWithValue(salida),
          proveedorAbrirMaquetaLocal.overrideWithValue((_) async => local),
        ],
        child: MaterialApp(theme: TemaEventa.claro, home: const PantallaPrincipal()),
      ));
      await tester.pumpAndSettle();
      await pulsar(tester, find.byKey(const ValueKey('destino-2')));
      await pulsar(tester, find.byKey(const ValueKey('cotizacion-maqueta')));
      await pulsar(tester, find.byKey(const ValueKey('maqueta-categoria-Mobiliario')));
      await pulsar(tester, find.byKey(const ValueKey('maqueta-articulo-arco')));
      return salida;
    }

    Future<void> compartir(WidgetTester tester, SalidaPdfFalsa salida) async {
      await tester.runAsync(() async {
        await tester.tap(find.byKey(const ValueKey('mensaje-enviar')));
        for (var i = 0; i < 80 && salida.archivos.isEmpty; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 100));
          await tester.pump();
        }
      });
      await tester.pumpAndSettle();
    }

    testWidgets('exporta la imagen JPEG para WhatsApp', (tester) async {
      final salida = await abrir(tester);
      await pulsar(tester, find.byKey(const ValueKey('maqueta-exportar')));
      await pulsar(tester, find.byKey(const ValueKey('exportar-jpeg')));
      await compartir(tester, salida);
      final (nombre, bytes, tipo, texto) = salida.archivos.single;
      expect((nombre.endsWith('.jpg'), tipo, esJpeg(bytes)), (true, 'image/jpeg', true));
      expect(im.decodeJpg(bytes)!.width, 1080);
      expect(texto, isNotEmpty);
    });

    testWidgets('el plano en PDF valida las medidas y se comparte', (tester) async {
      final salida = await abrir(tester, accesoWeb: true);
      await pulsar(tester, find.byKey(const ValueKey('maqueta-exportar')));
      await pulsar(tester, find.byKey(const ValueKey('exportar-pdf')));
      await tester.enterText(find.byKey(const ValueKey('medida-ancho')), '0,2');
      await pulsar(tester, find.byKey(const ValueKey('exportar-pdf-generar')));
      expect(find.byKey(const ValueKey('medida-error')), findsOneWidget);
      await tester.enterText(find.byKey(const ValueKey('medida-ancho')), '6,5');
      await tester.enterText(find.byKey(const ValueKey('medida-fondo')), '4');
      await pulsar(tester, find.byKey(const ValueKey('exportar-pdf-generar')));
      expect(find.byKey(const ValueKey('hoja-exportar')), findsNothing);
      await compartir(tester, salida);
      final (nombre, bytes, tipo, _) = salida.archivos.single;
      expect((nombre.endsWith('.pdf'), tipo), (true, 'application/pdf'));
      expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    });
  });
}
