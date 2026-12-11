import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:eventaflex/funciones/catalogo/pdf/catalogo_pdf.dart';
import 'package:eventaflex/logica/apariencia.dart';
import 'package:eventaflex/logica/catalogo_pdf.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';

import 'apoyo/perfil_falso.dart';
import 'apoyo/portafolio_falso.dart';


const _productos = [
  ProductoCatalogo(id: 'p1', nombre: 'Torta de chocolate', categoria: 'Pastelería', precioCentavos: 2550,
      descripcion: 'Bizcocho húmedo con ganache, para 20 porciones.', fotoPath: 'https://x/torta.jpg'),
  ProductoCatalogo(id: 'p2', nombre: 'Mesa redonda', categoria: 'Mobiliario', precioCentavos: 1500, reglaCobro: 'dia'),
  ProductoCatalogo(id: 'p3', nombre: 'Cupcakes', categoria: 'Pastelería', precioCentavos: 150),
  ProductoCatalogo(id: 'p4', nombre: 'Sonido DJ', categoria: 'Música', precioCentavos: 4000, reglaCobro: 'hora'),
  ProductoCatalogo(id: 'p5', nombre: 'Carpa vieja', categoria: 'Mobiliario', precioCentavos: 900, activo: false),
];

int _paginas(Uint8List b) => RegExp('/Type\\s*/Page[^s]').allMatches(latin1.decode(b)).length;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // Un PNG real del proyecto como foto de producto (solo en la prueba).
  late Uint8List png;
  setUpAll(() async => png = (await rootBundle.load('assets/logo/logo_eventaflex.png')).buffer.asUint8List());

  group('Selección y contenido (lógica pura)', () {
    test('todo el catálogo activo: excluye inactivos y ordena por categoría y nombre', () {
      final f = FichasCatalogo.fichas(_productos, const OpcionesCatalogo());
      expect(f.map((e) => e.id), ['p2', 'p4', 'p3', 'p1']);
    });

    test('selección personalizada: solo los marcados y nunca un inactivo', () {
      final f = FichasCatalogo.fichas(_productos, const OpcionesCatalogo(seleccion: {'p1', 'p4', 'p5'}));
      expect(f.map((e) => e.id), ['p4', 'p1']);
    });

    test('con precios usa el formato del catálogo; sin precios no hay precio', () {
      final con = FichasCatalogo.fichas(_productos, const OpcionesCatalogo());
      expect(con.map((e) => e.precio), [r'$15,00 / día', r'$40,00 / hora', r'$1,50 c/u', r'$25,50 c/u']);
      final sin = FichasCatalogo.fichas(_productos, const OpcionesCatalogo(mostrarPrecios: false));
      expect(sin.every((e) => e.precio == null), isTrue);
    });

    test('título, descripción breve, archivo y marcador por categoría', () {
      expect(CatalogoPdfReglas.titulo('  '), 'Catálogo de productos y servicios');
      expect(CatalogoPdfReglas.titulo(' Propuesta para Boda '), 'Propuesta para Boda');
      expect(CatalogoPdfReglas.validarTitulo('x' * 61), isNotNull);
      final larga = FichasCatalogo.breve('palabra ' * 30);
      expect(larga.length, lessThanOrEqualTo(FichasCatalogo.maxDescripcion + 1));
      expect(larga, endsWith('…'));
      expect(CatalogoPdfReglas.nombreArchivo('Dulces Ñaña & Cía.'), 'catalogo_dulces_nana_cia.pdf');
      expect(CatalogoPdfReglas.marcador('Pastelería'), TipoMarcador.pastel);
      expect(CatalogoPdfReglas.marcador('Alquiler de sillas'), TipoMarcador.mobiliario);
      expect(CatalogoPdfReglas.marcador('Música en vivo'), TipoMarcador.musica);
      expect(CatalogoPdfReglas.marcador('Otros'), TipoMarcador.fiesta);
    });
  });

  group('PDF válido', () {
    Future<Uint8List> generar(OpcionesCatalogo o, {Map<String, Uint8List> fotos = const {}, Uint8List? logo}) =>
        CatalogoPdf.generar(
          negocio: negocioPrueba(),
          fichas: FichasCatalogo.fichas(_productos, o),
          opciones: o,
          hoy: '2026-12-05',
          logo: logo,
          fotos: fotos,
        );

    for (final plantilla in PlantillaCatalogo.values) {
      test('${plantilla.nombre}: encabezado + productos, con y sin precios, en menos de 3 s', () async {
        final reloj = Stopwatch()..start();
        final con = await generar(OpcionesCatalogo(plantilla: plantilla, titulo: 'Propuesta para Boda'),
            fotos: {'p1': png});
        final sin = await generar(OpcionesCatalogo(plantilla: plantilla, mostrarPrecios: false));
        reloj.stop();
        for (final b in [con, sin]) {
          expect(String.fromCharCodes(b.take(5)), '%PDF-');
          // v2.26: sin hoja de portada aparte; 4 productos caben en una hoja.
          expect(_paginas(b), greaterThanOrEqualTo(1));
        }
        expect(reloj.elapsedMilliseconds, lessThan(3000));
        final salida = Platform.environment['CATALOGO_PDF_SALIDA'];
        if (salida != null) File('$salida/${plantilla.name}.pdf').writeAsBytesSync(con);
      });
    }

    test('v2.26: 6 productos (3 filas de 2) caben en la primera hoja; el 7.º pasa a la siguiente', () async {
      List<ProductoCatalogo> n(int c) => [
            for (var i = 0; i < c; i++)
              ProductoCatalogo(id: 'k$i', nombre: 'Producto con nombre largo $i', categoria: 'Decoración',
                  precioCentavos: 1000 + i, descripcion: 'Descripción de prueba ' * 8),
          ];
      for (final plantilla in [PlantillaCatalogo.editorialMenta, PlantillaCatalogo.festivaCoral, PlantillaCatalogo.temporadaFestividades]) {
        Future<int> paginas(int c) async {
          final o = OpcionesCatalogo(plantilla: plantilla);
          return _paginas(await CatalogoPdf.generar(
              negocio: negocioPrueba(), fichas: FichasCatalogo.fichas(n(c), o), opciones: o, hoy: '2026-12-11'));
        }
        expect(await paginas(6), 1, reason: plantilla.nombre);
        expect(await paginas(7), 2, reason: plantilla.nombre);
      }
    });

    test('selección parcial genera menos páginas que un catálogo grande', () async {
      final muchos = [
        for (var i = 0; i < 30; i++)
          ProductoCatalogo(id: 'm$i', nombre: 'Producto $i', categoria: 'Decoración', precioCentavos: 100 * i),
      ];
      Future<int> paginas(Set<String>? sel) async {
        final o = OpcionesCatalogo(seleccion: sel);
        return _paginas(await CatalogoPdf.generar(
            negocio: negocioPrueba(), fichas: FichasCatalogo.fichas(muchos, o), opciones: o, hoy: '2026-12-05'));
      }

      final todo = await paginas(null);
      final dos = await paginas({'m1', 'm2'});
      expect(dos, 1, reason: 'v2.26: el encabezado y 2 tarjetas caben en una sola hoja');
      expect(todo, greaterThan(dos));
    });

    test('una foto o un logo dañados no impiden el catálogo (marcador de categoría)', () async {
      final b = await generar(const OpcionesCatalogo(),
          fotos: {'p1': Uint8List.fromList([0xFF, 0xD8, 0xFF, 1, 2, 3, 4, 5, 6])},
          logo: Uint8List.fromList(List.filled(10, 7)));
      expect(String.fromCharCodes(b.take(5)), '%PDF-');
      // Foto dañada y logo válido: se conserva el logo.
      final conLogo = await generar(const OpcionesCatalogo(),
          fotos: {'p1': Uint8List.fromList([0xFF, 0xD8, 0xFF, 1, 2, 3, 4, 5, 6])}, logo: png);
      expect(String.fromCharCodes(conLogo.take(5)), '%PDF-');
      expect(latin1.decode(conLogo).contains('/Subtype /Image') || latin1.decode(conLogo).contains('/Subtype/Image'), isTrue);
    });
  });

  group('Portafolio y plantilla de temporada (v2.15)', () {
    test('TrabajoPdf: orden del dueño, máximo 12 y detalle con fecha larga', () {
      final muchos = [for (var i = 0; i < 15; i++) trabajo('t$i', 'Trabajo $i', 14 - i, fecha: i == 14 ? '2026-03-15' : '')];
      final r = TrabajoPdf.de(muchos);
      expect(r, hasLength(CatalogoPdfReglas.maxTrabajos));
      expect(r.first.id, 't14', reason: 'el de orden 0 va primero');
      expect(r.first.detalle, 'Bodas · 15 de marzo de 2026');
      expect(r[1].detalle, 'Bodas');
    });

    test('incluir el portafolio agrega páginas; solo con trabajos también se genera', () async {
      final trabajos = TrabajoPdf.de([for (var i = 0; i < 8; i++) trabajo('t$i', 'Trabajo $i', i)]);
      final fotos = {for (final t in trabajos) t.id: png};
      Future<Uint8List> pdf(OpcionesCatalogo o, List<ProductoCatalogo> productos) => CatalogoPdf.generar(
            negocio: negocioPrueba(),
            fichas: FichasCatalogo.fichas(productos, o),
            opciones: o,
            hoy: '2026-12-05',
            trabajos: trabajos,
            fotosTrabajos: fotos,
          );
      for (final plantilla in PlantillaCatalogo.values) {
        final sin = await pdf(OpcionesCatalogo(plantilla: plantilla), _productos);
        final con = await pdf(OpcionesCatalogo(plantilla: plantilla, incluirPortafolio: true), _productos);
        expect(_paginas(con), greaterThan(_paginas(sin)), reason: plantilla.nombre);
        final soloTrabajos = await pdf(OpcionesCatalogo(plantilla: plantilla, incluirPortafolio: true), const []);
        expect(String.fromCharCodes(soloTrabajos.take(5)), '%PDF-');
      }
    });

    test('Temporada y Festividades: cada festividad y sin festividad, en menos de 3 s', () async {
      for (final t in [...Temporada.values, null]) {
        final o = OpcionesCatalogo(plantilla: PlantillaCatalogo.temporadaFestividades, temporada: t);
        final reloj = Stopwatch()..start();
        final b = await CatalogoPdf.generar(
            negocio: negocioPrueba(), fichas: FichasCatalogo.fichas(_productos, o), opciones: o, hoy: '2026-12-05', logo: png);
        expect(reloj.elapsedMilliseconds, lessThan(3000));
        expect(_paginas(b), greaterThanOrEqualTo(1), reason: '${t?.nombre}');
      }
    });
  });
}
