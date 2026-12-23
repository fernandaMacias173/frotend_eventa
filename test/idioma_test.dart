// Idioma de la interfaz (DERCAS 19.8, v2.32): Español (Ecuador) por defecto,
// Inglés o "Igual que el teléfono"; guardado solo en el dispositivo.
import 'package:eventaflex/core/idioma.dart';
import 'package:eventaflex/core/tema/tema_app.dart';
import 'package:eventaflex/core/utilidades/dinero.dart';
import 'package:eventaflex/core/utilidades/fechas.dart';
import 'package:eventaflex/datos/repositorios/perfil_repositorio.dart';
import 'package:eventaflex/datos/servicios/apariencia_servicio.dart';
import 'package:eventaflex/funciones/apariencia/pantallas/pantalla_apariencia.dart';
import 'package:eventaflex/logica/apariencia.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'apoyo/perfil_falso.dart';
import 'catalogo_test.dart' show pulsar;

/// La misma configuración de idiomas que usan main.dart y main_web.dart.
class _App extends ConsumerWidget {
  const _App();
  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp(
        theme: TemaEventa.claro,
        locale: ref.watch(proveedorIdioma),
        localizationsDelegates: delegadosIdioma,
        supportedLocales: idiomasSoportados,
        home: const PantallaApariencia(),
      );
}

Future<void> _abrir(WidgetTester tester, {Map<String, Object> guardado = const {}}) async {
  SharedPreferences.setMockInitialValues(guardado);
  tester.view
    ..physicalSize = const Size(800, 2400)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    overrides: [proveedorPerfilRepositorio.overrideWithValue(PerfilFalso(negocio: negocioPrueba()))],
    child: const _App(),
  ));
  await tester.pumpAndSettle();
}

void main() {
  tearDown(() => IdiomaActual.usar('es'));

  group('Elección del idioma', () {
    test('"Igual que el teléfono" usa inglés solo si el dispositivo está en inglés', () {
      expect(IdiomaApp.sistema.codigo('en'), 'en');
      expect(IdiomaApp.sistema.codigo('EN'), 'en');
      expect(IdiomaApp.sistema.codigo('es'), 'es');
      expect(IdiomaApp.sistema.codigo('fr'), 'es');
      expect(IdiomaApp.en.codigo('es'), 'en');
      expect(IdiomaApp.es.codigo('en'), 'es');
    });

    test('se guarda como apariencia.idioma; sin valor o desconocido, español', () {
      expect(const Apariencia().idioma, IdiomaApp.es);
      expect(const Apariencia(idioma: IdiomaApp.en).aMapa()['idioma'], 'en');
      expect(Apariencia.desdeMapa({'idioma': 'sistema'}).idioma, IdiomaApp.sistema);
      expect(Apariencia.desdeMapa({}).idioma, IdiomaApp.es);
      expect(Apariencia.desdeMapa({'idioma': 'fr'}).idioma, IdiomaApp.es);
    });
  });

  group('Dinero y fechas', () {
    test('español: sin cambios', () {
      expect(Dinero.formatear(123456), r'$1.234,56');
      expect(Dinero.aCentavos('1.234,56'), 123456);
      expect(Fechas.larga('2027-03-15'), '15 de marzo de 2027');
      expect(Fechas.conDiaSemana('2026-12-12'), 'Sábado 12 de diciembre');
    });

    test(r'inglés: $25.50 y fechas en inglés; el valor guardado no cambia', () {
      IdiomaActual.usar('en');
      expect(Dinero.formatear(2550), r'$25.50');
      expect(Dinero.formatear(-123456), r'-$1,234.56');
      expect(Dinero.aCentavos('1,234.56'), 123456);
      expect(Dinero.aCentavos(r'$ 25.5'), 2550);
      expect(Dinero.aCentavos('25,50'), isNull);
      expect(Dinero.aTextoEditable(123456), '1,234.56');
      expect(Fechas.larga('2027-03-15'), 'March 15, 2027');
      expect(Fechas.conDiaSemana('2026-12-12'), 'Saturday, December 12');
      expect(Fechas.nombreMes(12), 'December');
      expect(Fechas.inicialDia(DateTime.monday), 'M');
      expect(Fechas.fechaClave(DateTime.utc(2026, 12, 16, 4, 30)), '2026-12-15', reason: 'la zona horaria no cambia');
    });
  });

  group('Selector en Apariencia', () {
    testWidgets('reemplaza al botón del micrófono y cambia el idioma al instante', (tester) async {
      await _abrir(tester);
      expect(find.text('Apariencia'), findsOneWidget);
      expect(find.byKey(const ValueKey('restablecer-microfono')), findsNothing);
      expect(find.text('Devolver el micrófono a su lugar'), findsNothing);
      for (final i in IdiomaApp.values) {
        expect(find.byKey(ValueKey('idioma-${i.name}')), findsOneWidget);
      }

      await pulsar(tester, find.byKey(const ValueKey('idioma-en')));
      expect(find.text('Appearance'), findsOneWidget);
      expect(find.text('Language'), findsOneWidget);
      expect(find.text('Same as phone'), findsOneWidget);
      expect(Dinero.formatear(2550), r'$25.50');
      expect((await SharedPreferences.getInstance()).getString('apariencia.idioma'), 'en');

      await pulsar(tester, find.byKey(const ValueKey('idioma-es')));
      expect(find.text('Apariencia'), findsOneWidget);
      expect(Dinero.formatear(2550), r'$25,50');
    });

    testWidgets('el idioma guardado se conserva al reabrir la app', (tester) async {
      await _abrir(tester, guardado: {'apariencia.idioma': 'en'});
      expect(find.text('Appearance'), findsOneWidget);
    });

    testWidgets('"Igual que el teléfono" sigue el idioma del dispositivo', (tester) async {
      tester.platformDispatcher.localeTestValue = const Locale('en', 'US');
      addTearDown(tester.platformDispatcher.clearLocaleTestValue);
      await _abrir(tester, guardado: {'apariencia.idioma': 'sistema'});
      expect(find.text('Appearance'), findsOneWidget);
    });

    testWidgets('"Igual que el teléfono" con el dispositivo en otro idioma: español', (tester) async {
      tester.platformDispatcher.localeTestValue = const Locale('fr');
      addTearDown(tester.platformDispatcher.clearLocaleTestValue);
      await _abrir(tester, guardado: {'apariencia.idioma': 'sistema'});
      expect(find.text('Apariencia'), findsOneWidget);
    });
  });
}
