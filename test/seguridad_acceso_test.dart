import 'package:eventaflex/datos/repositorios/autenticacion_repositorio.dart';
import 'package:eventaflex/datos/servicios/intentos_acceso_servicio.dart';
import 'package:eventaflex/funciones/autenticacion/pantallas/pantalla_autenticacion.dart' show mensajeRecuperacionNeutro;
import 'package:eventaflex/logica/intentos_acceso.dart';
import 'package:eventaflex/main.dart';
import 'package:firebase_auth/firebase_auth.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'widget_test.dart' show campo, pulsar;

/// Auth simulado: falla con [codigo] o acepta; registra las recuperaciones.
class _AuthFalla extends AutenticacionRepositorioFalso {
  String? codigo = 'invalid-credential';
  String? codigoRecuperacion;
  int ingresos = 0;
  final recuperaciones = <String>[];

  @override
  Future<void> iniciarSesion({required String correo, required String contrasena}) async {
    ingresos++;
    if (codigo != null) throw FirebaseAuthException(code: codigo!);
  }

  @override
  Future<void> recuperarContrasena(String correo) async {
    recuperaciones.add(correo);
    if (codigoRecuperacion != null) throw FirebaseAuthException(code: codigoRecuperacion!);
  }
}

class _AlertaFalsa implements AlertaIntentos {
  final enviadas = <String>[];
  @override
  Future<void> enviar(String correo) async => enviadas.add(correo);
}

