// v2.27: soporte técnico remoto en la app (código de un solo uso, desbloqueo
// por soporte, orden de re-sincronización y reporte técnico). Sin red real.
import 'dart:convert';

import 'package:eventaflex/datos/repositorios/autenticacion_repositorio.dart';
import 'package:eventaflex/datos/repositorios/soporte_repositorio.dart';
import 'package:eventaflex/datos/servicios/intentos_acceso_servicio.dart';
import 'package:eventaflex/datos/servicios/soporte_remoto_servicio.dart';
import 'package:eventaflex/funciones/clientes_finanzas/pantallas/pantalla_clientes.dart' show proveedorAbrirEnlace;
import 'package:eventaflex/logica/soporte_remoto.dart';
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

class _AuthFalla extends AutenticacionRepositorioFalso {
  @override
  Future<void> iniciarSesion({required String correo, required String contrasena}) async =>
      throw FirebaseAuthException(code: 'invalid-credential');
}

class _AlertaMuda implements AlertaIntentos {
  @override
  Future<void> enviar(String correo) async {}
}

class _RemotoFalso implements SoporteRemotoApp {
  ResultadoCanje resultado = ResultadoCanje.actualizada;
  bool? desbloqueo = true;
  final canjes = <(String, String, String)>[];
  final consultas = <(String, DateTime)>[];
  ResultadoVerificacion verificacion = const ResultadoVerificacion(EstadoVerificacion.existe, whatsapp: '593900000000');
  final verificados = <String>[];

  @override
  Future<ResultadoVerificacion> verificarNegocio(String dato) async {
    verificados.add(dato);
    return verificacion;
  }

  @override
  Future<ResultadoCanje> canjear({required String correo, required String codigo, required String clave}) async {
    canjes.add((correo, codigo, clave));
    return resultado;
  }

  @override
  Future<bool?> desbloqueado({required String correo, required DateTime desde}) async {
    consultas.add((correo, desde));
    return desbloqueo;
  }
}

