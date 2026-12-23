// Perfil, Seguridad, Privacidad, Soporte y notificaciones en español e
// inglés (DERCAS 19.8, v2.32).
import 'package:eventaflex/core/constantes/constantes.dart';
import 'package:eventaflex/core/idioma.dart';
import 'package:eventaflex/core/tema/tema_app.dart';
import 'package:eventaflex/datos/repositorios/logo_repositorio.dart';
import 'package:eventaflex/datos/repositorios/perfil_repositorio.dart';
import 'package:eventaflex/datos/repositorios/soporte_repositorio.dart';
import 'package:eventaflex/datos/servicios/apariencia_servicio.dart';
import 'package:eventaflex/funciones/dashboard/widgets/textos_dashboard.dart';
import 'package:eventaflex/funciones/perfil/pantallas/pantalla_acerca_de.dart';
import 'package:eventaflex/funciones/perfil/pantallas/pantalla_perfil.dart';
import 'package:eventaflex/funciones/perfil/pantallas/pantalla_privacidad_cuenta.dart';
import 'package:eventaflex/funciones/perfil/pantallas/pantalla_soporte_negocio.dart';
import 'package:eventaflex/funciones/perfil/widgets/textos_perfil.dart';
import 'package:eventaflex/l10n/textos.dart';
import 'package:eventaflex/logica/alertas.dart';
import 'package:eventaflex/logica/cotizacion.dart';
import 'package:eventaflex/logica/perfil_rubro.dart';
import 'package:eventaflex/logica/plan_notificaciones.dart';
import 'package:eventaflex/logica/rubros.dart';
import 'package:eventaflex/logica/soporte.dart';
import 'package:eventaflex/logica/soporte_remoto.dart';
import 'package:eventaflex/logica/validacion_perfil.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'apoyo/perfil_falso.dart';
import 'soporte_test.dart' show SoporteFalso;

final _es = lookupTextos(const Locale('es'));
final _en = lookupTextos(const Locale('en'));

/// Eventos que generan los tres tipos de notificación.
List<NotificacionPlan> _plan([TextosNotificaciones textos = const TextosNotificaciones()]) => PlanNotificaciones.calcular(
      eventos: [
        EventoAviso(
          ocupacion: const OcupacionEvento(id: 'e', fechaClave: '2026-12-20', estado: EstadosEvento.reservaParcial, lineas: []),
          cliente: 'Ana Vera',
          saldoCentavos: 5050,
        ),
      ],
      recordatorios: [
        TareaAviso(id: 'a', titulo: 'Comprar globos', fechaHora: DateTime.utc(2026, 12, 10, 15), completado: false, eventoId: ''),
        TareaAviso(id: 'b', titulo: 'Llamar', fechaHora: DateTime.utc(2026, 12, 11, 15), completado: false, eventoId: 'e'),
      ],
      ahora: DateTime.utc(2026, 12, 5),
      textos: textos,
    );

