// Navegación y Dashboard en español e inglés (DERCAS 19.8, v2.32).
import 'package:eventaflex/core/idioma.dart';
import 'package:eventaflex/core/tema/tema_app.dart';
import 'package:eventaflex/datos/repositorios/catalogo_repositorio.dart';
import 'package:eventaflex/datos/repositorios/clientes_repositorio.dart';
import 'package:eventaflex/datos/repositorios/eventos_repositorio.dart';
import 'package:eventaflex/datos/repositorios/gastos_repositorio.dart';
import 'package:eventaflex/datos/repositorios/logo_repositorio.dart';
import 'package:eventaflex/datos/repositorios/perfil_repositorio.dart';
import 'package:eventaflex/datos/repositorios/recordatorios_repositorio.dart';
import 'package:eventaflex/datos/servicios/apariencia_servicio.dart';
import 'package:eventaflex/datos/servicios/notificaciones_servicio.dart';
import 'package:eventaflex/funciones/cotizador/proforma_pdf.dart';
import 'package:eventaflex/funciones/dashboard/pantallas/pantalla_principal.dart';
import 'package:eventaflex/funciones/dashboard/widgets/textos_dashboard.dart';
import 'package:eventaflex/l10n/textos.dart';
import 'package:eventaflex/logica/alertas.dart';
import 'package:eventaflex/logica/conexion.dart';
import 'package:eventaflex/logica/cotizacion.dart';
import 'package:eventaflex/logica/plan_notificaciones.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'apoyo/catalogo_falso.dart';
import 'apoyo/clientes_falso.dart';
import 'apoyo/eventos_falso.dart';
import 'apoyo/gastos_falso.dart';
import 'apoyo/perfil_falso.dart';
import 'apoyo/recordatorios_falso.dart';

const _hoy = '2026-12-05';
final _es = lookupTextos(const Locale('es'));
final _en = lookupTextos(const Locale('en'));

EventoAviso _ev(String id, String fecha, {int saldo = 0, List<LineaCotizacion> lineas = const []}) => EventoAviso(
      ocupacion: OcupacionEvento(
        id: id,
        fechaClave: fecha,
        estado: saldo > 0 ? EstadosEvento.reservaParcial : EstadosEvento.confirmado,
        lineas: lineas,
      ),
      cliente: 'Ana $id',
      saldoCentavos: saldo,
    );

LineaCotizacion _linea(String id, String control, int cantidad) => LineaCotizacion(
      inventarioId: id, nombre: id, cantidad: cantidad, duracion: 1,
      precioUnitarioCentavos: 100, reglaCobro: 'unidad', control: control,
    );

/// Una alerta de cada tipo.
List<Alerta> _todas() => Alertas.calcular(
      eventos: [
        _ev('a', '2026-12-10', lineas: [_linea('carpa', 'stock', 11)]),
        _ev('t1', '2026-12-20', lineas: [_linea('torta', 'produccion', 1)]),
        _ev('t2', '2026-12-20', lineas: [_linea('torta', 'produccion', 1)]),
        _ev('c', '2026-12-08', saldo: 5050),
        _ev('p', '2026-12-06'),
      ],
      recordatorios: [
        TareaAviso(id: 'h', titulo: 'Comprar globos', fechaHora: DateTime.utc(2026, 12, 5, 20), completado: false, eventoId: ''),
        TareaAviso(id: 'v', titulo: 'Llamar al DJ', fechaHora: DateTime.utc(2026, 12, 3, 15), completado: false, eventoId: ''),
      ],
      stockTotales: const {'carpa': 10},
      nombres: const {'carpa': 'Carpa'},
      limiteProduccionDiario: 1,
      hoy: _hoy,
    );

Future<void> _abrir(WidgetTester tester, String idioma) async {
  SharedPreferences.setMockInitialValues({'apariencia.idioma': idioma});
  tester.view
    ..physicalSize = const Size(420, 900)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      proveedorPerfilRepositorio.overrideWithValue(PerfilFalso(negocio: negocioPrueba())),
      proveedorLogoRepositorio.overrideWithValue(LogoFalso()),
      proveedorCatalogoRepositorio.overrideWithValue(CatalogoFalso()),
      proveedorClientesRepositorio.overrideWithValue(ClientesFalso()),
      proveedorEventosRepositorio.overrideWithValue(EventosFalso()),
      proveedorGastosRepositorio.overrideWithValue(GastosFalso()),
      proveedorRecordatoriosRepositorio.overrideWithValue(RecordatoriosFalso()),
      proveedorServicioNotificaciones.overrideWithValue(NotificacionesFalsas()),
      proveedorSalidaPdf.overrideWithValue(SalidaPdfFalsa()),
    ],
    child: Consumer(
      builder: (context, ref, _) => MaterialApp(
        theme: TemaEventa.claro,
        locale: ref.watch(proveedorIdioma),
        localizationsDelegates: delegadosIdioma,
        supportedLocales: idiomasSoportados,
        home: const PantallaPrincipal(),
      ),
    ),
  ));
  await tester.pumpAndSettle();
}

Finder _texto(String s) => find.text(s, skipOffstage: false);

