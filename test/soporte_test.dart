import 'package:eventaflex/datos/repositorios/autenticacion_repositorio.dart';
import 'package:eventaflex/core/tema/tema_app.dart';
import 'package:eventaflex/datos/repositorios/catalogo_repositorio.dart';
import 'package:eventaflex/datos/repositorios/perfil_repositorio.dart';
import 'package:eventaflex/funciones/perfil/pantallas/pantalla_soporte_negocio.dart';
import 'package:eventaflex/datos/repositorios/soporte_repositorio.dart';
import 'package:eventaflex/logica/soporte.dart';
import 'package:eventaflex/main.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'apoyo/perfil_falso.dart';
import 'widget_test.dart' show campo, pulsar;

class SoporteFalso implements SoporteRepositorio {
  SoporteFalso({this.resultado = ResultadoEscritura.sincronizado, this.falla = false});

  final ResultadoEscritura resultado;
  final bool falla;
  final enviadas = <Map<String, Object>>[];

  final internas = <Map<String, Object>>[];
  final tickets = <TicketSoporte>[];

  @override
  Future<EnvioSoporte> enviarPublico(SolicitudPublica s) async {
    if (falla) throw Exception('sin permiso');
    enviadas.add(s.aMapa());
    return (id: 'abc12XyZ9', resultado: resultado);
  }

  @override
  Future<EnvioSoporte> enviarDelNegocio(SolicitudNegocio s) async {
    if (falla) throw Exception('sin permiso');
    internas.add(s.aMapa('uid-a'));
    return (id: 'int777qq', resultado: resultado);
  }

  @override
  Stream<List<TicketSoporte>> observarPropias() => Stream.value(tickets);
}

