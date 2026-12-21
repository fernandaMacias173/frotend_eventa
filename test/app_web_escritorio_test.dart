// DERCAS 5.1, etapa 6: diseño para computadora de la App Web. Con ventana
// ancha se usa menú lateral y columnas; en el teléfono (sin ModoWeb) y en
// ventanas angostas todo queda como siempre.
import 'package:eventaflex/core/escritorio.dart';
import 'package:eventaflex/core/plataforma.dart';
import 'package:eventaflex/core/tema/tema_app.dart';
import 'package:eventaflex/datos/modelos/cliente.dart';
import 'package:eventaflex/datos/repositorios/autenticacion_repositorio.dart';
import 'package:eventaflex/datos/repositorios/catalogo_repositorio.dart';
import 'package:eventaflex/datos/repositorios/clientes_repositorio.dart';
import 'package:eventaflex/datos/repositorios/eventos_repositorio.dart';
import 'package:eventaflex/datos/repositorios/gastos_repositorio.dart';
import 'package:eventaflex/datos/repositorios/logo_repositorio.dart';
import 'package:eventaflex/datos/repositorios/perfil_repositorio.dart';
import 'package:eventaflex/datos/repositorios/recordatorios_repositorio.dart';
import 'package:eventaflex/datos/servicios/notificaciones_servicio.dart';
import 'package:eventaflex/funciones/clientes_finanzas/widgets/tarjeta_cliente.dart';
import 'package:eventaflex/funciones/cotizador/proforma_pdf.dart';
import 'package:eventaflex/funciones/dashboard/pantallas/pantalla_principal.dart';
import 'package:eventaflex/funciones/dashboard/widgets/barra_destinos.dart';
import 'package:eventaflex/funciones/dashboard/widgets/menu_lateral.dart';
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

const _clientes = [
  Cliente(id: 'c1', nombre: 'Ana Pérez', whatsapp: '0991234567'),
  Cliente(id: 'c2', nombre: 'Bruno Díaz', whatsapp: '0997654321'),
  Cliente(id: 'c3', nombre: 'Carla Ñauta', whatsapp: '0991112223'),
];

Future<void> montar(WidgetTester tester, {required Size tamano, required bool web, double texto = 1}) async {
  SharedPreferences.setMockInitialValues({});
  tester.view.physicalSize = tamano;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      proveedorCapacidades.overrideWithValue(Capacidades(web: web)),
      proveedorPerfilRepositorio.overrideWithValue(PerfilFalso(negocio: negocioPrueba())),
      proveedorLogoRepositorio.overrideWithValue(LogoFalso()),
      proveedorCatalogoRepositorio.overrideWithValue(CatalogoFalso()),
      proveedorClientesRepositorio.overrideWithValue(ClientesFalso(_clientes)),
      proveedorEventosRepositorio.overrideWithValue(EventosFalso()),
      proveedorGastosRepositorio.overrideWithValue(GastosFalso()),
      proveedorRecordatoriosRepositorio.overrideWithValue(RecordatoriosFalso()),
      proveedorSalidaPdf.overrideWithValue(SalidaPdfFalsa()),
      proveedorAutenticacionRepositorio.overrideWithValue(_Sesion()),
      if (!web) proveedorServicioNotificaciones.overrideWithValue(NotificacionesFalsas()),
    ],
    child: MaterialApp(
      theme: TemaEventa.claro,
      // Igual que EventaFlexWeb: solo la App Web coloca la marca.
      builder: (context, child) {
        final conTexto = MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(texto)),
          child: child!,
        );
        return web ? ModoWeb(child: conTexto) : conTexto;
      },
      home: const PantallaPrincipal(),
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  const escritorio = Size(1600, 1000);

  testWidgets('computadora: menú lateral en lugar de la barra inferior', (tester) async {
    await montar(tester, tamano: escritorio, web: true);
    expect(find.byType(MenuLateral), findsOneWidget);
    expect(find.byType(BarraDestinos), findsNothing);
    expect(find.byTooltip('Menú de perfil'), findsNothing, reason: 'las opciones de la cuenta están en el menú');
    // Sin Seguridad en la web (huella o PIN solo en el teléfono, v2.30).
    expect(find.byKey(const ValueKey('lateral-seguridad')), findsNothing);
    expect(find.byKey(const ValueKey('lateral-soporte')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('lateral-4')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('modulo-4')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('lateral-perfil')));
    await tester.pumpAndSettle();
    expect(find.text('Perfil del negocio'), findsWidgets);
    await tester.tap(find.byKey(const ValueKey('lateral-1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('modulo-1')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('computadora: el contenido no pasa del ancho legible y Clientes va en dos columnas', (tester) async {
    await montar(tester, tamano: escritorio, web: true);
    expect(tester.getSize(find.byKey(const ValueKey('modulo-0'))).width, lessThanOrEqualTo(Escritorio.anchoContenido));
    // El Inicio reparte sus bloques en dos columnas.
    expect(find.byType(ColumnasEscritorio), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('lateral-4')));
    await tester.pumpAndSettle();
    expect(find.byType(CuadriculaEscritorio), findsOneWidget);
    final a = tester.getTopLeft(find.byKey(const ValueKey('cliente-c1')));
    final b = tester.getTopLeft(find.byKey(const ValueKey('cliente-c2')));
    expect(a.dy, b.dy, reason: 'dos tarjetas en la misma fila');
    expect(b.dx, greaterThan(a.dx));
    expect(find.byType(TarjetaCliente), findsNWidgets(3));
    expect(tester.takeException(), isNull);
  });

  testWidgets('web en ventana angosta: el mismo diseño de teléfono', (tester) async {
    await montar(tester, tamano: const Size(800, 1000), web: true);
    expect(find.byType(BarraDestinos), findsOneWidget);
    expect(find.byType(MenuLateral), findsNothing);
    expect(find.byType(CuadriculaEscritorio), findsNothing);
  });

  testWidgets('app móvil: aunque la pantalla sea ancha (tableta) no cambia nada', (tester) async {
    await montar(tester, tamano: escritorio, web: false);
    expect(find.byType(BarraDestinos), findsOneWidget);
    expect(find.byType(MenuLateral), findsNothing);
    expect(find.byType(ColumnasEscritorio), findsNothing);
    expect(find.byTooltip('Menú de perfil'), findsOneWidget);
    await tester.tap(find.text('Clientes').last);
    await tester.pumpAndSettle();
    expect(find.byType(CuadriculaEscritorio), findsNothing);
    final a = tester.getTopLeft(find.byKey(const ValueKey('cliente-c1')));
    final b = tester.getTopLeft(find.byKey(const ValueKey('cliente-c2')));
    expect(b.dy, greaterThan(a.dy), reason: 'una tarjeta debajo de otra, como siempre');
  });

  testWidgets('computadora con texto grande (x2): menú y secciones sin desbordes', (tester) async {
    await montar(tester, tamano: escritorio, web: true, texto: 2);
    for (var i = 0; i < 5; i++) {
      await tester.tap(find.byKey(ValueKey('lateral-$i')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'sección $i');
    }
  });
}