void main() {
  group('lógica', () {
    test('el código se normaliza igual que en el Worker', () {
      expect(CodigoSoporte.normalizar(' k7pm-3qxd '), 'K7PM3QXD');
      expect(CodigoSoporte.normalizar('K7PM 3QXD'), 'K7PM3QXD');
      expect(CodigoSoporte.normalizar('K7PM-3QX'), isNull);
      expect(CodigoSoporte.validar(''), isNotNull);
      expect(CodigoSoporte.validar('K7PM-3QXD'), isNull);
      expect(CodigoSoporte.confirmar('a', 'b'), isNotNull);
      expect(CodigoSoporte.confirmar('clave1', 'clave1'), isNull);
    });

    test('la orden de re-sincronizar se aplica una vez y una vieja no se repite tras reinstalar', () {
      const dia = 86400000;
      const ahora = 100 * dia;
      expect(OrdenResincronizacion.debeAplicar(ordenMs: null, aplicadaMs: null, ahoraMs: ahora), isFalse);
      expect(OrdenResincronizacion.debeAplicar(ordenMs: ahora - dia, aplicadaMs: null, ahoraMs: ahora), isTrue);
      expect(OrdenResincronizacion.debeAplicar(ordenMs: ahora - 8 * dia, aplicadaMs: null, ahoraMs: ahora), isFalse);
      expect(OrdenResincronizacion.debeAplicar(ordenMs: ahora - dia, aplicadaMs: ahora - dia, ahoraMs: ahora), isFalse);
      expect(OrdenResincronizacion.debeAplicar(ordenMs: ahora, aplicadaMs: ahora - dia, ahoraMs: ahora), isTrue);
    });

    test('el tipo técnico sugiere la emergencia y solo viaja con categoría técnica', () {
      expect(SubtipoTecnico.prioridad('sincronizacion'), 'critica');
      expect(SubtipoTecnico.prioridad('almacenamiento'), 'media');
      expect(SubtipoTecnico.prioridad('red'), 'baja');
      const base = (nombreNegocio: 'Dulce', prioridad: 'media', mensaje: 'La agenda no carga desde ayer.');
      final tecnico = SolicitudNegocio(
          nombreNegocio: base.nombreNegocio, categoria: 'tecnico', prioridad: base.prioridad, mensaje: base.mensaje,
          subtipo: 'red');
      expect(tecnico.aMapa('n1')['subtipo'], 'red');
      final cobro = SolicitudNegocio(
          nombreNegocio: base.nombreNegocio, categoria: 'cobro', prioridad: base.prioridad, mensaje: base.mensaje,
          subtipo: 'red');
      expect(cobro.aMapa('n1').containsKey('subtipo'), isFalse);
    });
  });

  group('cliente del Worker: verificar negocio', () {
    test('existe → número del Worker; no existe, 429 o sin red se distinguen', () async {
      var respuesta = http.Response('{"existe":true,"whatsapp":"593900000000"}', 200);
      late http.Request pedido;
      final s = SoporteRemotoWorkerApp(
        urlBase: 'https://w.ejemplo.test',
        cliente: MockClient((r) async {
          pedido = r;
          return respuesta;
        }),
      );
      final ok = await s.verificarNegocio(' ana@ejemplo.test ');
      expect((ok.estado, ok.whatsapp), (EstadoVerificacion.existe, '593900000000'));
      expect(pedido.url.path, '/cuenta/verificar-negocio');
      expect(pedido.headers['Authorization'], isNull);
      expect(jsonDecode(pedido.body), {'dato': 'ana@ejemplo.test'});
      respuesta = http.Response('{"existe":false}', 200);
      expect((await s.verificarNegocio('x@y.test')).estado, EstadoVerificacion.noExiste);
      respuesta = http.Response('{"existe":true,"whatsapp":"<script>"}', 200);
      expect((await s.verificarNegocio('x@y.test')).estado, EstadoVerificacion.noDisponible);
      respuesta = http.Response('{}', 429);
      expect((await s.verificarNegocio('x@y.test')).estado, EstadoVerificacion.demasiados);
      final sinRed = SoporteRemotoWorkerApp(urlBase: 'https://w.ejemplo.test', cliente: MockClient((_) => throw Exception()));
      expect((await sinRed.verificarNegocio('x@y.test')).estado, EstadoVerificacion.sinConexion);
    });

    test('validación y mensaje prellenado', () {
      expect(RecuperacionWhatsapp.validar(''), isNotNull);
      expect(RecuperacionWhatsapp.validar('ana@ejemplo.test'), isNull);
      expect(RecuperacionWhatsapp.validar('+593 99 123 4567'), isNull);
      expect(RecuperacionWhatsapp.validar('123'), isNotNull);
      expect(RecuperacionWhatsapp.mensaje(' ana@ejemplo.test '), endsWith('registrado con: ana@ejemplo.test'));
    });
  });

  group('cliente del Worker', () {
    test('canje: POST sin sesión con el código normalizado; 400 y sin red se distinguen', () async {
      final pedidos = <http.Request>[];
      var estado = 200;
      final cliente = MockClient((r) async {
        pedidos.add(r);
        return http.Response('{}', estado);
      });
      final s = SoporteRemotoWorkerApp(urlBase: 'https://w.ejemplo.test/', cliente: cliente);
      expect(await s.canjear(correo: ' ana@ejemplo.test ', codigo: 'k7pm-3qxd', clave: 'nueva1'), ResultadoCanje.actualizada);
      expect(pedidos.single.url.toString(), 'https://w.ejemplo.test/cuenta/recuperar');
      expect(pedidos.single.headers['Authorization'], isNull);
      expect(jsonDecode(pedidos.single.body), {'correo': 'ana@ejemplo.test', 'codigo': 'K7PM3QXD', 'clave': 'nueva1'});
      estado = 400;
      expect(await s.canjear(correo: 'a@b.test', codigo: 'K7PM3QXD', clave: 'x12345'), ResultadoCanje.codigoInvalido);
      estado = 429;
      expect(await s.canjear(correo: 'a@b.test', codigo: 'K7PM3QXD', clave: 'x12345'), ResultadoCanje.demasiados);
      final sinRed = SoporteRemotoWorkerApp(urlBase: 'https://w.ejemplo.test', cliente: MockClient((_) => throw Exception()));
      expect(await sinRed.canjear(correo: 'a@b.test', codigo: 'K7PM3QXD', clave: 'x12345'), ResultadoCanje.sinConexion);
      expect(await SoporteRemotoWorkerApp(urlBase: '').canjear(correo: 'a@b.test', codigo: 'K7PM3QXD', clave: 'x12345'),
          ResultadoCanje.noDisponible);
    });

    test('estado del bloqueo: envía el inicio en segundos y lee la respuesta', () async {
      late http.Request pedido;
      final s = SoporteRemotoWorkerApp(
        urlBase: 'https://w.ejemplo.test',
        cliente: MockClient((r) async {
          pedido = r;
          return http.Response('{"desbloqueado":true}', 200);
        }),
      );
      expect(await s.desbloqueado(correo: 'ana@ejemplo.test', desde: DateTime.utc(2026, 12, 6, 15)), isTrue);
      expect(pedido.url.path, '/seguridad/estado-bloqueo');
      expect(jsonDecode(pedido.body), {
        'correo': 'ana@ejemplo.test',
        'tipoAcceso': 'app_dueno_negocio',
        'desde': DateTime.utc(2026, 12, 6, 15).millisecondsSinceEpoch ~/ 1000,
      });
      final caido = SoporteRemotoWorkerApp(urlBase: 'https://w.ejemplo.test', cliente: MockClient((_) async => http.Response('', 503)));
      expect(await caido.desbloqueado(correo: 'a@b.test', desde: DateTime.utc(2026)), isNull);
    });
  });

  group('pantallas', () {
    final inicio = DateTime.utc(2026, 12, 6, 15);
    late _RemotoFalso remoto;
    late DateTime ahora;
    late List<Uri> enlaces;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      enlaces = [];
      remoto = _RemotoFalso();
      ahora = inicio;
    });

    Future<void> abrir(WidgetTester tester) async {
      await tester.pumpWidget(ProviderScope(
        overrides: [
          proveedorAutenticacionRepositorio.overrideWithValue(_AuthFalla()),
          proveedorAlertaIntentos.overrideWithValue(_AlertaMuda()),
          proveedorRelojAcceso.overrideWithValue(() => ahora),
          proveedorSoporteRemotoApp.overrideWithValue(remoto),
          proveedorAbrirEnlace.overrideWithValue((uri) async {
            enlaces.add(uri);
            return true;
          }),
        ],
        child: const EventaFlexApp(),
      ));
      await pulsar(tester, find.text('Iniciar sesión'));
    }

    testWidgets('código de soporte: valida, canjea y vuelve al inicio con el correo', (tester) async {
      await abrir(tester);
      await tester.enterText(campo('correo'), 'ana@ejemplo.test');
      await pulsar(tester, campo('codigo-soporte'));
      expect(tester.widget<TextFormField>(campo('codigo-correo')).controller!.text, 'ana@ejemplo.test');
      await tester.enterText(campo('codigo-codigo'), 'k7pm-3qxd');
      await tester.enterText(campo('codigo-clave'), 'nueva123');
      await tester.enterText(campo('codigo-confirmacion'), 'otra123');
      await pulsar(tester, campo('codigo-enviar'));
      expect(find.text('Las contraseñas no coinciden.'), findsOneWidget);
      expect(remoto.canjes, isEmpty);

      remoto.resultado = ResultadoCanje.codigoInvalido;
      await tester.enterText(campo('codigo-confirmacion'), 'nueva123');
      await pulsar(tester, campo('codigo-enviar'));
      expect(find.byKey(const ValueKey('codigo-error')), findsOneWidget);

      remoto.resultado = ResultadoCanje.actualizada;
      await pulsar(tester, campo('codigo-enviar'));
      expect(remoto.canjes.last, ('ana@ejemplo.test', 'k7pm-3qxd', 'nueva123'));
      expect(find.byKey(const ValueKey('codigo-exito')), findsOneWidget);
      await pulsar(tester, campo('codigo-volver-login'));
      expect(campo('validar'), findsOneWidget);
    });

    testWidgets('recuperar por WhatsApp: sin negocio no abre WhatsApp; con negocio abre el número del Worker', (tester) async {
      await abrir(tester);
      await pulsar(tester, campo('olvide-contrasena'));
      await pulsar(tester, campo('recuperar-whatsapp'));
      await tester.enterText(campo('whatsapp-dato'), 'abc');
      await pulsar(tester, campo('whatsapp-verificar'));
      expect(find.textContaining('Revisa el teléfono'), findsOneWidget);
      expect(remoto.verificados, isEmpty);

      remoto.verificacion = const ResultadoVerificacion(EstadoVerificacion.noExiste);
      await tester.enterText(campo('whatsapp-dato'), 'nadie@ejemplo.test');
      await pulsar(tester, campo('whatsapp-verificar'));
      expect(find.byKey(const ValueKey('whatsapp-error')), findsOneWidget);
      expect(find.textContaining('No hay ningún negocio activo'), findsOneWidget);
      expect(enlaces, isEmpty, reason: 'sin negocio no se abre WhatsApp');

      remoto.verificacion = const ResultadoVerificacion(EstadoVerificacion.existe, whatsapp: '593900000000');
      await tester.enterText(campo('whatsapp-dato'), '099 123 4567');
      await pulsar(tester, campo('whatsapp-verificar'));
      expect(remoto.verificados.last, '099 123 4567');
      expect(enlaces.single.host, 'wa.me');
      expect(enlaces.single.path, '/593900000000');
      expect(enlaces.single.queryParameters['text'], contains('099 123 4567'));
      expect(find.byKey(const ValueKey('whatsapp-enviado')), findsOneWidget);
      await pulsar(tester, campo('whatsapp-ya-tengo-codigo'));
      expect(campo('codigo-codigo'), findsOneWidget);
    });

    testWidgets('el inicio de sesión sigue mostrando "Tengo un código de soporte"', (tester) async {
      await abrir(tester);
      expect(campo('codigo-soporte'), findsOneWidget);
      expect(campo('recuperar-whatsapp'), findsNothing, reason: 'solo en "¿Olvidaste tu contraseña?"');
    });

    testWidgets('bloqueado: "Ya me desbloquearon" consulta al Worker y reabre el ingreso', (tester) async {
      await abrir(tester);
      await tester.enterText(campo('correo'), 'ana@ejemplo.test');
      for (var i = 0; i < 5; i++) {
        await tester.enterText(find.byType(TextFormField).last, 'equivocada1');
        await pulsar(tester, campo('validar'));
      }
      expect(campo('bloqueo-acceso'), findsOneWidget);
      expect(tester.widget<ElevatedButton>(campo('validar')).onPressed, isNull);

      remoto.desbloqueo = false;
      await pulsar(tester, campo('ya-desbloquearon'));
      expect(find.textContaining('Aún no hay un desbloqueo'), findsOneWidget);
      expect(campo('bloqueo-acceso'), findsOneWidget);
      // Consulta con el inicio del bloqueo, no con la hora actual.
      expect(remoto.consultas.last, ('ana@ejemplo.test', inicio));

      remoto.desbloqueo = true;
      await pulsar(tester, campo('ya-desbloquearon'));
      expect(find.textContaining('Soporte desbloqueó tu acceso'), findsOneWidget);
      expect(campo('bloqueo-acceso'), findsNothing);
      expect(tester.widget<ElevatedButton>(campo('validar')).onPressed, isNotNull);
    });
  });
}
