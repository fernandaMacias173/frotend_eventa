import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:eventaflex/core/tema/tema_app.dart';
import 'package:eventaflex/datos/repositorios/autenticacion_repositorio.dart';
import 'package:eventaflex/datos/repositorios/catalogo_repositorio.dart';
import 'package:eventaflex/datos/repositorios/clientes_repositorio.dart';
import 'package:eventaflex/datos/repositorios/logo_repositorio.dart';
import 'package:eventaflex/funciones/catalogo/widgets/encabezado_negocio.dart';
import 'package:eventaflex/datos/repositorios/perfil_repositorio.dart';
import 'package:eventaflex/funciones/autenticacion/pantallas/pantalla_bienvenida.dart';
import 'package:eventaflex/funciones/autenticacion/widgets/logo_interactivo.dart';
import 'package:eventaflex/funciones/dashboard/pantallas/pantalla_principal.dart';
import 'package:eventaflex/funciones/dashboard/widgets/barra_destinos.dart';
import 'package:eventaflex/funciones/dashboard/widgets/textos_dashboard.dart';
import 'package:eventaflex/l10n/textos.dart';
import 'package:eventaflex/datos/repositorios/eventos_repositorio.dart';
import 'package:eventaflex/datos/repositorios/gastos_repositorio.dart';
import 'package:eventaflex/datos/repositorios/recordatorios_repositorio.dart';
import 'package:eventaflex/datos/servicios/notificaciones_servicio.dart';
import 'package:eventaflex/funciones/cotizador/proforma_pdf.dart';
import 'package:eventaflex/funciones/perfil/pantallas/pantalla_perfil.dart';
import 'package:eventaflex/main.dart';
import 'package:eventaflex/datos/modelos/cliente.dart';
import 'package:eventaflex/datos/modelos/negocio.dart';

import 'apoyo/catalogo_falso.dart';
import 'apoyo/clientes_falso.dart';
import 'apoyo/eventos_falso.dart';
import 'apoyo/gastos_falso.dart';
import 'apoyo/recordatorios_falso.dart';
import 'apoyo/perfil_falso.dart';

class _Usuario extends Fake implements User {
  @override
  String get uid => 'uid-de-prueba';
}

class _Sesion extends AutenticacionRepositorioFalso {
  _Sesion(this.sesion);
  final bool sesion;
  @override
  Stream<User?> get cambiosEstado => Stream.value(sesion ? _Usuario() : null);
}

Widget marco(
  Widget pantalla,
  PerfilFalso repo, {
  bool app = false,
  bool sesion = false,
  ClientesFalso? clientes,
}) => ProviderScope(
  overrides: [
    proveedorPerfilRepositorio.overrideWithValue(repo),
    proveedorLogoRepositorio.overrideWithValue(LogoFalso()),
    proveedorCatalogoRepositorio.overrideWithValue(CatalogoFalso()),
    proveedorClientesRepositorio.overrideWithValue(clientes ?? ClientesFalso()),
    proveedorEventosRepositorio.overrideWithValue(EventosFalso()),
    proveedorGastosRepositorio.overrideWithValue(GastosFalso()),
    proveedorRecordatoriosRepositorio.overrideWithValue(RecordatoriosFalso()),
    proveedorServicioNotificaciones.overrideWithValue(NotificacionesFalsas()),
    proveedorSalidaPdf.overrideWithValue(SalidaPdfFalsa()),
    proveedorAutenticacionRepositorio.overrideWithValue(_Sesion(sesion)),
  ],
  child: app
      ? const EventaFlexApp()
      : MaterialApp(
          theme: TemaEventa.claro,
          home: pantalla is PantallaPrincipal
              ? pantalla
              : Scaffold(body: pantalla),
        ),
);

