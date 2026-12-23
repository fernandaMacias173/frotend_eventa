// Autenticación en español e inglés (DERCAS 19.8, v2.32).
import 'package:eventaflex/core/idioma.dart';
import 'package:eventaflex/datos/repositorios/autenticacion_repositorio.dart';
import 'package:eventaflex/funciones/autenticacion/textos_autenticacion.dart';
import 'package:eventaflex/l10n/textos.dart';
import 'package:eventaflex/logica/soporte.dart';
import 'package:eventaflex/logica/soporte_remoto.dart';
import 'package:eventaflex/logica/validacion_autenticacion.dart';
import 'package:eventaflex/main.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'widget_test.dart' show pulsar;

final _es = lookupTextos(const Locale('es'));
final _en = lookupTextos(const Locale('en'));

void main() {
  tearDown(() => IdiomaActual.usar('es'));

  final validadores = <String? Function(String?)>[
    ValidacionAutenticacion.nombre,
    ValidacionAutenticacion.telefono,
    ValidacionAutenticacion.correo,
    ValidacionAutenticacion.contrasena,
    ValidacionAutenticacion.contrasenaRegistro,
    ValidacionSoporte.nombre,
    ValidacionSoporte.correo,
    ValidacionSoporte.telefono,
    ValidacionSoporte.mensaje,
    CodigoSoporte.validar,
    RecuperacionWhatsapp.validar,
    (v) => CodigoSoporte.confirmar(v, 'clave123'),
  ];
  final entradas = <String?>[
    null, '', ' ', 'a', 'abc', 'abc12', 'x' * 120, 'x' * 600, 'ana@', 'ana@correo.com', '0991234567',
    '09-12', 'K7PM-3QXD', 'clave123', 'Se cayó la app al guardar el evento',
  ];

  test('en español las validaciones dicen lo mismo que la lógica', () {
    for (final validar in validadores) {
      for (final v in entradas) {
        expect(validadorTraducido(_es, validar)(v), validar(v), reason: 'entrada: $v');
      }
    }
    for (final tipo in TipoProblema.values) {
      expect(tipoProblema(_es, tipo), tipo.etiqueta);
    }
  });

  test('en inglés ninguna validación queda en español', () {
    for (final validar in validadores) {
      for (final v in entradas) {
        final es = validar(v);
        if (es == null) continue;
        expect(validadorTraducido(_en, validar)(v), isNot(es), reason: 'sin traducir: $es');
      }
    }
    expect(mensajeValidacion(_en, 'Máximo 80 caracteres.'), _en.recordatorioMaximo('80'));
    expect(tipoProblema(_en, TipoProblema.acceso), 'I lost access to my account/email');
  });

  testWidgets('el registro en inglés con el aviso de documentos en español', (tester) async {
    SharedPreferences.setMockInitialValues({'apariencia.idioma': 'en'});
    await tester.pumpWidget(ProviderScope(
      overrides: [proveedorAutenticacionRepositorio.overrideWithValue(AutenticacionRepositorioFalso())],
      child: const EventaFlexApp(),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Welcome to EventaFlex'), findsOneWidget);
    await pulsar(tester, find.text('Create account'));
    expect(find.text('Create your account'), findsOneWidget);
    // DERCAS 19.8: el consentimiento es texto legal y sigue en español.
    expect(find.text('Acepto los Términos y Condiciones.'), findsOneWidget);
    expect(find.text('View Terms and Conditions'), findsOneWidget);
    expect(find.byKey(const ValueKey('legal-solo-espanol-registro')), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('correo')), 'ana@');
    await tester.pumpAndSettle();
    expect(find.text('Check the email: it should look like name@domain.com.'), findsOneWidget);

    // El documento legal sigue en español, con el aviso.
    await pulsar(tester, find.text('View Terms and Conditions'));
    expect(find.byKey(const ValueKey('documento-solo-espanol')), findsOneWidget);
    expect(find.textContaining('Términos', skipOffstage: false), findsWidgets);
  });

  testWidgets('en español no aparece el aviso', (tester) async {
    SharedPreferences.setMockInitialValues({'apariencia.idioma': 'es'});
    await tester.pumpWidget(ProviderScope(
      overrides: [proveedorAutenticacionRepositorio.overrideWithValue(AutenticacionRepositorioFalso())],
      child: const EventaFlexApp(),
    ));
    await tester.pumpAndSettle();
    await pulsar(tester, find.text('Crear cuenta'));
    expect(find.text('Acepto los Términos y Condiciones.'), findsOneWidget);
    expect(find.byKey(const ValueKey('legal-solo-espanol-registro')), findsNothing);
  });
}
