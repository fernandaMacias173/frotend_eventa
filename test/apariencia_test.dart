import 'package:eventaflex/core/tema/colores.dart';
import 'package:eventaflex/core/tema/tema_app.dart';
import 'package:eventaflex/datos/modelos/cliente.dart';
import 'package:eventaflex/datos/repositorios/catalogo_repositorio.dart';
import 'package:eventaflex/datos/repositorios/clientes_repositorio.dart';
import 'package:eventaflex/datos/repositorios/eventos_repositorio.dart';
import 'package:eventaflex/datos/repositorios/gastos_repositorio.dart';
import 'package:eventaflex/datos/repositorios/perfil_repositorio.dart';
import 'package:eventaflex/datos/repositorios/recordatorios_repositorio.dart';
import 'package:eventaflex/datos/servicios/apariencia_servicio.dart';
import 'package:eventaflex/datos/servicios/notificaciones_servicio.dart';
import 'package:eventaflex/funciones/apariencia/pantallas/pantalla_apariencia.dart';
import 'package:eventaflex/funciones/apariencia/widgets/cabecera_viva.dart';
import 'package:eventaflex/funciones/cotizador/proforma_pdf.dart';
import 'package:eventaflex/funciones/dashboard/pantallas/pantalla_principal.dart';
import 'package:eventaflex/logica/apariencia.dart';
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

/// Preferencias en memoria: registra cada guardado.
class PreferenciasFalsas implements PreferenciasApariencia {
  PreferenciasFalsas([this.inicial = const Apariencia()]);
  Apariencia inicial;
  final guardadas = <Apariencia>[];

  @override
  Future<Apariencia> leer() async => inicial;

  @override
  Future<void> guardar(Apariencia a) async => guardadas.add(a);
}

/// Contraste WCAG entre dos colores opacos.
double contraste(Color a, Color b) {
  final (la, lb) = (a.computeLuminance(), b.computeLuminance());
  final (alto, bajo) = la > lb ? (la, lb) : (lb, la);
  return (alto + 0.05) / (bajo + 0.05);
}