void main() {
  final inicio = DateTime.utc(2026, 12, 6, 15);

  group('Contador de intentos (lógica pura)', () {
    test('bloquea al quinto fallo seguido durante 15 minutos', () {
      var e = const EstadoIntentos();
      for (var i = 1; i <= 4; i++) {
        final (nuevo, activado) = ControlIntentos.fallo(e, inicio);
        expect((nuevo.fallidos, activado, ControlIntentos.bloqueado(nuevo, inicio)), (i, false, false));
        e = nuevo;
      }
      expect(ControlIntentos.quedan(e), 1);
      final (bloqueado, activado) = ControlIntentos.fallo(e, inicio);
      expect(activado, isTrue);
      expect(ControlIntentos.bloqueado(bloqueado, inicio.add(const Duration(minutes: 14, seconds: 59))), isTrue);
      expect(ControlIntentos.bloqueado(bloqueado, inicio.add(ControlIntentos.duracionBloqueo)), isFalse);
      expect(ControlIntentos.restante(bloqueado, inicio), ControlIntentos.duracionBloqueo);
      // Durante el bloqueo, otro fallo no lo alarga ni vuelve a avisar.
      final (igual, otraVez) = ControlIntentos.fallo(bloqueado, inicio.add(const Duration(minutes: 1)));
      expect((identical(igual, bloqueado), otraVez), (true, false));
    });

    test('too-many-requests bloquea de inmediato; los errores de red no cuentan', () {
      final (e, activado) = ControlIntentos.fallo(const EstadoIntentos(), inicio, forzar: true);
      expect((activado, ControlIntentos.bloqueado(e, inicio)), (true, true));
      expect(ControlIntentos.cuentaComoFallo('too-many-requests'), isTrue);
      expect(ControlIntentos.cuentaComoFallo('invalid-credential'), isTrue);
      expect(ControlIntentos.cuentaComoFallo('network-request-failed'), isFalse);
    });

    test('tiempo restante en minutos:segundos, redondeando hacia arriba', () {
      expect(ControlIntentos.textoRestante(const Duration(minutes: 15)), '15:00');
      expect(ControlIntentos.textoRestante(const Duration(minutes: 3, seconds: 4, milliseconds: 200)), '03:05');
      expect(ControlIntentos.textoRestante(Duration.zero), '00:00');
    });
  });

  group('Aviso al Worker', () {
    test('POST JSON solo con correo y tipo; sin URL HTTPS no se envía', () async {
      final pedidos = <http.Request>[];
      final cliente = MockClient((r) async {
        pedidos.add(r);
        return http.Response('{"estado":"recibida"}', 202);
      });
      await AlertaIntentosWorker(urlBase: 'https://w.ejemplo.test/', cliente: cliente).enviar(' ana@ejemplo.test ');
      expect(pedidos.single.url.toString(), 'https://w.ejemplo.test/seguridad/alerta-intentos');
      expect(pedidos.single.headers['Authorization'], isNull);
      expect(pedidos.single.body, '{"correo":"ana@ejemplo.test","tipoAcceso":"app_dueno_negocio"}');
      for (final malo in ['', 'http://w.ejemplo.test', 'https://w.ejemplo.test?x=1']) {
        await AlertaIntentosWorker(urlBase: malo, cliente: cliente).enviar('a@b.test');
      }
      expect(pedidos, hasLength(1));
      // Un fallo de red no rompe el inicio de sesión.
      await AlertaIntentosWorker(urlBase: 'https://w.ejemplo.test', cliente: MockClient((_) => throw Exception('sin red')))
          .enviar('a@b.test');
    });
  });

  group('Pantalla de acceso', () {
    late _AuthFalla auth;
    late _AlertaFalsa alertas;
    late DateTime ahora;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      auth = _AuthFalla();
      alertas = _AlertaFalsa();
      ahora = inicio;
    });

    Future<void> abrir(WidgetTester tester) async {
      await tester.pumpWidget(ProviderScope(
        overrides: [
          proveedorAutenticacionRepositorio.overrideWithValue(auth),
          proveedorAlertaIntentos.overrideWithValue(alertas),
          proveedorRelojAcceso.overrideWithValue(() => ahora),
        ],
        child: const EventaFlexApp(),
      ));
      await pulsar(tester, find.text('Iniciar sesión'));
    }

    Future<void> intentar(WidgetTester tester) async {
      await tester.enterText(campo('correo'), 'ana@ejemplo.test');
      await tester.enterText(find.byType(TextFormField).last, 'equivocada1');
      await pulsar(tester, campo('validar'));
    }

    ElevatedButton boton(WidgetTester tester) => tester.widget<ElevatedButton>(campo('validar'));

    testWidgets('5 fallos: bloquea el botón 15 minutos, muestra el tiempo y avisa una sola vez', (tester) async {
      await abrir(tester);
      for (var i = 0; i < 3; i++) {
        await intentar(tester);
      }
      expect(find.textContaining('Te quedan 2 intentos antes de un bloqueo de 15 minutos.'), findsOneWidget);
      await intentar(tester);
      expect(find.textContaining('Te queda 1 intento'), findsOneWidget);
      await intentar(tester);

      expect(auth.ingresos, 5);
      expect(find.byKey(const ValueKey('bloqueo-acceso')), findsOneWidget);
      expect(find.textContaining('Podrás intentarlo de nuevo en 15:00.'), findsOneWidget);
      expect(boton(tester).onPressed, isNull);
      expect(alertas.enviadas, ['ana@ejemplo.test']);

      // El tiempo restante avanza en pantalla.
      ahora = inicio.add(const Duration(minutes: 5, seconds: 30));
      await tester.pump(const Duration(seconds: 1));
      expect(find.textContaining('Podrás intentarlo de nuevo en 09:30.'), findsOneWidget);

      // Recuperar la contraseña sigue disponible durante el bloqueo.
      expect(tester.widget<TextButton>(campo('olvide-contrasena')).onPressed, isNotNull);

      // Pasados los 15 minutos se puede volver a intentar.
      ahora = inicio.add(ControlIntentos.duracionBloqueo);
      await tester.pump(const Duration(seconds: 1));
      expect(find.byKey(const ValueKey('bloqueo-acceso')), findsNothing);
      auth.codigo = null;
      await intentar(tester);
      expect(auth.ingresos, 6);
      expect(alertas.enviadas, hasLength(1));
    });

    testWidgets('too-many-requests de Firebase bloquea y avisa de inmediato', (tester) async {
      auth.codigo = 'too-many-requests';
      await abrir(tester);
      await intentar(tester);
      expect(find.byKey(const ValueKey('bloqueo-acceso')), findsOneWidget);
      expect(boton(tester).onPressed, isNull);
      expect(alertas.enviadas, ['ana@ejemplo.test']);
    });

    testWidgets('un error de red no cuenta como intento fallido', (tester) async {
      auth.codigo = 'network-request-failed';
      await abrir(tester);
      for (var i = 0; i < 6; i++) {
        await intentar(tester);
      }
      expect(find.byKey(const ValueKey('bloqueo-acceso')), findsNothing);
      expect(alertas.enviadas, isEmpty);
    });

    testWidgets('el bloqueo sobrevive a cerrar y abrir la app', (tester) async {
      SharedPreferences.setMockInitialValues({
        'acceso.fallidos': 0,
        'acceso.bloqueoHasta': inicio.add(const Duration(minutes: 10)).millisecondsSinceEpoch,
      });
      await abrir(tester);
      expect(find.textContaining('Podrás intentarlo de nuevo en 10:00.'), findsOneWidget);
      expect(boton(tester).onPressed, isNull);
    });

    testWidgets('recuperación: valida el correo y responde igual exista o no la cuenta', (tester) async {
      await abrir(tester);
      await pulsar(tester, find.text('¿Olvidaste tu contraseña?'));
      await tester.enterText(campo('correo'), 'no-es-correo');
      await pulsar(tester, campo('validar'));
      expect(auth.recuperaciones, isEmpty);

      await tester.enterText(campo('correo'), 'existe@ejemplo.test');
      await pulsar(tester, campo('validar'));
      expect(find.text(mensajeRecuperacionNeutro), findsOneWidget);

      ScaffoldMessenger.of(tester.element(campo('validar'))).removeCurrentSnackBar();
      await tester.pumpAndSettle();
      auth.codigoRecuperacion = 'user-not-found';
      await tester.enterText(campo('correo'), 'nadie@ejemplo.test');
      await pulsar(tester, campo('validar'));
      expect(find.text(mensajeRecuperacionNeutro), findsOneWidget);
      expect(find.textContaining('No existe'), findsNothing);
      expect(auth.recuperaciones, ['existe@ejemplo.test', 'nadie@ejemplo.test']);
    });

    testWidgets('un correo sin cuenta en el login no se distingue de una contraseña errónea', (tester) async {
      auth.codigo = 'user-not-found';
      await abrir(tester);
      await intentar(tester);
      expect(find.textContaining('Correo o contraseña incorrectos.'), findsOneWidget);
      expect(find.textContaining('No existe'), findsNothing);
    });
  });
}