void main() {
  tearDown(() => IdiomaActual.usar('es'));

  group('Textos armados en la interfaz', () {
    test('en español coinciden con los de la lógica (mismo texto que antes)', () {
      final alertas = _todas();
      expect(alertas.map((a) => a.tipo).toSet(), TipoAlerta.values.toSet(), reason: 'cubre todos los tipos');
      for (final a in alertas) {
        expect(textoAlerta(_es, a, _hoy), (a.titulo, a.detalle));
      }
      for (final e in EstadoConexion.values) {
        expect(mensajeConexion(_es, e), e.mensaje);
      }
      expect(sugerenciasRecordatorio(_es), ValidacionRecordatorio.sugerencias);
      for (final v in ['', '  ', 'x' * 101, 'Comprar insumos']) {
        expect(validarRecordatorio(_es, v), ValidacionRecordatorio.titulo(v));
      }
      expect(estadoCierre(_es, 'Eventos y Alquiler de Mobiliario'), 'Recogido');
      expect(estadoCierre(_es, 'Repostería y Postres'), 'Cerrado');
      expect(accionCierre(_es, 'Decoración'), 'Marcar recogido');
    });

    test('en inglés: alertas, fechas y dinero; los datos del negocio no cambian', () {
      IdiomaActual.usar('en');
      final textos = {for (final a in _todas()) a.tipo: textoAlerta(_en, a, _hoy)};
      final conflictos = _todas().where((a) => a.tipo == TipoAlerta.conflicto).map((a) => textoAlerta(_en, a, _hoy));
      expect(conflictos, [
        ('Stock conflict on 10/12/2026', 'Carpa: you booked 11 and you only have 10.'),
        ('Production conflict on 20/12/2026', 'There are 2 orders and your limit is 1 per day.'),
      ]);
      expect(textos[TipoAlerta.recordatorioHoy], ('Comprar globos', 'For today'));
      expect(textos[TipoAlerta.recordatorioVencido], ('Llamar al DJ', 'Overdue since 03/12/2026'));
      expect(textos[TipoAlerta.saldoPendiente], (r'Collect balance from Ana c: $50.50', 'Event in 3 days (08/12/2026).'));
      expect(textos[TipoAlerta.eventoProximo], ('Tomorrow: event for Ana p', 'December 6, 2026'));
      expect(mensajeConexion(_en, EstadoConexion.sincronizado), 'Everything is synced.');
      expect(validarRecordatorio(_en, ''), 'Write what you need to remember.');
      expect(estadoCierre(_en, 'Decoración'), 'Picked up');
      expect(cuandoTraducido(_en, '2026-12-05', _hoy), 'Today');
      expect(cuandoTraducido(_en, '2026-12-20', _hoy), '20/12/2026');
    });

    test('las pestañas y sus guías están en el mismo orden en los dos idiomas', () {
      for (final t in [_es, _en]) {
        expect(etiquetasDestinos(t), hasLength(5));
        expect(titulosDestinos(t), hasLength(5));
        expect(guiasDestinos(t), hasLength(5));
      }
      expect(titulosDestinos(_en), ['Home', 'Calendar', 'Quotes', 'Catalog & Portfolio', 'Clients & Finances']);
    });
  });

  group('Pantalla principal', () {
    testWidgets('en español por defecto', (tester) async {
      await _abrir(tester, 'es');
      expect(_texto('Inicio'), findsWidgets);
      expect(_texto('Alertas'), findsOneWidget);
      expect(_texto('Recordatorios'), findsOneWidget);
      expect(_texto('Ganancia Neta Real'), findsOneWidget);
    });

    testWidgets('en inglés: barra, cabecera, Inicio, menú y guía', (tester) async {
      await _abrir(tester, 'en');
      for (final s in ['Home', 'Calendar', 'Quotes', 'Catalog', 'Clients']) {
        expect(_texto(s), findsWidgets, reason: s);
      }
      for (final s in ['Alerts', 'All good', 'Reminders', 'Real Net Profit', 'Collected', 'Expenses', 'Pending quotes', 'Quote']) {
        expect(_texto(s), findsWidgets, reason: s);
      }
      // La descripción de los accesos rápidos es su tooltip (y lo que lee TalkBack).
      expect(find.byTooltip('New quote'), findsOneWidget);
      expect(find.textContaining('Hi, '), findsOneWidget);
      expect(_texto('Alertas'), findsNothing);
      expect(_texto('Inicio'), findsNothing);

      await tester.tap(find.byTooltip('Profile menu'));
      await tester.pumpAndSettle();
      for (final s in ['Business profile', 'Appearance', 'Support', 'Privacy & account', 'About EventaFlex', 'Sign out']) {
        expect(find.text(s), findsOneWidget, reason: s);
      }
      await tester.tapAt(const Offset(10, 880));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('guia-seccion')));
      await tester.pumpAndSettle();
      expect(find.text(_en.guiaInicio), findsOneWidget);
      await tester.tap(find.text('Got it'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('destino-1')));
      await tester.pumpAndSettle();
      expect(find.text('Calendar'), findsWidgets, reason: 'título de la pestaña');
    });
  });
}