void main() {
  group('Clasificación automática (v2.11)', () {
    test('acceso y urgencia del día son críticas; técnico media; consulta baja', () {
      expect(
        {for (final t in TipoProblema.values) t.etiqueta: (t.categoria, t.prioridad)},
        {
          'Perdí acceso a mi cuenta/correo': ('acceso', 'critica'),
          'Error urgente en evento de hoy': ('tecnico', 'critica'),
          'Problema técnico': ('tecnico', 'media'),
          'Consulta general': ('consulta', 'baja'),
        },
      );
    });

    test('límites iguales a las reglas', () {
      expect(ValidacionSoporte.nombre('A'), isNotNull);
      expect(ValidacionSoporte.nombre('Dulces Ana'), isNull);
      expect(ValidacionSoporte.nombre('x' * 81), isNotNull);
      expect(ValidacionSoporte.correo('ana@'), isNotNull);
      expect(ValidacionSoporte.correo('ana@correo.ec'), isNull);
      expect(ValidacionSoporte.correo('${'x' * 95}@a.com'), isNotNull);
      expect(ValidacionSoporte.telefono('099 12'), isNotNull);
      expect(ValidacionSoporte.telefono('+593 99 123 4567'), isNull);
      expect(ValidacionSoporte.telefono('09912345ab'), isNotNull);
      expect(ValidacionSoporte.telefono('1' * 21), isNotNull);
      expect(ValidacionSoporte.mensaje('Ayuda'), isNotNull);
      expect(ValidacionSoporte.mensaje('No puedo entrar a mi cuenta'), isNull);
      expect(ValidacionSoporte.mensaje('x' * 501), isNotNull);
      expect(ValidacionSoporte.referencia('abc12XyZ9'), 'ABC12X');
    });

    test('el mapa enviado tiene solo los campos del contrato pre-login', () {
      final m = const SolicitudPublica(
        nombreNegocio: ' Dulces Ana ', correoContacto: 'ana@correo.ec ', telefonoContacto: '0991234567',
        tipo: TipoProblema.consulta, mensaje: '¿Cómo cambio mi logo?',
      ).aMapa();
      expect(m.keys.toSet(), {'nombreNegocio', 'correoContacto', 'telefonoContacto', 'categoria', 'prioridad', 'origen', 'mensaje', 'estado'});
      expect((m['nombreNegocio'], m['origen'], m['estado'], m['prioridad']), ('Dulces Ana', 'pre_login', 'abierto', 'baja'));
    });
  });

  group('Pantalla pública de Ayuda de acceso', () {
    Future<void> abrir(WidgetTester tester, SoporteFalso soporte) async {
      await tester.pumpWidget(ProviderScope(
        overrides: [
          proveedorAutenticacionRepositorio.overrideWithValue(AutenticacionRepositorioFalso()),
          proveedorSoporteRepositorio.overrideWithValue(soporte),
        ],
        child: const EventaFlexApp(),
      ));
      await pulsar(tester, find.text('Iniciar sesión'));
      expect(find.text('¿Perdiste acceso a tu correo o cuenta? Contactar soporte'), findsOneWidget);
      await pulsar(tester, campo('contactar-soporte'));
      expect(find.text('Ayuda de acceso'), findsOneWidget);
    }

    Future<void> llenar(WidgetTester tester) async {
      await tester.enterText(campo('soporte-nombre'), 'Dulces Ana');
      await tester.enterText(campo('soporte-correo'), 'ana@correo.ec');
      await tester.enterText(campo('soporte-telefono'), '+593 99 123 4567');
      await tester.enterText(campo('soporte-mensaje'), 'Perdí mi correo y no puedo recuperar la contraseña.');
    }

    testWidgets('sin sesión envía un ticket crítico y muestra referencia y contacto', (tester) async {
      final soporte = SoporteFalso();
      await abrir(tester, soporte);
      expect(campo('soporte-critica'), findsOneWidget);
      expect(campo('soporte-aviso-privacidad'), findsOneWidget);
      await pulsar(tester, campo('soporte-enviar'));
      expect(soporte.enviadas, isEmpty);
      expect(find.text('Escribe el nombre de tu negocio.'), findsOneWidget);

      await llenar(tester);
      await pulsar(tester, campo('soporte-enviar'));
      expect(soporte.enviadas.single['prioridad'], 'critica');
      expect(soporte.enviadas.single['categoria'], 'acceso');
      expect(find.text('Solicitud enviada'), findsOneWidget);
      expect(find.text('ABC12X'), findsOneWidget);
      expect(find.textContaining('WhatsApp o teléfono al +593 99 123 4567'), findsOneWidget);
      expect(find.textContaining('ana@correo.ec'), findsOneWidget);
      await pulsar(tester, campo('soporte-listo'));
      expect(find.text('Ayuda de acceso'), findsNothing);
    });

    testWidgets('consulta general se envía con prioridad baja; sin red queda pendiente', (tester) async {
      final soporte = SoporteFalso(resultado: ResultadoEscritura.pendiente);
      await abrir(tester, soporte);
      await pulsar(tester, campo('soporte-tipo'));
      await pulsar(tester, find.text('Consulta general').last);
      expect(campo('soporte-critica'), findsNothing);
      await llenar(tester);
      await pulsar(tester, campo('soporte-enviar'));
      expect((soporte.enviadas.single['categoria'], soporte.enviadas.single['prioridad']), ('consulta', 'baja'));
      expect(campo('soporte-pendiente'), findsOneWidget);
    });

    testWidgets('un rechazo se muestra como error y conserva el formulario', (tester) async {
      await abrir(tester, SoporteFalso(falla: true));
      await llenar(tester);
      await pulsar(tester, campo('soporte-enviar'));
      expect(campo('soporte-error'), findsOneWidget);
      expect(find.text('Ayuda de acceso'), findsOneWidget);
    });
  });

  group('Soporte interno con sesión (F8)', () {
    Future<void> abrir(WidgetTester tester, SoporteFalso soporte) async {
      tester.view.physicalSize = const Size(1080, 2400);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(ProviderScope(
        overrides: [
          proveedorPerfilRepositorio.overrideWithValue(PerfilFalso(negocio: negocioPrueba())),
          proveedorSoporteRepositorio.overrideWithValue(soporte),
        ],
        child: MaterialApp(theme: TemaEventa.claro, home: const PantallaSoporteNegocio()),
      ));
      await tester.pumpAndSettle();
    }

    test('el mapa del negocio lleva negocioId, origen autenticado y omite contacto vacío', () {
      final m = const SolicitudNegocio(
        nombreNegocio: 'N', categoria: 'cobro', prioridad: 'critica', mensaje: ' No cuadra el saldo ',
      ).aMapa('uid-a');
      expect(m.keys.toSet(), {'negocioId', 'nombreNegocio', 'categoria', 'prioridad', 'origen', 'mensaje', 'estado'});
      expect((m['negocioId'], m['origen'], m['mensaje']), ('uid-a', 'app_autenticada', 'No cuadra el saldo'));
      expect(CategoriaSoporte.prioridadSugerida('consulta'), 'baja');
      expect(CategoriaSoporte.prioridadSugerida('tecnico'), 'media');
    });

    testWidgets('elige emergencia Crítica y envía con los datos del negocio', (tester) async {
      final soporte = SoporteFalso();
      await abrir(tester, soporte);
      expect(find.text('Aún no has enviado solicitudes.'), findsOneWidget);
      expect(find.text('Algo falla, pero puedo seguir trabajando.'), findsOneWidget);
      await pulsar(tester, campo('soporte-enviar'));
      expect(soporte.internas, isEmpty);
      await pulsar(tester, campo('emergencia-critica'));
      expect(find.text('No puedo trabajar o tengo un evento hoy.'), findsOneWidget);
      await tester.enterText(campo('soporte-mensaje'), 'La agenda no carga y tengo un evento hoy.');
      await pulsar(tester, campo('soporte-enviar'));
      final m = soporte.internas.single;
      expect((m['prioridad'], m['categoria'], m['nombreNegocio'], m['correoContacto'], m['telefonoContacto']),
          ('critica', 'tecnico', 'Negocio de prueba', 'prueba@example.com', '0000000000'));
      expect(find.textContaining('Solicitud INT777 enviada'), findsOneWidget);
    });

    testWidgets('la categoría sugiere prioridad hasta que el dueño elige otra', (tester) async {
      final soporte = SoporteFalso();
      await abrir(tester, soporte);
      await pulsar(tester, campo('soporte-categoria'));
      await pulsar(tester, find.text('Consulta general').last);
      expect(find.text('Duda o sugerencia, sin apuro.'), findsOneWidget);
      await pulsar(tester, campo('emergencia-media'));
      await pulsar(tester, campo('soporte-categoria'));
      await pulsar(tester, find.text('Cobros o pagos').last);
      await tester.enterText(campo('soporte-mensaje'), '¿Cómo registro un abono parcial?');
      await tester.enterText(campo('soporte-telefono'), '');
      await pulsar(tester, campo('soporte-enviar'));
      expect((soporte.internas.single['categoria'], soporte.internas.single['prioridad']), ('cobro', 'media'));
      expect(soporte.internas.single.containsKey('telefonoContacto'), isFalse);
    });

    testWidgets('muestra sus solicitudes con prioridad y la respuesta', (tester) async {
      final soporte = SoporteFalso()
        ..tickets.add(const TicketSoporte(
          id: 'tk1abcdef', mensaje: 'No puedo subir el logo', estado: 'respondido',
          prioridad: 'critica', categoria: 'tecnico', respuesta: 'Ya quedó resuelto.',
        ));
      await abrir(tester, soporte);
      expect(find.text('No puedo subir el logo'), findsOneWidget);
      expect(find.text('Crítica'), findsWidgets);
      expect(find.text('Respuesta: Ya quedó resuelto.'), findsOneWidget);
      expect(find.textContaining('Ref. TK1ABC'), findsOneWidget);
    });
  });
}
