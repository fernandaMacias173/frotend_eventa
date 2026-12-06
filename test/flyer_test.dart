import 'dart:typed_data';

import 'package:eventaflex/core/tema/tema_app.dart';
import 'package:eventaflex/core/utilidades/fechas.dart';
import 'package:eventaflex/datos/modelos/item_inventario.dart';
import 'package:eventaflex/datos/repositorios/portafolio_repositorio.dart';
import 'package:eventaflex/datos/servicios/salida_imagen.dart';
import 'package:eventaflex/funciones/catalogo/pantallas/pantalla_flyer.dart';
import 'package:eventaflex/funciones/catalogo/widgets/lienzo_flyer.dart';
import 'package:eventaflex/funciones/cotizador/proforma_pdf.dart';
import 'package:eventaflex/logica/apariencia.dart';
import 'package:eventaflex/logica/flyer.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'apoyo/eventos_falso.dart';
import 'apoyo/perfil_falso.dart';
import 'apoyo/portafolio_falso.dart';
import 'catalogo_test.dart' show pulsar;

/// Ancho y alto del PNG leídos de su cabecera IHDR.
(int, int) medidasPng(Uint8List b) {
  int u32(int i) => (b[i] << 24) | (b[i + 1] << 16) | (b[i + 2] << 8) | b[i + 3];
  return (u32(16), u32(20));
}

