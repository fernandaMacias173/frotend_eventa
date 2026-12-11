import 'package:eventaflex/core/tema/tema_app.dart';
import 'dart:typed_data';

import 'package:eventaflex/datos/modelos/item_inventario.dart';
import 'package:eventaflex/datos/servicios/preparar_imagen.dart';
import 'package:eventaflex/logica/formato_imagen.dart';
import 'package:eventaflex/funciones/catalogo/pantallas/pantalla_item.dart';
import 'package:eventaflex/funciones/catalogo/widgets/collage_fotos.dart';
import 'package:eventaflex/funciones/catalogo/widgets/tarjeta_item.dart';
import 'package:eventaflex/logica/agenda_operativa.dart';
import 'package:eventaflex/logica/analisis_ventas.dart';
import 'package:eventaflex/logica/asistente/asistente.dart';
import 'package:eventaflex/logica/asistente/texto_hablado.dart';
import 'package:eventaflex/logica/catalogo.dart';
import 'package:eventaflex/logica/catalogo_pdf.dart';
import 'package:eventaflex/logica/cotizacion.dart';
import 'package:eventaflex/logica/rubros.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'asistente_negocio_test.dart' show negocio;

/// Mejoras previas a la sustentación (DERCAS v2.26): fotos de Combos,
/// Flexi (ventas y WhatsApp), voz limpia, venta cruzada y ticket promedio.
const _silla = LineaCotizacion(inventarioId: 'silla', nombre: 'Silla Tiffany', precioUnitarioCentavos: 300);
const _mesa = LineaCotizacion(inventarioId: 'mesa', nombre: 'Mesa redonda', precioUnitarioCentavos: 1500);
const _mantel = LineaCotizacion(inventarioId: 'mantel', nombre: 'Mantel blanco', precioUnitarioCentavos: 500);