Future<void> _abrir(WidgetTester tester, Widget pantalla, {List overrides = const []}) async {
  SharedPreferences.setMockInitialValues({'apariencia.idioma': 'en'});
  tester.view
    ..physicalSize = const Size(1080, 2400)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    overrides: [...overrides],
    child: Consumer(
      builder: (context, ref, _) => MaterialApp(
        theme: TemaEventa.claro,
        locale: ref.watch(proveedorIdioma),
        localizationsDelegates: delegadosIdioma,
        supportedLocales: idiomasSoportados,
        home: pantalla,
      ),
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  tearDown(() => IdiomaActual.usar('es'));

  group('En español todo dice lo mismo que antes', () {
    test('validaciones de Perfil, rubro y categorías', () {
      for (final v in [null, '', '  ', 'Dulce Hogar']) {
        expect(validarObligatorio(_es, v), ValidacionPerfil.obligatorio(v));
      }
      for (final v in ['', '-1', '2.5', 'abc', '0', '12']) {
        expect(validarLimite(_es, v), ValidacionPerfil.limite(v));
      }
      for (final v in ['', 'a' * 61, 'Floristería']) {
        expect(validarRubro(_es, v), Rubros.validarRubro(v));
      }
      final llena = List.generate(Rubros.maxCategorias, (i) => 'C$i');
      for (final (lista, nueva) in [
        (<String>['Tortas'], '  '),
        (<String>['Tortas'], 'tortas'),
        (<String>['Tortas'], 'x' * (Rubros.maxCategoria + 1)),
        (llena, 'Otra'),
        (<String>['Tortas'], 'Cupcakes'),
      ]) {
        expect(errorCategoria(_es, lista, nueva), Rubros.anadir(List.of(lista), nueva), reason: nueva);
      }
      for (final r in Rubros.opciones) {
        expect(nombreRubro(_es, r), r);
        final l = PerfilRubro.limiteProduccion(r);
        expect(limiteProduccion(_es, r), (etiqueta: l.etiqueta, ayuda: l.ayuda));
      }
    });

    test('Soporte, Acerca de y notificaciones', () {
      CategoriaSoporte.etiquetas.forEach((k, v) => expect(categoriaSoporte(_es, k), v));
      SubtipoTecnico.etiquetas.forEach((k, v) => expect(subtipoTecnico(_es, k), v));
      CategoriaSoporte.prioridades.forEach((k, v) => expect(prioridadSoporte(_es, k), v));
      CategoriaSoporte.ayudaPrioridad.forEach((k, v) => expect(ayudaPrioridad(_es, k), v));
      for (final v in ['', 'corto', 'Ya no puedo entrar', 'x' * 501]) {
        expect(validarMensajeSoporte(_es, v), ValidacionSoporte.mensaje(v));
      }
      for (final v in ['', '099 123 4567', '12', 'abc defg hij', '1' * 21]) {
        expect(validarTelefonoSoporte(_es, v), ValidacionSoporte.telefono(v), reason: v);
      }
      expect(_es.acercaDerechos('${InfoApp.anio}'), InfoApp.derechos);
      expect(_es.legalSoloEspanol, isEmpty, reason: 'el aviso solo se ve en inglés');
      String firmas(List<NotificacionPlan> p) => p.map((n) => n.firma).join('\n');
      expect(firmas(_plan(TextosNotificacionesApp(_es))), firmas(_plan()));
    });
  });

  group('En inglés', () {
    test('textos traducidos; lo que se guarda no cambia', () {
      expect(nombreRubro(_en, 'Repostería y Postres'), 'Bakery & Desserts');
      expect(nombreRubro(_en, 'Floristería'), 'Floristería', reason: 'rubro escrito por el dueño');
      expect(limiteProduccion(_en, 'Catering y Banquetes').etiqueta, 'Maximum banquets per day');
      expect(errorCategoria(_en, ['Tortas'], 'TORTAS'), 'That category already exists.');
      expect(prioridadSoporte(_en, PrioridadSoporte.critica), 'Critical');
      expect(subtipoTecnico(_en, 'red'), 'Connection or network problem');
      expect(validarTelefonoSoporte(_en, 'abc'), 'Check the number: use only digits, spaces, + or hyphens.');
      expect(estadoTicket(_en, 'respondido'), 'Answered');
    });

    test('notificaciones del teléfono', () {
      IdiomaActual.usar('en');
      final p = _plan(TextosNotificacionesApp(_en));
      expect(p.map((n) => (n.titulo, n.cuerpo)), [
        ('Comprar globos', 'EventaFlex reminder'),
        ('Llamar', 'Event for Ana Vera'),
        ('Balance due from Ana Vera', r'Collect $50.50 before the event on 20/12/2026.'),
        ('Tomorrow: event for Ana Vera', 'Check the logistics sheet in the Calendar.'),
      ]);
    });

    testWidgets('Perfil del negocio', (tester) async {
      await _abrir(tester, const Scaffold(body: PantallaPerfil()), overrides: [
        proveedorPerfilRepositorio.overrideWithValue(PerfilFalso(negocio: negocioPrueba())),
        proveedorLogoRepositorio.overrideWithValue(LogoFalso()),
      ]);
      for (final s in ['Business profile', 'Business name', 'Business phone', 'Business type', 'Your business logo', 'Guarantee clauses', 'Save changes']) {
        expect(find.text(s), findsWidgets, reason: s);
      }
    });

    testWidgets('Soporte', (tester) async {
      await _abrir(tester, const PantallaSoporteNegocio(), overrides: [
        proveedorPerfilRepositorio.overrideWithValue(PerfilFalso(negocio: negocioPrueba())),
        proveedorSoporteRepositorio.overrideWithValue(SoporteFalso()),
      ]);
      for (final s in ['Support', 'New request', 'Technical problem', 'Urgency level', 'Medium', 'Send request', 'Your requests']) {
        expect(find.text(s), findsWidgets, reason: s);
      }
    });

    testWidgets('Privacidad y Acerca de; los documentos legales siguen en español', (tester) async {
      await _abrir(tester, const PantallaPrivacidadCuenta());
      for (final s in ['Privacy & account', 'Legal documents', 'Terms and Conditions', 'Privacy Policy', 'Delete account']) {
        expect(find.text(s), findsWidgets, reason: s);
      }
      expect(find.byKey(const ValueKey('legal-solo-espanol')), findsOneWidget);

      await _abrir(tester, const PantallaAcercaDe());
      expect(find.text('About EventaFlex'), findsOneWidget);
      expect(find.text('© ${InfoApp.anio} EventaFlex. All rights reserved.'), findsOneWidget);
    });
  });
}
