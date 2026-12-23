import 'package:eventaflex/main.dart';
import 'package:eventaflex/datos/repositorios/autenticacion_repositorio.dart';
import 'package:eventaflex/funciones/autenticacion/pantallas/pantalla_autenticacion.dart' show mensajeRecuperacionNeutro;
import 'package:flutter_riverpod/flutter_riverpod.dart';
// Compatibilidad con F0: material_ui aun no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Finder campo(String clave) => find.byKey(ValueKey(clave));

Future<void> abrirAcceso(WidgetTester tester) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        proveedorAutenticacionRepositorio.overrideWithValue(
          AutenticacionRepositorioFalso(),
        ),
      ],
      child: const EventaFlexApp(),
    ),
  );
  await pulsar(tester, find.text('Iniciar sesión'));
}

Future<void> pulsar(WidgetTester tester, Finder control) async {
  // Esperar el desplazamiento del campo enfocado antes de buscar el boton.
  await tester.pumpAndSettle();
  await tester.ensureVisible(control);
  await tester.pumpAndSettle();
  await tester.tap(control);
  await tester.pumpAndSettle();
}

Future<void> registro(WidgetTester tester) async {
  await pulsar(tester, find.text('Crear cuenta'));
}

ElevatedButton boton(WidgetTester tester) =>
    tester.widget<ElevatedButton>(campo('validar'));

Future<void> aceptarTodo(WidgetTester tester) async {
  for (final clave in ['terminos', 'privacidad', 'responsable']) {
    await pulsar(tester, campo(clave));
  }
}

