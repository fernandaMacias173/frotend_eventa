// v2.30 (DERCAS 5.1 y 24.3): entrada de la App Web, sin registro y con la
// puerta del acceso web pagado. Sin red ni Firebase: Worker y sesión falsos.
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:eventaflex/datos/repositorios/autenticacion_repositorio.dart';
import 'package:eventaflex/datos/repositorios/perfil_repositorio.dart';
import 'package:eventaflex/datos/repositorios/sesion_web_repositorio.dart';
import 'package:eventaflex/datos/servicios/intentos_acceso_servicio.dart';
import 'package:eventaflex/datos/servicios/sesion_web_servicio.dart';
import 'package:eventaflex/funciones/clientes_finanzas/pantallas/pantalla_clientes.dart' show proveedorAbrirEnlace;
import 'package:eventaflex/funciones/web/pantallas/app_web.dart';
import 'package:eventaflex/logica/acceso_web.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'apoyo/perfil_falso.dart';
import 'widget_test.dart' show campo, pulsar;

class _SesionFalsa implements SesionWebRepositorio {
  final _cambios = StreamController<CuentaWeb?>.broadcast();
  final canjes = <String>[];
  int cierres = 0;
  String? token = 'id-token';

  void emitir(CuentaWeb? c) => _cambios.add(c);

  @override
  Stream<CuentaWeb?> get cambios async* {
    yield null;
    yield* _cambios.stream;
  }

  @override
  Future<String?> tokenId() async => token;

  @override
  Future<void> canjear(String token) async {
    canjes.add(token);
    emitir(const CuentaWeb(uid: 'u1', correo: 'dueno@negocio.ec', web: true));
  }

  @override
  Future<void> cerrar() async {
    cierres++;
    emitir(null);
  }
}

/// Inicia sesión con contraseña: la sesión aparece sin la marca web.
class _AuthWeb extends AutenticacionRepositorioFalso {
  _AuthWeb(this.sesion);
  final _SesionFalsa sesion;

  @override
  Future<void> iniciarSesion({required String correo, required String contrasena}) async =>
      sesion.emitir(CuentaWeb(uid: 'u1', correo: correo.trim(), web: false));
}

class _WorkerFalso implements SesionWebServicio {
  _WorkerFalso(this.resultado);
  ResultadoSesionWeb resultado;
  final tokens = <String>[];

  @override
  Future<ResultadoSesionWeb> solicitar(String tokenId) async {
    tokens.add(tokenId);
    return resultado;
  }
}

class _AlertaMuda implements AlertaIntentos {
  @override
  Future<void> enviar(String correo) async {}
}

Future<(_SesionFalsa, _WorkerFalso)> montarWeb(
  WidgetTester tester,
  ResultadoSesionWeb resultado, {
  List<Uri>? enlaces,
  PerfilRepositorio? perfil,
}) async {
  SharedPreferences.setMockInitialValues({});
  tester.view.physicalSize = const Size(1280, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final sesion = _SesionFalsa(), worker = _WorkerFalso(resultado);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      proveedorSesionWebRepositorio.overrideWithValue(sesion),
      proveedorSesionWebServicio.overrideWithValue(worker),
      proveedorAutenticacionRepositorio.overrideWithValue(_AuthWeb(sesion)),
      proveedorAlertaIntentos.overrideWithValue(_AlertaMuda()),
      proveedorAbrirEnlace.overrideWithValue((uri) async {
        enlaces?.add(uri);
        return true;
      }),
      if (perfil != null) proveedorPerfilRepositorio.overrideWithValue(perfil),
    ],
    child: const EventaFlexWeb(),
  ));
  await tester.pumpAndSettle();
  return (sesion, worker);
}

Future<void> entrar(WidgetTester tester) async {
  await tester.enterText(campo('correo'), 'dueno@negocio.ec');
  await tester.enterText(campo('contrasena'), 'secreta123');
  await pulsar(tester, campo('validar'));
}

