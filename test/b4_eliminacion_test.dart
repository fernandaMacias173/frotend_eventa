import 'dart:convert';
import 'dart:io';

import 'package:eventaflex/core/tema/tema_app.dart';
import 'package:eventaflex/datos/repositorios/autenticacion_repositorio.dart';
import 'package:eventaflex/datos/servicios/eliminacion_cuenta.dart';
import 'package:eventaflex/funciones/perfil/pantallas/pantalla_privacidad_cuenta.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Worker simulado: responde la secuencia indicada y registra las llamadas.
class _Worker {
  _Worker(this.respuestas);
  final List<Object> respuestas; // http.Response o una excepción a lanzar
  final pedidos = <http.Request>[];

  MockClient get cliente => MockClient((r) async {
        pedidos.add(r);
        final siguiente = respuestas.isEmpty ? _json(200, 'en_proceso') : respuestas.removeAt(0);
        if (siguiente is Exception) throw siguiente;
        return siguiente as http.Response;
      });
}

http.Response _json(int estado, String valor) =>
    http.Response(jsonEncode({'estado': valor, 'paso': 'subcolecciones'}), estado);

EliminacionWorker _servicio(
  _Worker w, {
  String url = 'https://eventaflex.ejemplo.workers.dev',
  String? token = 'token-fresco',
  void Function()? alLimpiar,
}) =>
    EliminacionWorker(
      urlBase: url,
      obtenerToken: () async => token,
      limpiarLocal: () async => alLimpiar?.call(),
      cliente: w.cliente,
      espera: Duration.zero,
    );

class _AuthFalsa extends AutenticacionRepositorioFalso {
  var cierres = 0;
  @override
  Future<void> cerrarSesion() async => cierres++;
}

