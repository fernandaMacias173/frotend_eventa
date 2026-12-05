import 'package:eventaflex/datos/repositorios/autenticacion_repositorio.dart';
import 'package:eventaflex/datos/repositorios/catalogo_repositorio.dart';
import 'package:eventaflex/datos/repositorios/soporte_repositorio.dart';
import 'package:eventaflex/logica/soporte.dart';
import 'package:eventaflex/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'widget_test.dart' show campo, pulsar;

class SoporteFalso implements SoporteRepositorio {
  SoporteFalso({this.resultado = ResultadoEscritura.sincronizado, this.falla = false});

  final ResultadoEscritura resultado;
  final bool falla;
  final enviadas = <Map<String, Object>>[];

  @override
  Future<EnvioSoporte> enviarPublico(SolicitudPublica s) async {
    if (falla) throw Exception('sin permiso');
    enviadas.add(s.aMapa());
    return (id: 'abc12XyZ9', resultado: resultado);
  }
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
}