void main() {
  group('respuesta del Worker', () {
    test('solo un 200 autorizado con token abre la web', () {
      final ok = ResultadoSesionWeb.desdeRespuesta(200, '{"estado":"autorizada","token":"abc"}');
      expect((ok.motivo, ok.token), (MotivoAccesoWeb.autorizada, 'abc'));
      expect(ResultadoSesionWeb.desdeRespuesta(200, '{"estado":"autorizada"}').motivo, MotivoAccesoWeb.noDisponible);
      expect(ResultadoSesionWeb.desdeRespuesta(200, 'no es json').motivo, MotivoAccesoWeb.noDisponible);
    });

    test('motivos de rechazo y WhatsApp de soporte validado', () {
      final pago = ResultadoSesionWeb.desdeRespuesta(403, '{"error":"sin_acceso_web","whatsapp":"593991234567"}');
      expect((pago.motivo, pago.whatsapp), (MotivoAccesoWeb.sinAccesoWeb, '593991234567'));
      final susp = ResultadoSesionWeb.desdeRespuesta(403, '{"error":"suspendido","whatsapp":"wa.me/x"}');
      expect((susp.motivo, susp.whatsapp), (MotivoAccesoWeb.suspendido, null));
      expect(ResultadoSesionWeb.desdeRespuesta(403, '{"error":"en_eliminacion"}').motivo, MotivoAccesoWeb.enEliminacion);
      expect(ResultadoSesionWeb.desdeRespuesta(403, '{"error":"sin_negocio"}').motivo, MotivoAccesoWeb.sinNegocio);
      expect(ResultadoSesionWeb.desdeRespuesta(403, '{"error":"cuenta_no_permitida"}').motivo,
          MotivoAccesoWeb.cuentaNoPermitida);
      expect(ResultadoSesionWeb.desdeRespuesta(403, '{}').motivo, MotivoAccesoWeb.noDisponible);
      expect(ResultadoSesionWeb.desdeRespuesta(401, '').motivo, MotivoAccesoWeb.sesionVencida);
      expect(ResultadoSesionWeb.desdeRespuesta(429, '').motivo, MotivoAccesoWeb.demasiados);
      expect(ResultadoSesionWeb.desdeRespuesta(503, '').motivo, MotivoAccesoWeb.noDisponible);
    });

    test('el cliente envía el ID token por POST a /cuenta/sesion-web', () async {
      late http.Request enviada;
      final w = SesionWebWorker(
        urlBase: 'https://worker.ejemplo.dev/',
        cliente: MockClient((r) async {
          enviada = r;
          return http.Response('{"estado":"autorizada","token":"t"}', 200);
        }),
      );
      expect((await w.solicitar('id1')).motivo, MotivoAccesoWeb.autorizada);
      expect(enviada.method, 'POST');
      expect(enviada.url.toString(), 'https://worker.ejemplo.dev/cuenta/sesion-web');
      expect(enviada.headers['Authorization'], 'Bearer id1');
      expect(enviada.body, isEmpty);
    });

    test('sin URL https no llama; sin red avisa', () async {
      var llamadas = 0;
      final cliente = MockClient((_) async {
        llamadas++;
        throw http.ClientException('sin red');
      });
      expect((await SesionWebWorker(urlBase: '', cliente: cliente).solicitar('t')).motivo, MotivoAccesoWeb.noDisponible);
      expect(llamadas, 0);
      expect((await SesionWebWorker(urlBase: 'https://w.dev', cliente: cliente).solicitar('t')).motivo,
          MotivoAccesoWeb.sinConexion);
    });
  });

  group('entrada web', () {
    testWidgets('solo inicio de sesión: no hay botón de crear cuenta', (tester) async {
      await montarWeb(tester, const ResultadoSesionWeb(MotivoAccesoWeb.autorizada, token: 't'));
      expect(find.text('Inicia sesión'), findsOneWidget);
      expect(find.text('Crear cuenta'), findsNothing);
      expect(find.byKey(const ValueKey('sin-registro-web')), findsOneWidget);
      expect(find.text('Entra con la misma cuenta que usas en tu teléfono.'), findsOneWidget);
    });

    testWidgets('sin acceso web: aviso de función de pago, WhatsApp y sesión cerrada', (tester) async {
      final enlaces = <Uri>[];
      final (sesion, worker) = await montarWeb(
          tester, const ResultadoSesionWeb(MotivoAccesoWeb.sinAccesoWeb, whatsapp: '593991234567'),
          enlaces: enlaces);
      await entrar(tester);
      expect(worker.tokens, ['id-token']);
      expect(sesion.cierres, 1, reason: 'no se queda con sesión ni carga datos');
      expect(sesion.canjes, isEmpty);
      expect(find.text('El acceso web es una función de pago'), findsOneWidget);
      expect(find.byKey(const ValueKey('telefono-sigue-igual')), findsOneWidget);

      await pulsar(tester, find.byKey(const ValueKey('whatsapp-acceso-web')));
      expect(enlaces.single.host, 'wa.me');
      expect(enlaces.single.path, '/593991234567');
      expect(enlaces.single.queryParameters['text'], contains('activar el acceso web'));
      expect(enlaces.single.queryParameters['text'], contains('dueno@negocio.ec'));

      await pulsar(tester, find.byKey(const ValueKey('volver-inicio-web')));
      expect(find.text('Inicia sesión'), findsOneWidget);
    });

    testWidgets('negocio suspendido: lo explica aunque tenga acceso web', (tester) async {
      final enlaces = <Uri>[];
      final (sesion, _) = await montarWeb(
          tester, const ResultadoSesionWeb(MotivoAccesoWeb.suspendido, whatsapp: '593991234567'),
          enlaces: enlaces);
      await entrar(tester);
      expect(sesion.cierres, 1);
      expect(find.text('Tu negocio está suspendido'), findsOneWidget);
      expect(find.byKey(const ValueKey('telefono-sigue-igual')), findsNothing);
      await pulsar(tester, find.text('Escribir a soporte por WhatsApp'));
      expect(enlaces.single.queryParameters['text'], contains('suspendido'));
    });

    testWidgets('sin número de soporte no muestra el botón de WhatsApp', (tester) async {
      await montarWeb(tester, const ResultadoSesionWeb(MotivoAccesoWeb.sinAccesoWeb));
      await entrar(tester);
      expect(find.text('El acceso web es una función de pago'), findsOneWidget);
      expect(find.byKey(const ValueKey('whatsapp-acceso-web')), findsNothing);
    });

    testWidgets('inicio vencido o sin red: vuelve al formulario con un aviso', (tester) async {
      final (sesion, _) = await montarWeb(tester, const ResultadoSesionWeb(MotivoAccesoWeb.sesionVencida));
      await entrar(tester);
      expect(sesion.cierres, 1);
      expect(find.text('Inicia sesión'), findsOneWidget);
      expect(find.text('Por seguridad, vuelve a escribir tu correo y contraseña.'), findsOneWidget);
    });

    testWidgets('autorizada: canjea el token; si luego se pierde el acceso, cierra y explica', (tester) async {
      final perfil = PerfilFalso(
          errorLectura: FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied'));
      final (sesion, _) = await montarWeb(
          tester, const ResultadoSesionWeb(MotivoAccesoWeb.autorizada, token: 'token-web'),
          perfil: perfil);
      await entrar(tester);
      expect(sesion.canjes, ['token-web']);
      expect(sesion.cierres, 1, reason: 'las reglas rechazaron la lectura');
      expect(find.text('Tu sesión web se cerró'), findsOneWidget);
    });
  });
}