void main() {
  group('Servicio de borrado contra el Worker (B4)', () {
    test('solo HTTPS configurado está disponible', () {
      final w = _Worker([]);
      expect(_servicio(w).disponible, isTrue);
      for (final malo in ['', 'http://inseguro.dev', 'no es url', 'https://x.dev?a=1']) {
        expect(_servicio(w, url: malo).disponible, isFalse, reason: malo);
      }
      // Sin --dart-define la app no promete borrado automático.
      expect(urlWorkerEventaFlex, isEmpty);
    });

    test('repite lotes hasta completada, con el mismo token, y limpia lo local al final', () async {
      final w = _Worker([_json(200, 'en_proceso'), _json(409, 'en_proceso'), _json(200, 'en_proceso'), _json(200, 'completada')]);
      var limpiezas = 0;
      await _servicio(w, alLimpiar: () => limpiezas++).solicitar();
      expect(w.pedidos, hasLength(4));
      for (final p in w.pedidos) {
        expect(p.method, 'POST');
        expect(p.url.toString(), 'https://eventaflex.ejemplo.workers.dev/cuenta/eliminar');
        expect(p.headers['Authorization'], 'Bearer token-fresco');
        expect(p.body, isEmpty); // ningún dato personal viaja en la petición
      }
      expect(limpiezas, 1);
    });

    test('401 pide reautenticar; 403 remite a soporte; nada se limpia', () async {
      var limpiezas = 0;
      await expectLater(
        _servicio(_Worker([http.Response('{"error":"reautenticacion"}', 401)]), alLimpiar: () => limpiezas++).solicitar(),
        throwsA(isA<ErrorEliminacion>().having((e) => e.mensaje, 'mensaje', contains('contraseña'))),
      );
      await expectLater(
        _servicio(_Worker([http.Response('{}', 403)])).solicitar(),
        throwsA(isA<ErrorEliminacion>().having((e) => e.mensaje, 'mensaje', contains('soporteeventaflex@gmail.com'))),
      );
      expect(limpiezas, 0);
    });

    test('fallos de red o 5xx: reintenta y, si persisten, avisa que quedó en curso', () async {
      final recupera = _Worker([const SocketException('sin red'), http.Response('', 503), _json(200, 'completada')]);
      await _servicio(recupera).solicitar();
      expect(recupera.pedidos, hasLength(3));

      final caido = _Worker([http.Response('', 503), http.Response('', 502), http.Response('', 503)]);
      await expectLater(
        _servicio(caido).solicitar(),
        throwsA(isA<ErrorEliminacion>().having((e) => e.mensaje, 'mensaje', contains('en curso'))),
      );
    });

    test('sin token (sesión cerrada) no llama al Worker', () async {
      final w = _Worker([]);
      await expectLater(_servicio(w, token: null).solicitar(), throwsA(isA<ErrorEliminacion>()));
      expect(w.pedidos, isEmpty);
    });

    test('limpieza local: borra solo las claves y fotos de ese uid', () async {
      SharedPreferences.setMockInitialValues({
        'combos.uidA': '[]',
        'caja.uidA.topeCentavos': 100,
        'hojaRuta.uidA.e1': '{}',
        'seguridad.uidA.bloqueoApp': true,
        'tarjetaEstado.ultima.uidA': '2026-12-06',
        'combos.uidB': '[]',
        'apariencia.modo': 'oscuro',
      });
      final base = await Directory.systemTemp.createTemp('b4_');
      addTearDown(() => base.delete(recursive: true));
      await Directory('${base.path}/portafolio/uidA').create(recursive: true);
      await File('${base.path}/portafolio/uidA/f.jpg').writeAsBytes([1, 2, 3]);
      await Directory('${base.path}/portafolio/uidB').create(recursive: true);

      await limpiarDatosLocales('uidA', carpetaBase: () async => base);

      final p = await SharedPreferences.getInstance();
      expect(p.getKeys(), {'combos.uidB', 'apariencia.modo'});
      expect(await Directory('${base.path}/portafolio/uidA').exists(), isFalse);
      expect(await Directory('${base.path}/portafolio/uidB').exists(), isTrue);
    });
  });

  group('Pantalla: Eliminar mi cuenta y datos con el Worker', () {
    Future<void> confirmarTodo(WidgetTester tester) async {
      await tester.tap(find.byKey(const ValueKey('eliminar-cuenta')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('eliminar-continuar')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('eliminar-palabra')), 'ELIMINAR');
      await tester.enterText(find.byKey(const ValueKey('eliminar-contrasena')), 'secreta123');
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('eliminar-confirmar')));
    }

    Widget app(_AuthFalsa auth, EliminacionCuenta servicio) => ProviderScope(
          overrides: [
            proveedorAutenticacionRepositorio.overrideWithValue(auth),
            proveedorEliminacionCuenta.overrideWithValue(servicio),
          ],
          child: MaterialApp(
            theme: TemaEventa.claro,
            home: Builder(
              builder: (c) => Scaffold(
                body: Center(
                  child: TextButton(
                    key: const ValueKey('abrir-privacidad'),
                    onPressed: () => Navigator.of(c).push(
                      MaterialPageRoute<void>(builder: (_) => const PantallaPrivacidadCuenta()),
                    ),
                    child: const Text('Inicio (acceso)'),
                  ),
                ),
              ),
            ),
          ),
        );

    testWidgets('completada: cierra sesión, vuelve a la raíz (acceso) y lo confirma', (tester) async {
      final auth = _AuthFalsa();
      final w = _Worker([_json(200, 'en_proceso'), _json(200, 'completada')]);
      await tester.pumpWidget(app(auth, _servicio(w)));
      await tester.tap(find.byKey(const ValueKey('abrir-privacidad')));
      await tester.pumpAndSettle();
      await confirmarTodo(tester);
      await tester.pumpAndSettle();
      expect(w.pedidos, hasLength(2));
      expect(auth.cierres, 1);
      expect(find.byType(PantallaPrivacidadCuenta), findsNothing);
      expect(find.text('Inicio (acceso)'), findsOneWidget);
      expect(find.text('Tu cuenta y todos tus datos se eliminaron.'), findsOneWidget);
    });

    testWidgets('error del Worker: no cierra sesión y muestra el mensaje', (tester) async {
      final auth = _AuthFalsa();
      final w = _Worker([http.Response('{"error":"reautenticacion"}', 401)]);
      await tester.pumpWidget(app(auth, _servicio(w)));
      await tester.tap(find.byKey(const ValueKey('abrir-privacidad')));
      await tester.pumpAndSettle();
      await confirmarTodo(tester);
      await tester.pumpAndSettle();
      expect(auth.cierres, 0);
      expect(find.byType(PantallaPrivacidadCuenta), findsOneWidget);
      expect(find.textContaining('Confirma de nuevo tu contraseña'), findsOneWidget);
    });

    testWidgets('contraseña incorrecta: no llama al Worker', (tester) async {
      final auth = _AuthFalsa()..contrasenaValida = 'otra';
      final w = _Worker([_json(200, 'completada')]);
      await tester.pumpWidget(app(auth, _servicio(w)));
      await tester.tap(find.byKey(const ValueKey('abrir-privacidad')));
      await tester.pumpAndSettle();
      await confirmarTodo(tester);
      await tester.pumpAndSettle();
      expect(w.pedidos, isEmpty);
      expect(auth.cierres, 0);
    });
  });
}