void main() {
  // Apariencia (temporada) se lee del teléfono: preferencias en memoria.
  setUp(() => SharedPreferences.setMockInitialValues({}));
  group('Reglas del flyer', () {
    test('sugiere la plantilla de temporada o la del rubro', () {
      expect(Flyers.sugerir(estilo: EstiloRubro.dulce, temporada: Temporada.navidad), PlantillaFlyer.temporada);
      expect(Flyers.sugerir(estilo: EstiloRubro.dulce), PlantillaFlyer.dulce);
      expect(Flyers.sugerir(estilo: EstiloRubro.calido), PlantillaFlyer.calido);
      expect(Flyers.sugerir(estilo: EstilosRubro.deRubro('Alquiler de carpas')), PlantillaFlyer.geometrico);
    });

    test('de 1 a 4 fotos: la quinta se rechaza y se puede quitar', () {
      var l = <String>[];
      for (final c in ['a', 'b', 'c', 'd']) {
        l = Flyers.alternar(l, c)!;
      }
      expect(Flyers.alternar(l, 'e'), isNull);
      expect(Flyers.alternar(l, 'b'), ['a', 'c', 'd']);
    });

    test('problemas: sin fotos, eslogan largo y aviso sin fechas', () {
      expect(Flyers.problema(fotos: 0, tipo: TipoAnuncio.promocion, eslogan: ''), 'Elige al menos 1 foto.');
      expect(Flyers.problema(fotos: 5, tipo: TipoAnuncio.promocion, eslogan: ''), isNotNull);
      expect(Flyers.problema(fotos: 1, tipo: TipoAnuncio.promocion, eslogan: 'x' * 61), 'Máximo 60 caracteres.');
      expect(Flyers.problema(fotos: 1, tipo: TipoAnuncio.aviso, eslogan: ''), 'Elige las fechas del aviso.');
      expect(Flyers.problema(fotos: 1, tipo: TipoAnuncio.aviso, eslogan: '', desde: '2026-12-20', hasta: '2026-12-10'), isNotNull);
      expect(Flyers.problema(fotos: 4, tipo: TipoAnuncio.aviso, eslogan: 'Hola', desde: '2026-12-20', hasta: '2026-12-31'), isNull);
    });

    test('texto de fechas, eslogan por defecto, líneas y archivo', () {
      expect(Flyers.textoFechas('2026-12-20', '2026-12-31'), 'Del 20 al 31 de diciembre');
      expect(Flyers.textoFechas('2026-12-28', '2027-01-03'), 'Del 28 de diciembre al 3 de enero');
      expect(Flyers.textoFechas('2026-12-20', '2026-12-20'), 'El 20 de diciembre');
      expect(Flyers.eslogan('  ', TipoAnuncio.agendaAbierta), 'Reserva tu fecha con anticipación');
      expect(Flyers.eslogan(' Dulces  momentos ', TipoAnuncio.promocion), 'Dulces momentos');
      const f = [
        FotoFlyer(id: '1', titulo: 'Torta', origen: OrigenFoto.producto),
        FotoFlyer(id: '2', titulo: 'torta', origen: OrigenFoto.portafolio),
        FotoFlyer(id: '3', titulo: 'Boda', origen: OrigenFoto.portafolio),
      ];
      expect(Flyers.lineas(f), ['Torta', 'Boda']);
      expect(Flyers.nombreArchivo('Dulces Ñaña & Co.'), 'flyer_dulces_nana_co.png');
      expect(f[0].clave == f[1].clave, isFalse);
    });
  });

  group('Lienzo del flyer', () {
    testWidgets('firma discreta, cinta, WhatsApp y servicios en todas las plantillas', (tester) async {
      for (final p in PlantillaFlyer.values) {
        await tester.pumpWidget(MaterialApp(
          home: Center(
            child: LienzoFlyer(
              plantilla: p,
              tipo: TipoAnuncio.aviso,
              nombreNegocio: 'Dulces Ana',
              telefono: '0991234567',
              eslogan: 'Endulzamos tus momentos',
              lineas: const ['Tortas', 'Bocaditos'],
              fotos: [pngPrueba, pngPrueba, pngPrueba],
              fechas: 'Del 20 al 31 de diciembre',
              temporada: Temporada.navidad,
            ),
          ),
        ));
        expect(find.text('Creado con EventaFlex'), findsOneWidget);
        expect(find.text('AVISO IMPORTANTE'), findsOneWidget);
        expect(find.text('WhatsApp 0991234567'), findsOneWidget);
        expect(find.text('Del 20 al 31 de diciembre'), findsOneWidget);
        expect(find.text('Bocaditos'), findsOneWidget);
        expect(find.text('DA'), findsOneWidget, reason: 'sin logo, iniciales del negocio (nunca el de EventaFlex)');
        expect(tester.takeException(), isNull, reason: 'sin desbordes en ${p.name}');
      }
    });
  });

  group('Pantalla del flyer', () {
    late SalidaImagenFalsa salida;

    Future<void> abrir(WidgetTester tester) async {
      salida = SalidaImagenFalsa();
      tester.view.physicalSize = const Size(1080, 2400);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(ProviderScope(
        overrides: [
          proveedorPortafolioRepositorio.overrideWithValue(
            PortafolioFalso([trabajo('a', 'Boda en jardín', 0), trabajo('b', 'XV años', 1)]),
          ),
          proveedorSalidaImagen.overrideWithValue(salida),
          proveedorSalidaPdf.overrideWithValue(SalidaPdfFalsa()),
        ],
        child: MaterialApp(
          theme: TemaEventa.claro,
          home: PantallaFlyer(
            negocio: negocioPrueba(),
            items: const [
              ItemInventario(id: 't', nombre: 'Torta tres leches', categoria: 'Tortas', precioCentavos: 2500,
                  fotoPath: 'https://res.cloudinary.com/gfbufvrk/image/upload/eventaflex/catalogo/u_cat_1.jpg'),
              ItemInventario(id: 's', nombre: 'Sin foto', categoria: 'Tortas', precioCentavos: 100),
            ],
          ),
        ),
      ));
      await tester.pumpAndSettle();
    }

    /// La lista es perezosa: se desplaza hasta que la foto exista.
    Future<void> elegir(WidgetTester tester, String clave) async {
      final f = find.byKey(ValueKey('foto-flyer-$clave'));
      await tester.scrollUntilVisible(f, 200, scrollable: find.byType(Scrollable).first);
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await tester.tap(find.byKey(ValueKey('foto-flyer-$clave')));
        await Future<void>.delayed(const Duration(milliseconds: 200));
      });
      await tester.pumpAndSettle();
    }

    testWidgets('sugiere la plantilla del rubro y no deja compartir sin fotos', (tester) async {
      await abrir(tester);
      // Repostería y Postres → Dulce, salvo que hoy haya temporada activa.
      final temporada = const Apariencia().temporadaPara(Fechas.ahora());
      final esperada = Flyers.sugerir(estilo: EstiloRubro.dulce, temporada: temporada);
      final chip = tester.widget<ChoiceChip>(find.byKey(ValueKey('plantilla-flyer-${esperada.name}')));
      expect(chip.selected, isTrue);
      expect(chip.avatar, isNotNull, reason: 'marcada como sugerida');
      expect(find.byKey(const ValueKey('plantilla-flyer-temporada')), temporada == null ? findsNothing : findsOneWidget);
      await tester.scrollUntilVisible(find.byKey(const ValueKey('foto-flyer-producto:t')), 200,
          scrollable: find.byType(Scrollable).first);
      expect(find.byKey(const ValueKey('foto-flyer-producto:s')), findsNothing, reason: 'sin foto no se ofrece');
      expect(tester.widget<FilledButton>(find.byKey(const ValueKey('compartir-flyer'))).onPressed, isNull);
      expect(find.text('Elige al menos 1 foto.'), findsOneWidget);
    });

    testWidgets('elige fotos de Portafolio y Productos y comparte un PNG 1080 × 1350', (tester) async {
      await abrir(tester);
      await elegir(tester, 'portafolio:a');
      await elegir(tester, 'producto:t');
      expect(find.text('Fotos (2 de 4)'), findsOneWidget);
      Future<Finder> ir(String clave, double paso) async {
        final f = find.byKey(ValueKey(clave));
        await tester.scrollUntilVisible(f, paso, scrollable: find.byType(Scrollable).first);
        return f;
      }

      await tester.enterText(await ir('eslogan-flyer', -200), 'Endulzamos tus momentos');
      await pulsar(tester, await ir('tipo-promocion', -200));
      await pulsar(tester, await ir('plantilla-flyer-floral', -200));
      await ir('lienzo-flyer', -200);
      expect(find.text('PROMOCIÓN'), findsOneWidget);
      expect(find.text('Endulzamos tus momentos'), findsWidgets);

      await tester.ensureVisible(find.byKey(const ValueKey('compartir-flyer')));
      await tester.runAsync(() async {
        await tester.tap(find.byKey(const ValueKey('compartir-flyer')));
        for (var i = 0; i < 50 && salida.compartidos.isEmpty; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 100));
          await tester.pump();
        }
      });
      await tester.pumpAndSettle();
      final (nombre, png, tipo) = salida.compartidos.single;
      expect((nombre, tipo), ('flyer_negocio_de_prueba.png', 'image/png'));
      expect(png.sublist(1, 4), 'PNG'.codeUnits);
      expect(medidasPng(png), (1080, 1350));
    });

    testWidgets('el aviso importante pide fechas antes de compartir', (tester) async {
      await abrir(tester);
      await elegir(tester, 'portafolio:b');
      await pulsar(tester, find.byKey(const ValueKey('tipo-aviso')));
      expect(find.byKey(const ValueKey('fechas-aviso')), findsOneWidget);
      expect(find.text('Elige las fechas del aviso.'), findsOneWidget);
      expect(tester.widget<FilledButton>(find.byKey(const ValueKey('compartir-flyer'))).onPressed, isNull);
    });
  });
}
