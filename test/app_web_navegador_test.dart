// v2.30 (DERCAS 5.1), Etapa 4: en el navegador se ocultan las funciones que
// solo existen en el teléfono y nada toca archivos locales. Corre también en
// Chrome: `flutter test --platform chrome test/app_web_navegador_test.dart`.
import 'dart:typed_data';

import 'package:eventaflex/core/plataforma.dart';
import 'package:eventaflex/core/tema/tema_app.dart';
import 'package:eventaflex/datos/repositorios/autenticacion_repositorio.dart';
import 'package:eventaflex/datos/repositorios/catalogo_repositorio.dart';
import 'package:eventaflex/datos/repositorios/clientes_repositorio.dart';
import 'package:eventaflex/datos/repositorios/eventos_repositorio.dart';
import 'package:eventaflex/datos/repositorios/gastos_repositorio.dart';
import 'package:eventaflex/datos/repositorios/logo_repositorio.dart';
import 'package:eventaflex/datos/repositorios/perfil_repositorio.dart';
import 'package:eventaflex/datos/repositorios/portafolio_repositorio.dart';
import 'package:eventaflex/datos/repositorios/recordatorios_repositorio.dart';
import 'package:eventaflex/datos/servicios/notificaciones_servicio.dart';
import 'package:eventaflex/datos/servicios/seguridad_servicio.dart';
import 'package:eventaflex/funciones/cotizador/proforma_pdf.dart';
import 'package:eventaflex/funciones/dashboard/pantallas/pantalla_principal.dart';
import 'package:firebase_auth/firebase_auth.dart';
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

class _Usuario extends Fake implements User {
  @override
  String get uid => 'uid-de-prueba';
}

class _Sesion extends AutenticacionRepositorioFalso {
  @override
  Stream<User?> get cambiosEstado => Stream.value(_Usuario());
  @override
  User? get usuarioActual => _Usuario();
}

Future<void> montar(WidgetTester tester, {required bool web}) async {
  SharedPreferences.setMockInitialValues({});
  tester.view.physicalSize = const Size(1280, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      proveedorCapacidades.overrideWithValue(Capacidades(web: web)),
      // Decoración (12.7, v2.36): aquí se prueba la Maqueta por plataforma, no por rubro.
      proveedorPerfilRepositorio.overrideWithValue(PerfilFalso(negocio: negocioPrueba(rubro: 'Decoración'))),
      proveedorLogoRepositorio.overrideWithValue(LogoFalso()),
      proveedorCatalogoRepositorio.overrideWithValue(CatalogoFalso()),
      proveedorClientesRepositorio.overrideWithValue(ClientesFalso()),
      proveedorEventosRepositorio.overrideWithValue(EventosFalso()),
      proveedorGastosRepositorio.overrideWithValue(GastosFalso()),
      proveedorRecordatoriosRepositorio.overrideWithValue(RecordatoriosFalso()),
      proveedorSalidaPdf.overrideWithValue(SalidaPdfFalsa()),
      proveedorAutenticacionRepositorio.overrideWithValue(_Sesion()),
      if (!web) proveedorServicioNotificaciones.overrideWithValue(NotificacionesFalsas()),
    ],
    child: MaterialApp(theme: TemaEventa.claro, home: const PantallaPrincipal()),
  ));
  await tester.pumpAndSettle();
}

Future<void> tocar(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

Future<void> abrirMenu(WidgetTester tester) => tocar(tester, find.byTooltip('Menú de perfil'));

void main() {
  test('en la web, los servicios del teléfono se cambian por versiones seguras', () async {
    final c = ProviderContainer(overrides: [proveedorCapacidades.overrideWithValue(const Capacidades(web: true))]);
    addTearDown(c.dispose);
    expect(c.read(proveedorServicioNotificaciones), isA<ServicioNotificacionesNulo>());
    expect(await c.read(proveedorServicioNotificaciones).permitidas(), isNull, reason: 'no ofrece activarlas');
    expect(c.read(proveedorServicioBiometrico), isA<ServicioBiometricoNoDisponible>());
    expect(await c.read(proveedorServicioBiometrico).disponible(), isFalse);
    final portafolio = c.read(proveedorPortafolioRepositorio);
    expect(portafolio, isA<PortafolioNoDisponible>());
    expect(await portafolio.observar().first, isEmpty);
    expect(() => portafolio.agregar(foto: Uint8List(1), titulo: 't', categoria: 'c'), throwsUnsupportedError);
  });

  test('la app móvil no cambia: sigue con los servicios del teléfono', () {
    const movil = Capacidades(web: false);
    expect((movil.bloqueoLocal, movil.notificaciones, movil.eliminarCuenta, movil.archivosDelTelefono),
        (true, true, true, true));
    const web = Capacidades(web: true);
    expect((web.bloqueoLocal, web.notificaciones, web.eliminarCuenta, web.archivosDelTelefono),
        (false, false, false, false));
  });

  for (final web in [true, false]) {
    final donde = web ? 'web' : 'teléfono';

    testWidgets('$donde: menú, eliminar cuenta, Maqueta y Portafolio', (tester) async {
      await montar(tester, web: web);

      // Seguridad (huella o PIN) solo en el teléfono.
      await abrirMenu(tester);
      expect(find.byKey(const ValueKey('menu-seguridad')), web ? findsNothing : findsOneWidget);
      await tocar(tester, find.text('Privacidad y cuenta'));
      expect(find.byKey(const ValueKey('eliminar-cuenta')), web ? findsNothing : findsOneWidget);
      expect(find.byKey(const ValueKey('eliminar-solo-telefono')), web ? findsOneWidget : findsNothing);
      expect(find.text('Términos y Condiciones'), findsOneWidget, reason: 'lo legal sigue en ambos');
      await tester.pageBack();
      await tester.pumpAndSettle();

      await tocar(tester, find.byKey(const ValueKey('destino-2')));
      expect(find.byKey(const ValueKey('cotizacion-maqueta')), web ? findsNothing : findsOneWidget);

      await tocar(tester, find.byKey(const ValueKey('destino-3')));
      await tocar(tester, find.byKey(const ValueKey('pestana-portafolio')));
      expect(find.byKey(const ValueKey('portafolio-solo-telefono')), web ? findsOneWidget : findsNothing);
      expect(find.byKey(const ValueKey('nuevo-trabajo')), web ? findsNothing : findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