Future<void> pulsar(WidgetTester tester, Finder finder) async {
  // Un campo con foco vuelve a desplazar la vista hacia sí mismo; se quita
  // el foco para que el control buscado quede realmente visible.
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'Suspensión recibida desmonta perfil y navegación inmediatamente',
    (tester) async {
      final cambios = StreamController<Negocio?>.broadcast();
      final repo = PerfilFalso(lectura: cambios.stream);
      await tester.pumpWidget(
        marco(const SizedBox(), repo, app: true, sesion: true),
      );
      await tester.pump();
      await tester.pump();
      cambios.add(negocioPrueba());
      await tester.pump();
      // El Dashboard se suscribe después: el doble (broadcast) reemite el perfil.
      cambios.add(negocioPrueba());
      await tester.pumpAndSettle();
      expect(find.byType(PantallaPrincipal), findsOneWidget);
      await pulsar(tester, find.byTooltip('Menú de perfil'));
      await tester.tap(
        find.widgetWithText(PopupMenuItem<String>, 'Perfil del negocio'),
      );
      // Stream broadcast sin replay: la nueva lectura del perfil espera emisión.
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(PantallaPerfil), findsOneWidget);
      cambios.add(negocioPrueba(estado: 'suspendido'));
      await tester.pumpAndSettle();
      expect(find.byType(PantallaPerfil), findsNothing);
      expect(find.byType(PantallaPrincipal), findsNothing);
      expect(find.textContaining('Tu negocio está suspendido'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await cambios.close();
    },
  );

  testWidgets('Guardado espera confirmación y reabrir perfil lee de nuevo', (
    tester,
  ) async {
    final confirmacion = Completer<void>();
    final repo = PerfilFalso(
      negocio: negocioPrueba(),
      esperaGuardado: confirmacion,
    );
    await tester.pumpWidget(marco(const PantallaPrincipal(), repo));
    await tester.pumpAndSettle();
    await pulsar(tester, find.byTooltip('Menú de perfil'));
    await pulsar(
      tester,
      find.widgetWithText(PopupMenuItem<String>, 'Perfil del negocio'),
    );
    await pulsar(tester, find.byKey(const ValueKey('guardar-perfil')));
    expect(find.text('Guardando…'), findsOneWidget);
    expect(find.text('Perfil guardado.'), findsNothing);
    expect(
      tester
          .widget<ElevatedButton>(find.byKey(const ValueKey('guardar-perfil')))
          .onPressed,
      isNull,
    );
    confirmacion.complete();
    await tester.pumpAndSettle();
    expect(find.text('Perfil guardado.'), findsOneWidget);
    await pulsar(tester, find.byKey(const ValueKey('destino-0')));
    repo.negocio = negocioPrueba(
      logoPath:
          'https://res.cloudinary.com/gfbufvrk/image/upload/v1/eventaflex/logos/uid_1.png',
    );
    await pulsar(tester, find.byTooltip('Menú de perfil'));
    await pulsar(
      tester,
      find.widgetWithText(PopupMenuItem<String>, 'Perfil del negocio'),
    );
    // Al reabrir se lee de nuevo: ya hay logo comercial guardado.
    expect(find.text('Cambiar logo'), findsOneWidget);
    expect(find.text('Repostería y Postres'), findsOneWidget);
    expect(find.text('Tortas'), findsOneWidget);
  });
  testWidgets('Sin sesión bienvenida; con sesión activa Dashboard directo', (
    tester,
  ) async {
    await tester.pumpWidget(marco(const SizedBox(), PerfilFalso(), app: true));
    await tester.pumpAndSettle();
    expect(find.byType(PantallaBienvenida), findsOneWidget);
    await pulsar(tester, find.text('Crear cuenta'));
    expect(find.text('Crea tu cuenta'), findsOneWidget);
    for (final clave in ['terminos', 'privacidad', 'responsable']) {
      expect(
        tester.widget<CheckboxListTile>(find.byKey(ValueKey(clave))).value,
        isFalse,
      );
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      marco(
        const SizedBox(),
        PerfilFalso(negocio: negocioPrueba()),
        app: true,
        sesion: true,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(PantallaPrincipal), findsOneWidget);
    expect(find.byType(PantallaBienvenida), findsNothing);
  });

  testWidgets('Negocio suspendido o permiso denegado no monta el shell', (
    tester,
  ) async {
    for (final repo in [
      PerfilFalso(negocio: negocioPrueba(estado: 'suspendido')),
      PerfilFalso(
        errorLectura: FirebaseException(
          plugin: 'cloud_firestore',
          code: 'permission-denied',
        ),
      ),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        marco(const SizedBox(), repo, app: true, sesion: true),
      );
      await tester.pumpAndSettle();
      expect(find.byType(PantallaPrincipal), findsNothing);
      expect(find.text('Cerrar sesión'), findsOneWidget);
    }
  });

  testWidgets(
    'Logo normal, toque, explotado y retorno; teclado y movimiento reducido',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: TemaEventa.claro,
          home: const Scaffold(
            body: MediaQuery(
              data: MediaQueryData(disableAnimations: true),
              child: LogoInteractivo(),
            ),
          ),
        ),
      );
      expect(find.byKey(const ValueKey('logo-normal')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('activar-logo')));
      await tester.pump();
      expect(find.byKey(const ValueKey('logo-explotado')), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 950));
      expect(find.byKey(const ValueKey('logo-normal')), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(find.byKey(const ValueKey('logo-explotado')), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 950));
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(find.byKey(const ValueKey('logo-explotado')), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 950));
    },
  );

  testWidgets('Perfil carga, error, inexistente; no inventa valores', (
    tester,
  ) async {
    final pendiente = StreamController<Never>();
    await tester.pumpWidget(
      marco(const PantallaPerfil(), PerfilFalso(lectura: pendiente.stream)),
    );
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(TextFormField), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await pendiente.close();
    for (final repo in [
      PerfilFalso(),
      PerfilFalso(errorLectura: Exception('fallo de prueba')),
    ]) {
      await tester.pumpWidget(marco(const PantallaPerfil(), repo));
      await tester.pumpAndSettle();
      expect(find.byType(TextFormField), findsNothing);
      expect(find.text('Reintentar'), findsOneWidget);
      expect(repo.escrituras, 0);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets(
    'Perfil valida, añade/quita cláusulas y conserva valores al fallar guardado',
    (tester) async {
      final repo = PerfilFalso(
        negocio: negocioPrueba(),
        errorGuardado: FirebaseException(
          plugin: 'cloud_firestore',
          code: 'permission-denied',
        ),
      );
      await tester.pumpWidget(marco(const PantallaPerfil(), repo));
      await tester.pumpAndSettle();
      final nombre = find.byKey(const ValueKey('perfil-nombre'));
      final limite = find.byKey(const ValueKey('perfil-limite'));
      // El perfil es más alto (logo, rubro, categorías): llevar campos a la vista.
      await tester.ensureVisible(nombre);
      await tester.pumpAndSettle();
      await tester.enterText(nombre, '');
      await tester.ensureVisible(limite);
      await tester.pumpAndSettle();
      await tester.enterText(limite, '-2');
      await pulsar(tester, find.byKey(const ValueKey('guardar-perfil')));
      expect(repo.escrituras, 0);
      expect(find.text('Completa este campo.'), findsOneWidget);
      expect(find.textContaining('Escribe un número entero'), findsOneWidget);
      await tester.enterText(nombre, 'Nombre editado');
      await tester.enterText(limite, '0');
      await pulsar(tester, find.text('Añadir cláusula'));
      await pulsar(tester, find.text('Quitar cláusula 2'));
      await pulsar(tester, find.byKey(const ValueKey('guardar-perfil')));
      expect(repo.recibido!.nombre, 'Nombre editado');
      expect(repo.recibido!.clausulas, ['Condición de prueba']);
      expect(find.textContaining('No tienes permiso'), findsOneWidget);
      expect(
        tester.widget<TextFormField>(nombre).controller!.text,
        'Nombre editado',
      );
      expect(find.text('Perfil guardado.'), findsNothing);
      repo.errorGuardado = null;
      await pulsar(tester, find.byKey(const ValueKey('guardar-perfil')));
      expect(find.text('Perfil guardado.'), findsOneWidget);
    },
  );

  testWidgets('Clientes → Cotizar abre el Cotizador con el cliente preseleccionado', (
    tester,
  ) async {
    await tester.pumpWidget(
      marco(
        const PantallaPrincipal(),
        PerfilFalso(negocio: negocioPrueba()),
        clientes: ClientesFalso([
          const Cliente(id: 'k1', nombre: 'Ana Vera', whatsapp: '+593991111111'),
        ]),
      ),
    );
    await tester.pumpAndSettle();
    await pulsar(tester, find.byKey(const ValueKey('destino-4')));
    await pulsar(tester, find.byKey(const ValueKey('cotizar-k1')));
    expect(find.byKey(const ValueKey('guardar-cotizacion')), findsOneWidget);
    expect(find.text('Cotización para: Ana Vera'), findsOneWidget);
    await pulsar(tester, find.byTooltip('Quitar cliente'));
    expect(find.byKey(const ValueKey('cliente-preseleccionado')), findsNothing);
    expect(find.byKey(const ValueKey('elegir-cliente')), findsOneWidget);
  });

  for (final ancho in [320.0, 1440.0]) {
    testWidgets(
      'Cinco destinos y perfil desde cabecera, ancho $ancho y fuente 2x',
      (tester) async {
        tester.view.physicalSize = Size(ancho, 1000);
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await tester.pumpWidget(
          marco(
            const PantallaPrincipal(),
            PerfilFalso(negocio: negocioPrueba()),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(BarraDestinos), findsOneWidget);
        for (var i = 0; i < 5; i++) {
          final destino = find.byKey(ValueKey('destino-$i'));
          await pulsar(tester, destino);
          expect(tester.getSize(destino).height, greaterThanOrEqualTo(48));
          expect(find.text(titulosDestinos(lookupTextos(const Locale('es')))[i]), findsWidgets);
          // Cada pestaña muestra su módulo real.
          final marcas = [
            find.byKey(const ValueKey('atajo-cotizacion')),
            find.byKey(const ValueKey('calendario-agenda')),
            find.byKey(const ValueKey('guardar-cotizacion')),
            find.byType(EncabezadoNegocio),
            find.byKey(const ValueKey('buscar-cliente')),
          ];
          await tester.ensureVisible(marcas[i].first);
          expect(marcas[i], findsOneWidget);
          expect(tester.takeException(), isNull);
        }
        await pulsar(tester, find.byTooltip('Menú de perfil'));
        await pulsar(
          tester,
          find.widgetWithText(PopupMenuItem<String>, 'Perfil del negocio'),
        );
        expect(find.byType(PantallaPerfil), findsOneWidget);
        expect(find.text('Soporte'), findsNothing);
        await pulsar(tester, find.byKey(const ValueKey('guardar-perfil')));
        expect(tester.takeException(), isNull);
        await pulsar(tester, find.text('Añadir cláusula'));
        await pulsar(tester, find.text('Quitar cláusula 2'));
        expect(tester.takeException(), isNull);
        await pulsar(tester, find.byKey(const ValueKey('destino-0')));
        expect(find.byType(PantallaPerfil), findsNothing);
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          marco(const PantallaBienvenida(), PerfilFalso()),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await pulsar(tester, find.text('Iniciar sesión'));
        expect(find.text('Inicia sesión'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