void main() {
  group('Temporadas (DERCAS 19.5)', () {
    test('segundo domingo de mayo', () {
      expect(Temporadas.segundoDomingoMayo(2026), 10);
      expect(Temporadas.segundoDomingoMayo(2027), 9);
    });

    test('vigente según la fecha', () {
      expect(Temporadas.vigente('2026-12-05'), Temporada.navidad);
      expect(Temporadas.vigente('2026-12-31'), Temporada.navidad);
      expect(Temporadas.vigente('2027-02-01'), Temporada.sanValentin);
      expect(Temporadas.vigente('2027-02-14'), Temporada.sanValentin);
      expect(Temporadas.vigente('2027-02-15'), isNull);
      // Día de la Madre 2027: domingo 9 de mayo; la semana previa también.
      expect(Temporadas.vigente('2027-05-02'), isNull);
      expect(Temporadas.vigente('2027-05-03'), Temporada.diaMadre);
      expect(Temporadas.vigente('2027-05-09'), Temporada.diaMadre);
      expect(Temporadas.vigente('2027-05-10'), isNull);
      expect(Temporadas.vigente('2027-07-20'), isNull);
      expect(Temporadas.vigente('fecha-mala'), isNull);
    });

    test('sugerida por el mes aunque no esté vigente', () {
      expect(Temporadas.sugerida('2027-02-20'), Temporada.sanValentin);
      expect(Temporadas.sugerida('2027-05-20'), Temporada.diaMadre);
      expect(Temporadas.sugerida('2027-12-01'), Temporada.navidad);
      expect(Temporadas.sugerida('2027-08-01'), isNull);
    });

    test('elección manual y desactivar', () {
      const a = Apariencia(temporada: Temporada.sanValentin);
      expect(a.temporadaPara('2027-08-01'), Temporada.sanValentin);
      expect(const Apariencia().temporadaPara('2026-12-05'), Temporada.navidad);
      expect(const Apariencia(temporadaActiva: false).temporadaPara('2026-12-05'), isNull);
    });
  });

  group('Estilos de rubro', () {
    test('palabras clave sin importar tildes ni mayúsculas', () {
      expect(EstilosRubro.deRubro('Repostería y Postres'), EstiloRubro.dulce);
      expect(EstilosRubro.deRubro('SONIDO y Luces'), EstiloRubro.ritmo);
      expect(EstilosRubro.deRubro('Fotografía'), EstiloRubro.ritmo);
      expect(EstilosRubro.deRubro('Decoración de bodas'), EstiloRubro.floral);
      expect(EstilosRubro.deRubro('Alquiler de carpas'), EstiloRubro.geometrico);
      expect(EstilosRubro.deRubro('Catering'), EstiloRubro.calido);
      expect(EstilosRubro.deRubro(''), EstiloRubro.calido);
    });

    test('el estilo elegido manda sobre el rubro', () {
      expect(const Apariencia(estilo: EstiloRubro.geometrico).estiloPara('Repostería'), EstiloRubro.geometrico);
    });
  });

  group('Micrófono y preferencias', () {
    test('se acopla al borde más cercano y la altura se limita', () {
      expect(PosicionMicrofono.acoplarDerecha(10, 400, 56), isFalse);
      expect(PosicionMicrofono.acoplarDerecha(300, 400, 56), isTrue);
      expect(PosicionMicrofono.limitarAltura(-1), PosicionMicrofono.alturaMinima);
      expect(PosicionMicrofono.limitarAltura(3), PosicionMicrofono.alturaMaxima);
      expect(PosicionMicrofono.limitarAltura(double.nan), PosicionMicrofono.alturaMaxima);
    });

    test('ida y vuelta por mapa, tolerante a valores raros', () {
      const a = Apariencia(
        modo: ModoApariencia.oscuro, estilo: EstiloRubro.floral, temporadaActiva: false,
        temporada: Temporada.diaMadre, animaciones: false, micDerecha: true, micAltura: 0.4,
      );
      final b = Apariencia.desdeMapa(a.aMapa());
      expect(b.aMapa(), a.aMapa());
      final c = Apariencia.desdeMapa({'modo': 'morado', 'estilo': 3, 'micAltura': 'x', 'animaciones': 'si'});
      expect(c.aMapa(), const Apariencia().aMapa());
      // Una posición guardada antes de v2.17 (sin 'micV') vuelve al nuevo lugar inicial.
      final vieja = Apariencia.desdeMapa({'micDerecha': false, 'micAltura': 0.3});
      expect(vieja.micDerecha, PosicionMicrofono.derechaInicial);
      expect(vieja.micAltura, PosicionMicrofono.alturaInicial);
    });

    test('el controlador carga lo guardado y guarda cada cambio', () async {
      final prefs = PreferenciasFalsas(const Apariencia(modo: ModoApariencia.oscuro));
      final c = ProviderContainer(overrides: [proveedorPreferenciasApariencia.overrideWithValue(prefs)]);
      addTearDown(c.dispose);
      expect(c.read(proveedorApariencia).modo, ModoApariencia.sistema);
      await Future<void>.delayed(Duration.zero);
      expect(c.read(proveedorApariencia).modo, ModoApariencia.oscuro);
      await c.read(proveedorApariencia.notifier).elegirTemporada(Temporada.navidad);
      await c.read(proveedorApariencia.notifier).cambiarEstilo(EstiloRubro.ritmo);
      expect(prefs.guardadas.last.temporada, Temporada.navidad);
      expect(prefs.guardadas.last.estilo, EstiloRubro.ritmo);
      expect(prefs.guardadas.last.modo, ModoApariencia.oscuro);
    });

    test('un error al leer no rompe: quedan los valores por defecto', () async {
      final c = ProviderContainer(overrides: [proveedorPreferenciasApariencia.overrideWithValue(_PreferenciasRotas())]);
      addTearDown(c.dispose);
      c.read(proveedorApariencia);
      await Future<void>.delayed(Duration.zero);
      expect(c.read(proveedorApariencia).aMapa(), const Apariencia().aMapa());
    });
  });

  group('Temas claro y oscuro (solo paleta 19.3)', () {
    final paleta = {
      ColoresEventa.primario, ColoresEventa.secundario, ColoresEventa.terciario,
      ColoresEventa.fondo, ColoresEventa.superficie, ColoresEventa.ambar, ColoresEventa.coral,
    };
    for (final (nombre, tema) in [('claro', TemaEventa.claro), ('oscuro', TemaEventa.oscuro)]) {
      test('$nombre: colores de la paleta y contraste AA', () {
        final s = tema.colorScheme;
        for (final c in [s.primary, s.onPrimary, s.secondary, s.onSecondary, s.surface, s.onSurface, s.error, s.onError]) {
          expect(paleta, contains(c), reason: '$c no es de la paleta');
        }
        expect(paleta, contains(tema.scaffoldBackgroundColor));
        expect(contraste(s.primary, s.onPrimary), greaterThanOrEqualTo(4.5));
        expect(contraste(s.surface, s.onSurface), greaterThanOrEqualTo(4.5));
        expect(contraste(tema.scaffoldBackgroundColor, s.onSurface), greaterThanOrEqualTo(4.5));
      });
    }
    test('Lila fuerte no se usa en los temas', () {
      for (final tema in [TemaEventa.claro, TemaEventa.oscuro]) {
        final s = tema.colorScheme;
        expect([s.primary, s.secondary, s.tertiary, s.surface], isNot(contains(ColoresEventa.lilaFuerte)));
      }
    });
  });

  group('Pantallas', () {
    late PreferenciasFalsas prefs;

    Widget marco(Widget inicio, {Apariencia inicial = const Apariencia(modo: ModoApariencia.claro)}) {
      prefs = PreferenciasFalsas(inicial);
      return ProviderScope(
        overrides: [
          proveedorPreferenciasApariencia.overrideWithValue(prefs),
          proveedorPerfilRepositorio.overrideWithValue(PerfilFalso(negocio: negocioPrueba())),
          proveedorCatalogoRepositorio.overrideWithValue(CatalogoFalso(const [])),
          proveedorClientesRepositorio.overrideWithValue(
            ClientesFalso([const Cliente(id: 'k1', nombre: 'Ana Vera', whatsapp: '+593991111111')]),
          ),
          proveedorEventosRepositorio.overrideWithValue(EventosFalso()),
          proveedorGastosRepositorio.overrideWithValue(GastosFalso(const {})),
          proveedorRecordatoriosRepositorio.overrideWithValue(RecordatoriosFalso()),
          proveedorServicioNotificaciones.overrideWithValue(NotificacionesFalsas()),
          proveedorSalidaPdf.overrideWithValue(SalidaPdfFalsa()),
        ],
        child: Consumer(
          builder: (context, ref, _) => MaterialApp(
            theme: TemaEventa.claro,
            darkTheme: TemaEventa.oscuro,
            themeMode: switch (ref.watch(proveedorApariencia).modo) {
              ModoApariencia.claro => ThemeMode.light,
              ModoApariencia.oscuro => ThemeMode.dark,
              ModoApariencia.sistema => ThemeMode.system,
            },
            home: inicio,
          ),
        ),
      );
    }

    ProviderContainer contenedor(WidgetTester t) => ProviderScope.containerOf(t.element(find.byType(MaterialApp)));
    Brightness brillo(WidgetTester t) => Theme.of(t.element(find.byType(Scaffold).first)).brightness;

    testWidgets('las 5 pestañas se dibujan en modo oscuro sin errores', (tester) async {
      await tester.pumpWidget(marco(const PantallaPrincipal(), inicial: const Apariencia(modo: ModoApariencia.oscuro)));
      await tester.pumpAndSettle();
      expect(brillo(tester), Brightness.dark);
      expect(find.byKey(const ValueKey('cabecera-viva')), findsOneWidget);
      for (var i = 0; i < 5; i++) {
        await pulsar(tester, find.byKey(ValueKey('destino-$i')));
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('Sol/Luna cambia el modo y lo guarda', (tester) async {
      await tester.pumpWidget(marco(const PantallaPrincipal()));
      await tester.pumpAndSettle();
      expect(brillo(tester), Brightness.light);
      await pulsar(tester, find.byKey(const ValueKey('cambiar-modo')));
      expect(brillo(tester), Brightness.dark);
      expect(prefs.guardadas.last.modo, ModoApariencia.oscuro);
      await pulsar(tester, find.byKey(const ValueKey('cambiar-modo')));
      expect(brillo(tester), Brightness.light);
    });

    testWidgets('guía de la sección', (tester) async {
      await tester.pumpWidget(marco(const PantallaPrincipal()));
      await tester.pumpAndSettle();
      await pulsar(tester, find.byKey(const ValueKey('guia-seccion')));
      expect(find.byKey(const ValueKey('texto-guia')), findsOneWidget);
      await pulsar(tester, find.text('Entendido'));
      expect(find.byKey(const ValueKey('texto-guia')), findsNothing);
    });

    testWidgets('el micrófono empieza abajo a la derecha, se arrastra, se acopla y se guarda', (tester) async {
      await tester.pumpWidget(marco(const PantallaPrincipal()));
      await tester.pumpAndSettle();
      final mic = find.byKey(const ValueKey('abrir-asistente'));
      final antes = tester.getCenter(mic);
      final ancho = tester.view.physicalSize.width / tester.view.devicePixelRatio;
      // Lugar inicial (v2.17): abajo a la derecha, encima de la barra.
      expect(antes.dx, greaterThan(ancho / 2));
      final barra = tester.getTopLeft(find.byKey(const ValueKey('destino-0')));
      expect(tester.getBottomLeft(mic).dy, lessThanOrEqualTo(barra.dy));
      await tester.drag(mic, Offset(-ancho * 0.6, -150));
      await tester.pumpAndSettle();
      final a = contenedor(tester).read(proveedorApariencia);
      expect(a.micDerecha, isFalse);
      expect(a.micAltura, lessThan(PosicionMicrofono.alturaMaxima));
      expect(prefs.guardadas.last.micDerecha, isFalse);
      final despues = tester.getCenter(mic);
      expect(despues.dx, lessThan(ancho / 2));
      expect(despues.dy, lessThan(antes.dy));
      // Sigue abriendo el asistente con un toque.
      expect(tester.widget<FloatingActionButton>(mic).onPressed, isNotNull);
    });

    testWidgets('Apariencia: modo, estilo, temporada y animaciones', (tester) async {
      await tester.pumpWidget(marco(const PantallaApariencia()));
      await tester.pumpAndSettle();
      expect(find.textContaining('Sugerido para "Repostería'), findsOneWidget);
      await pulsar(tester, find.byKey(const ValueKey('modo-oscuro')));
      expect(brillo(tester), Brightness.dark);
      await pulsar(tester, find.byKey(const ValueKey('estilo-geometrico')));
      expect(prefs.guardadas.last.estilo, EstiloRubro.geometrico);
      await tester.ensureVisible(find.byKey(const ValueKey('temporada-diaMadre')));
      await pulsar(tester, find.byKey(const ValueKey('temporada-diaMadre')));
      expect(prefs.guardadas.last.temporada, Temporada.diaMadre);
      await tester.ensureVisible(find.byKey(const ValueKey('temporada-activa')));
      await pulsar(tester, find.byKey(const ValueKey('temporada-activa')));
      expect(prefs.guardadas.last.temporadaActiva, isFalse);
      expect(find.byKey(const ValueKey('temporada-diaMadre')), findsNothing);
      await tester.ensureVisible(find.byKey(const ValueKey('animaciones-fondo')));
      await pulsar(tester, find.byKey(const ValueKey('animaciones-fondo')));
      expect(prefs.guardadas.last.animaciones, isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('detalle de temporada en la cabecera, sin él si se desactiva', (tester) async {
      Widget cabecera() => const Scaffold(body: CabeceraViva(nombre: 'Dulce Ana', rubro: 'Repostería', hoy: '2026-12-05'));
      await tester.pumpWidget(marco(cabecera()));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('detalle-temporada')), findsOneWidget);
      expect(find.text('Felices fiestas'), findsOneWidget);
      expect(find.byKey(const ValueKey('escena-viva')), findsOneWidget);
      await contenedor(tester).read(proveedorApariencia.notifier).activarTemporada(false);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('detalle-temporada')), findsNothing);
    });
  });
}

class _PreferenciasRotas implements PreferenciasApariencia {
  @override
  Future<Apariencia> leer() => Future.error(Exception('sin almacenamiento'));

  @override
  Future<void> guardar(Apariencia a) => Future.error(Exception('sin almacenamiento'));
}