void main() {
  testWidgets('Arranque sin Firebase y navegacion entre los tres formularios', (
    tester,
  ) async {
    await abrirAcceso(tester);
    await tester.pumpAndSettle();
    expect(find.text('Inicia sesión'), findsOneWidget);
    await registro(tester);
    expect(find.text('Crea tu cuenta'), findsOneWidget);
    await pulsar(tester, find.text('Volver a iniciar sesión'));
    await pulsar(tester, find.text('¿Olvidaste tu contraseña?'));
    expect(find.text('Recupera tu contraseña'), findsOneWidget);
    expect(find.byType(TextFormField), findsOneWidget);
    await pulsar(tester, find.text('Volver a iniciar sesión'));
    expect(find.text('Inicia sesión'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Tres casillas desmarcadas; cada aceptacion es necesaria', (
    tester,
  ) async {
    await abrirAcceso(tester);
    await registro(tester);
    final claves = ['terminos', 'privacidad', 'responsable'];
    for (final clave in claves) {
      expect(tester.widget<CheckboxListTile>(campo(clave)).value, isFalse);
    }
    expect(boton(tester).onPressed, isNull);
    for (final clave in claves) {
      await pulsar(tester, campo(clave));
      if (clave != 'responsable') expect(boton(tester).onPressed, isNull);
    }
    expect(boton(tester).onPressed, isNotNull);
    // Desmarcar cualquiera vuelve a bloquear, no solo la ultima.
    for (final clave in claves) {
      await pulsar(tester, campo(clave));
      expect(boton(tester).onPressed, isNull);
      await pulsar(tester, campo(clave));
      expect(boton(tester).onPressed, isNotNull);
    }
    await pulsar(tester, find.text('Volver a iniciar sesión'));
    await registro(tester);
    for (final clave in claves) {
      expect(tester.widget<CheckboxListTile>(campo(clave)).value, isFalse);
    }
  });

  testWidgets('Registro valida campos y nunca crea una cuenta ficticia', (
    tester,
  ) async {
    await abrirAcceso(tester);
    await registro(tester);
    await aceptarTodo(tester);
    await pulsar(tester, campo('validar'));
    expect(find.text('Escribe el nombre de tu negocio.'), findsOneWidget);
    expect(find.text('Escribe tu correo electrónico.'), findsOneWidget);
    expect(find.text('Escribe el teléfono de tu negocio.'), findsOneWidget);
    expect(find.text('Escribe tu contraseña.'), findsOneWidget);
    expect(find.text('Elige el rubro de tu negocio.'), findsOneWidget);
    expect(find.text('Firebase pendiente'), findsNothing);
    await tester.enterText(campo('nombre'), 'Negocio de prueba');
    await tester.enterText(campo('correo'), 'incorrecto');
    await tester.enterText(campo('telefono'), '0000000000');
    // Rubro personalizado: muestra el campo libre y lo exige.
    await pulsar(tester, campo('rubro'));
    await tester.tap(find.text('Otro personalizado').last);
    await tester.pumpAndSettle();
    await tester.enterText(campo('rubro-personalizado'), 'Floristería');
    await tester.enterText(campo('contrasena'), '123');
    await pulsar(tester, campo('validar'));
    expect(find.textContaining('Revisa el correo:'), findsOneWidget);
    expect(find.text('Usa al menos 6 caracteres.'), findsOneWidget);
    await tester.enterText(campo('correo'), 'prueba@example.com');
    await tester.enterText(campo('contrasena'), 'prueba123');
    await pulsar(tester, campo('validar'));
    expect(find.text('Cuenta creada. Inicia sesión.'), findsOneWidget);
    expect(
      tester.widget<TextFormField>(campo('contrasena')).controller!.text,
      isEmpty,
    );
    await registro(tester);
    expect(
      tester.widget<TextFormField>(campo('nombre')).controller!.text,
      isEmpty,
    );
    expect(
      tester.widget<TextFormField>(campo('correo')).controller!.text,
      isEmpty,
    );
  });

  testWidgets(
    'Inicio valida vacios, formato y no autentica; contraseña ocultable',
    (tester) async {
      await abrirAcceso(tester);
      await pulsar(tester, campo('validar'));
      expect(find.text('Escribe tu correo electrónico.'), findsOneWidget);
      expect(find.text('Escribe tu contraseña.'), findsOneWidget);
      await tester.enterText(campo('correo'), 'no-es-correo');
      await tester.enterText(campo('contrasena'), 'prueba123');
      await pulsar(tester, campo('validar'));
      expect(find.textContaining('Revisa el correo:'), findsOneWidget);
      expect(
        tester
            .widget<EditableText>(
              find.descendant(
                of: campo('contrasena'),
                matching: find.byType(EditableText),
              ),
            )
            .obscureText,
        isTrue,
      );
      await pulsar(tester, find.byTooltip('Mostrar contraseña'));
      expect(
        tester
            .widget<EditableText>(
              find.descendant(
                of: campo('contrasena'),
                matching: find.byType(EditableText),
              ),
            )
            .obscureText,
        isFalse,
      );
      await tester.enterText(campo('correo'), 'prueba@example.com');
      await pulsar(tester, campo('validar'));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Recuperacion no simula envio de correo', (tester) async {
    await abrirAcceso(tester);
    await pulsar(tester, find.text('¿Olvidaste tu contraseña?'));
    await pulsar(tester, campo('validar'));
    expect(find.text('Escribe tu correo electrónico.'), findsOneWidget);
    await tester.enterText(campo('correo'), 'incorrecto');
    await pulsar(tester, campo('validar'));
    expect(find.textContaining('Revisa el correo:'), findsOneWidget);
    await tester.enterText(campo('correo'), 'prueba@example.com');
    await pulsar(tester, campo('validar'));
    expect(
      find.text(mensajeRecuperacionNeutro),
      findsOneWidget,
    );
  });

  testWidgets(
    'Términos y Política de Privacidad completos desde el registro (v2.19)',
    (tester) async {
      await abrirAcceso(tester);
      await registro(tester);
      expect(find.textContaining('provisional'), findsNothing);
      for (final (texto, titulo) in [
        ('Ver Términos y Condiciones', 'Términos y Condiciones de uso'),
        ('Ver Política de Privacidad', 'Política de Privacidad'),
      ]) {
        await pulsar(tester, find.text(texto));
        expect(find.text(titulo), findsOneWidget);
        expect(find.byKey(const ValueKey('documento-legal')), findsOneWidget);
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
      }
    },
  );

  for (final ancho in [320.0, 1440.0]) {
    for (final escala in [1.0, 2.0]) {
      testWidgets(
        'Tres formularios a ancho $ancho y texto x$escala sin overflow',
        (tester) async {
          tester.view.physicalSize = Size(ancho, 900);
          tester.view.devicePixelRatio = 1;
          tester.platformDispatcher.textScaleFactorTestValue = escala;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          await abrirAcceso(tester);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(
            tester.getSize(campo('validar')).height,
            greaterThanOrEqualTo(48),
          );
          await registro(tester);
          await aceptarTodo(tester);
          await pulsar(tester, campo('validar'));
          expect(tester.takeException(), isNull);
          await pulsar(tester, find.text('Ver Términos y Condiciones'));
          expect(tester.takeException(), isNull);
          await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
          await pulsar(tester, find.text('Volver a iniciar sesión'));
          await pulsar(tester, find.text('¿Olvidaste tu contraseña?'));
          await pulsar(tester, campo('validar'));
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets('Login valida el correo en vivo, sin pulsar el botón', (
    tester,
  ) async {
    await abrirAcceso(tester);
    const aviso =
        'Revisa el correo: debe tener un formato como nombre@dominio.com.';
    await tester.enterText(campo('correo'), 'ana@');
    await tester.pumpAndSettle();
    expect(find.text(aviso), findsOneWidget);
    await tester.enterText(campo('correo'), 'ana@negocio.com');
    await tester.pumpAndSettle();
    expect(find.text(aviso), findsNothing);
    expect(campo('olvide-contrasena'), findsOneWidget);
  });
}