const _url1 = 'https://res.cloudinary.com/gfbufvrk/image/upload/v1/eventaflex/catalogo/u_cat_1.jpg';
const _url2 = 'https://res.cloudinary.com/gfbufvrk/image/upload/v1/eventaflex/catalogo/u_cat_2.jpg';
const _url3 = 'https://res.cloudinary.com/gfbufvrk/image/upload/v1/eventaflex/catalogo/u_cat_3.jpg';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('Combos con hasta 3 fotos', () {
    test('solo la categoría Combos (en cualquier rubro) admite 3 fotos', () {
      expect(Catalogo.maxFotos('Combos'), 3);
      expect(Catalogo.maxFotos('Combos dulces'), 3);
      expect(Catalogo.maxFotos(' combos '), 3);
      // "Combo" o "Combos", sin importar mayúsculas ni espacios.
      for (final c in ['Combo', 'combo', ' COMBO ', 'Combos  dulces', '\tCombos\n']) {
        expect(Catalogo.esCombo(c), isTrue, reason: c);
      }
      expect(Catalogo.esCombo('Mesas'), isFalse);
      for (final c in ['Sillas', 'Paquetes', 'Tortas', '']) {
        expect(Catalogo.maxFotos(c), 1, reason: c);
      }
      for (final rubro in [...Rubros.sugerencias.keys, Rubros.otro, 'Quinta Los Almendros']) {
        expect(Rubros.categoriasSugeridas(rubro).any(Catalogo.esCombo), isTrue, reason: rubro);
      }
    });

    test('compatibilidad: fotoPath sigue siendo la principal y fotosExtra es opcional', () {
      final viejo = ItemInventario.desdeMapa('i', {'nombre': 'Silla', 'categoria': 'Sillas', 'precioCentavos': 300, 'fotoPath': _url1});
      expect(viejo.fotosExtra, isEmpty);
      expect(viejo.fotos, [_url1]);
      expect(viejo.camposEditables().containsKey('fotosExtra'), isFalse);

      final combo = ItemInventario.desdeMapa('c', {
        'nombre': 'Combo infantil', 'categoria': 'Combos', 'precioCentavos': 9000,
        'fotoPath': _url1, 'fotosExtra': [_url2, _url3],
      });
      expect(combo.fotos, [_url1, _url2, _url3]);
      expect(combo.camposEditables()['fotosExtra'], [_url2, _url3]);
      expect(combo.copiar(activo: false).fotosExtra, [_url2, _url3]);
      expect(combo.conStock(5).fotosExtra, [_url2, _url3]);
    });

    test('el PDF recibe las fotos extra solo si hay foto principal', () {
      const conFoto = ProductoCatalogo(id: 'c', nombre: 'Combo', categoria: 'Combos', precioCentavos: 100, fotoPath: _url1, fotosExtra: [_url2, _url3]);
      const sinFoto = ProductoCatalogo(id: 'd', nombre: 'Combo 2', categoria: 'Combos', precioCentavos: 100, fotosExtra: [_url2]);
      final fichas = FichasCatalogo.fichas(const [conFoto, sinFoto], const OpcionesCatalogo());
      expect(fichas.firstWhere((f) => f.id == 'c').fotosExtra, [_url2, _url3]);
      expect(fichas.firstWhere((f) => f.id == 'd').fotosExtra, isEmpty);
      expect(FichaCatalogo.claveExtra('c', 1), 'c#1');
    });

    Future<void> abrirItem(WidgetTester tester, ItemInventario? item, List<String> categorias) async {
      await tester.pumpWidget(ProviderScope(
        child: MaterialApp(theme: TemaEventa.claro, home: PantallaItem(categorias: categorias, item: item)),
      ));
      await tester.pumpAndSettle();
    }

    testWidgets('artículo normal: selector de 1 foto como siempre', (tester) async {
      await abrirItem(tester, null, const ['Sillas']);
      expect(find.text('Añadir foto (opcional)'), findsOneWidget);
      expect(find.byKey(const ValueKey('item-fotos-combo')), findsNothing);
    });

    testWidgets('Combos: collage editable y botón de hasta 3 fotos', (tester) async {
      const combo = ItemInventario(
        id: 'c', nombre: 'Combo infantil', categoria: 'Combos', precioCentavos: 9000,
        fotoPath: _url1, fotosExtra: [_url2],
      );
      await abrirItem(tester, combo, const ['Sillas']);
      expect(find.byKey(const ValueKey('item-collage')), findsOneWidget);
      expect(find.text('Agregar otra foto (2/3)'), findsOneWidget);
      // Quitar la principal: la segunda pasa a su lugar.
      await tester.tap(find.byKey(const ValueKey('quitar-foto-0')));
      await tester.pump();
      expect(find.text('Agregar otra foto (1/3)'), findsOneWidget);
      // Los huecos libres también sirven para sumar fotos.
      expect(find.byKey(const ValueKey('hueco-foto-1')), findsOneWidget);
      expect(find.byKey(const ValueKey('hueco-foto-2')), findsOneWidget);
    });

    testWidgets('combo con 3 fotos: botón "Combo completo" deshabilitado', (tester) async {
      const combo = ItemInventario(
        id: 'c', nombre: 'Combo', categoria: 'combo', precioCentavos: 100,
        fotoPath: _url1, fotosExtra: [_url2, _url3],
      );
      await abrirItem(tester, combo, const ['combo']);
      expect(find.text('Combo completo (3/3)'), findsOneWidget);
      expect(tester.widget<ButtonStyleButton>(find.byKey(const ValueKey('item-fotos-combo'))).onPressed, isNull);
      expect(find.byKey(const ValueKey('hueco-foto-2')), findsNothing);
    });

    testWidgets('"Combos" se ofrece aunque el perfil no la tenga', (tester) async {
      await abrirItem(tester, null, const ['Salones']);
      await tester.tap(find.byKey(const ValueKey('item-categoria')));
      await tester.pumpAndSettle();
      expect(find.text('Combos').last, findsOneWidget);
      await tester.tap(find.text('Combos').last);
      await tester.pumpAndSettle();
      expect(find.text('Agregar fotos (hasta 3)'), findsOneWidget);
    });

    testWidgets('la tarjeta del catálogo muestra el collage solo en Combos', (tester) async {
      Future<void> tarjeta(ItemInventario item) => tester.pumpWidget(ProviderScope(
            child: MaterialApp(
              theme: TemaEventa.claro,
              home: Scaffold(
                body: SizedBox(
                  width: 200,
                  child: TarjetaItem(item: item, vitrina: true, alEditar: () {}, alCambiarActivo: (_) {}, alEliminar: () {}),
                ),
              ),
            ),
          ));
      await tarjeta(const ItemInventario(
          id: 'c', nombre: 'Combo', categoria: 'Combos', precioCentavos: 100, fotoPath: _url1, fotosExtra: [_url2, _url3]));
      await tester.pump();
      expect(find.byType(CollageFotos), findsOneWidget);
      // Fotos extra en una categoría normal (dejó de ser combo): sin collage.
      await tarjeta(const ItemInventario(
          id: 's', nombre: 'Silla', categoria: 'Sillas', precioCentavos: 100, fotoPath: _url1, fotosExtra: [_url2]));
      await tester.pump();
      expect(find.byType(CollageFotos), findsNothing);
    });
  });

  group('Fotos del selector de Android (.heic, .avif, .jfif o sin extensión)', () {
    // Cabeceras reales de cada formato (primeros bytes).
    final jpg = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 0, 0x10, ...'JFIF'.codeUnits, 0]);
    final png = Uint8List.fromList([0x89, ...'PNG'.codeUnits, 0x0D, 0x0A, 0x1A, 0x0A, 0, 0]);
    final webp = Uint8List.fromList([...'RIFF'.codeUnits, 0, 0, 0, 0, ...'WEBP'.codeUnits]);
    Uint8List ftyp(String marca) => Uint8List.fromList([0, 0, 0, 0x18, ...'ftyp'.codeUnits, ...marca.codeUnits, 0, 0, 0, 0]);
    // GIF de 1×1: el teléfono lo abre pero Cloudinary/las reglas no lo aceptan.
    final gif = Uint8List.fromList([
      0x47, 0x49, 0x46, 0x38, 0x39, 0x61, 1, 0, 1, 0, 0x80, 0, 0, 0xFF, 0xFF, 0xFF, 0, 0, 0, 0x21, 0xF9, 4, 1, 0, 0, 0, 0,
      0x2C, 0, 0, 0, 0, 1, 0, 1, 0, 0, 2, 2, 0x44, 1, 0, 0x3B,
    ]);

    test('el formato sale del contenido, no del nombre', () {
      expect(FormatoImagen.detectar(jpg), FormatoImagen.jpg);
      expect(FormatoImagen.detectar(png), FormatoImagen.png);
      expect(FormatoImagen.detectar(webp), FormatoImagen.webp);
      expect(FormatoImagen.detectar(ftyp('heic')), FormatoImagen.heic);
      expect(FormatoImagen.detectar(ftyp('mif1')), FormatoImagen.heic);
      expect(FormatoImagen.detectar(ftyp('avif')), FormatoImagen.avif);
      expect(FormatoImagen.detectar(gif), FormatoImagen.desconocido);
      expect(FormatoImagen.detectar(const []), FormatoImagen.desconocido);
      expect(FormatoImagen.nombreCon('IMG_20.heic', FormatoImagen.jpg), 'IMG_20.jpg');
      expect(FormatoImagen.nombreCon('foto.jfif', FormatoImagen.jpg), 'foto.jpg');
      expect(FormatoImagen.nombreCon('1000012345', FormatoImagen.jpg), '1000012345.jpg');
      expect(FormatoImagen.nombreCon('', FormatoImagen.png), 'foto.png');
    });

    test('un JPG con nombre .heic, .avif, .jfif o sin extensión se sube tal cual', () async {
      for (final nombre in ['a.heic', 'b.avif', 'c.jfif', '1000012345', 'd.JPEG']) {
        final r = (await prepararImagen(jpg, nombre, maxBytes: 1000000))!;
        expect(r.bytes, same(jpg));
        expect(r.nombre, endsWith('.jpg'), reason: nombre);
      }
      expect((await prepararImagen(webp, 'x.tmp', maxBytes: 1000000))!.nombre, 'x.webp');
    });

    testWidgets('lo que el teléfono abre pero no se puede subir se convierte a PNG', (tester) async {
      final r = await tester.runAsync(() => prepararImagen(gif, 'animada.gif', maxBytes: 1000000));
      expect(r, isNotNull);
      expect(FormatoImagen.detectar(r!.bytes), FormatoImagen.png);
      expect(r.nombre, 'animada.png');
      // Lo que no es imagen no se sube.
      final basura = await tester.runAsync(() => prepararImagen(Uint8List.fromList([1, 2, 3, 4]), 'x.jpg', maxBytes: 1000000));
      expect(basura, isNull);
    });
  });

  group('Voz de Flexi sin cortes', () {
    test('quita viñetas, emojis y Markdown; los montos se leen en dólares', () {
      expect(
        TextoHablado.limpiar('**Resumen** 😊\n- Cobrado: \$1.234,50\n- Gastos: \$20\n# Fin'),
        'Resumen.  Cobrado: 1.234,50 dólares. Gastos: 20 dólares. Fin.'.replaceAll('  ', ' '),
      );
      expect(TextoHablado.limpiar('Ana · 14/12 → listo…'), 'Ana, 14/12, listo.');
    });

    test('textos largos se parten en frases completas, nunca a media palabra', () {
      final largo = List.filled(400, 'Esta es una frase de prueba.').join(' ');
      final partes = TextoHablado.fragmentos(largo, maximo: 1000);
      expect(partes.length, greaterThan(1));
      for (final p in partes) {
        expect(p.length, lessThanOrEqualTo(1000));
        expect(p.endsWith('.'), isTrue);
      }
      expect(TextoHablado.fragmentos('Hola.'), ['Hola.']);
      expect(TextoHablado.fragmentos(' 😊 '), isEmpty);
    });
  });

  group('Análisis de ventas', () {
    final eventos = [
      VentaEvento(estado: EstadosEvento.confirmado, fechaClave: '2026-12-01', lineas: [_silla.con(cantidad: 50), _mesa.con(cantidad: 5)]),
      VentaEvento(estado: EstadosEvento.reservaParcial, fechaClave: '2026-12-08', lineas: [_silla.con(cantidad: 30), _mesa.con(cantidad: 2)]),
      VentaEvento(estado: EstadosEvento.finalizado, fechaClave: '2026-11-20', lineas: [_mantel.con(cantidad: 4)]),
      // No cuentan como venta.
      VentaEvento(estado: EstadosEvento.borrador, fechaClave: '2026-12-20', lineas: [_mantel.con(cantidad: 99)]),
      VentaEvento(estado: EstadosEvento.cancelado, fechaClave: '2026-11-02', lineas: [_mesa.con(cantidad: 99)]),
      VentaEvento(estado: EstadosEvento.enviado, fechaClave: '2026-11-10', lineas: [_silla.con(cantidad: 1)]),
    ];

    test('ranking por unidades e ingresos exactos al centavo', () {
      final r = AnalisisVentas.ranking(eventos);
      expect(r.first.nombre, 'Silla Tiffany');
      expect(r.first.unidades, 80);
      expect(r.first.ingresosCentavos, 24000);
      expect(r.first.eventos, 2);
      expect(r.firstWhere((v) => v.id == 'mesa').unidades, 7);
    });

    test('ticket promedio y tasa de cierre', () {
      // (22500 + 12000 + 2000) / 3 vendidos = 12166,67 → 12167 centavos.
      expect(AnalisisVentas.ticketPromedio(eventos), 12167);
      // 3 vendidas de 5 decididas (cancelada + enviada vencida); el borrador no cuenta.
      expect(AnalisisVentas.cierre(eventos, '2026-12-05'), (3, 5));
      expect(AnalisisVentas.ticketPromedio(const []), isNull);
    });

    test('venta cruzada: lo que suele ir junto, sin repetir ni ofrecer inactivos', () {
      const catalogo = [
        ArticuloVenta(id: 'silla', nombre: 'Silla Tiffany'),
        ArticuloVenta(id: 'mesa', nombre: 'Mesa redonda'),
        ArticuloVenta(id: 'mantel', nombre: 'Mantel blanco'),
        ArticuloVenta(id: 'combo', nombre: 'Combo fiesta', categoria: 'Combos'),
        ArticuloVenta(id: 'viejo', nombre: 'Carpa vieja', activo: false),
      ];
      final s = AnalisisVentas.complementos(elegidos: {'silla'}, eventos: eventos, catalogo: catalogo);
      expect(s.first, 'mesa');
      expect(s, isNot(contains('silla')));
      expect(s, isNot(contains('viejo')));
      expect(s, contains('combo'));
      expect(s.length, lessThanOrEqualTo(3));
      // Sin historial: primero los Combos.
      expect(AnalisisVentas.complementos(elegidos: {'mantel'}, eventos: const [], catalogo: catalogo), ['combo']);
      expect(AnalisisVentas.complementos(elegidos: const {}, eventos: eventos, catalogo: catalogo), isEmpty);
    });
  });

  group('Flexi: recomendaciones y mensajes de WhatsApp', () {
    test('"¿Qué se alquila más?" usa las ventas reales', () {
      final a = Asistente(negocio);
      final r = a.procesar('¿Qué se alquila más?');
      expect(r, isA<RespuestaInfo>());
      final lineas = (r as RespuestaInfo).lineas.join(' ');
      // Ana reservó 30 sillas y Luis 20 mesas; el borrador de Rosa no cuenta.
      expect(lineas, contains('Lo que más sale: Silla Tiffany (30 en 1 evento)'));
      expect(lineas, contains('ingresos'));
      for (final frase in ['¿qué me conviene promocionar?', 'recomiéndame algo', '¿cuál es lo más vendido?']) {
        expect(Asistente(negocio).procesar(frase), isA<RespuestaInfo>(), reason: frase);
      }
    });

    test('con Proteger Finanzas no muestra montos', () {
      final r = Asistente(() => negocio(protegidas: true)).procesar('¿Qué se alquila más?') as RespuestaInfo;
      expect(r.lineas.join(' '), isNot(contains(r'$')));
    });

    test('mensajes de seguimiento, saldo y entrega listos para WhatsApp', () {
      RespuestaWhatsapp msg(String frase) {
        final r = Asistente(negocio).procesar(frase);
        expect(r, isA<RespuestaWhatsapp>(), reason: '$frase → ${r.texto}');
        return r as RespuestaWhatsapp;
      }

      final seguimiento = msg('Mensaje de seguimiento para Rosa');
      expect(seguimiento.whatsapp, '+593993333333');
      expect(seguimiento.mensaje, contains('Hola Rosa'));
      expect(seguimiento.mensaje, contains('anticipo'));

      final saldo = msg('Recuérdale el saldo a Ana');
      expect(saldo.mensaje, contains(r'$60,00'));

      final entrega = msg('Confirma la entrega a Luis por WhatsApp');
      expect(entrega.mensaje, contains('Mesa redonda'));

      // Sin saldo pendiente: lo dice, no inventa un mensaje.
      expect(Asistente(negocio).procesar('recuérdale el saldo a Luis'), isA<RespuestaInfo>());
      // Cliente que no existe.
      expect(Asistente(negocio).procesar('mensaje de seguimiento para Pedro').texto, contains('No encontré'));
    });

    test('la cotización detallada lista artículos, total y cómo reservar', () {
      final m = MensajesWhatsapp.cotizacionDetallada(
        cliente: 'Ana Vera', negocio: 'Eventos Fer', fechaClave: '2026-12-12',
        lineas: [_silla.con(cantidad: 20), _mesa.con(cantidad: 2)], totalCentavos: 9000,
      );
      expect(m, startsWith('Hola Ana, te escribe Eventos Fer'));
      expect(m, contains('• 20 Silla Tiffany'));
      expect(m, contains(r'Total: $90,00'));
      expect(m, contains('anticipo'));
    });

    test('Flexi se presenta por su nombre', () {
      expect(AvisosVoz.saludo('Decoración'), contains('Soy Flexi'));
    });
  });
}
