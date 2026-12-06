import 'dart:async';

import 'package:eventaflex/core/constantes/textos_legales.dart';
import 'package:eventaflex/core/tema/tema_app.dart';
import 'package:eventaflex/datos/repositorios/autenticacion_repositorio.dart';
import 'package:eventaflex/datos/servicios/conexion_servicio.dart';
import 'package:eventaflex/datos/servicios/eliminacion_cuenta.dart';
import 'package:eventaflex/funciones/cotizador/proforma_pdf.dart';
import 'package:eventaflex/funciones/dashboard/widgets/indicador_conexion.dart';
import 'package:eventaflex/funciones/perfil/pantallas/pantalla_privacidad_cuenta.dart';
import 'package:eventaflex/logica/conexion.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Red controlada por la prueba y sincronización configurable.
class _RedFalsa extends ConexionServicio {
  _RedFalsa({this.sincroniza = true});
  final red = StreamController<bool>.broadcast();
  final bool sincroniza;
  var esperas = 0;

  @override
  Stream<bool> hayRed() => red.stream;

  @override
  Future<bool> esperarSincronizacion({Duration limite = const Duration(seconds: 30)}) async {
    esperas++;
    return sincroniza;
  }
}

class _AuthFalsa extends AutenticacionRepositorioFalso {
  var cierres = 0;
  @override
  Future<void> cerrarSesion() async => cierres++;
}

class _EliminacionLista implements EliminacionCuenta {
  var solicitudes = 0;
  @override
  bool get disponible => true;
  @override
  Future<void> solicitar() async => solicitudes++;
}

Widget _app(Widget hijo, List overrides) => ProviderScope(
      overrides: [...overrides],
      child: MaterialApp(theme: TemaEventa.claro, home: Scaffold(body: hijo)),
    );

void main() {
  group('Conexión y sincronización (DERCAS 16, 11.3 #1)', () {
    test('transiciones: sin red → sincronizando → sincronizado o pendiente', () {
      const t = TransicionConexion.alCambiarRed;
      expect(t(EstadoConexion.enLinea, hayRed: true), EstadoConexion.enLinea);
      expect(t(EstadoConexion.enLinea, hayRed: false), EstadoConexion.sinConexion);
      expect(t(EstadoConexion.sinConexion, hayRed: true), EstadoConexion.sincronizando);
      expect(t(EstadoConexion.pendiente, hayRed: true), EstadoConexion.sincronizando);
      expect(t(EstadoConexion.sincronizando, hayRed: false), EstadoConexion.sinConexion);
      const f = TransicionConexion.alTerminarSincronizacion;
      expect(f(EstadoConexion.sincronizando, exito: true), EstadoConexion.sincronizado);
      expect(f(EstadoConexion.sincronizando, exito: false), EstadoConexion.pendiente);
      // Si la red se cayó mientras esperaba, no se pisa el estado.
      expect(f(EstadoConexion.sinConexion, exito: true), EstadoConexion.sinConexion);
      expect(EstadoConexion.enLinea.visible, isFalse);
      for (final e in EstadoConexion.values.where((e) => e.visible)) {
        expect(e.mensaje, isNotEmpty);
      }
    });

    testWidgets('indicador: avisa sin red, sincroniza al volver y se oculta', (tester) async {
      final red = _RedFalsa();
      await tester.pumpWidget(_app(const IndicadorConexion(), [proveedorConexion.overrideWithValue(red)]));
      final indicador = find.byKey(const ValueKey('indicador-conexion'));
      expect(indicador, findsNothing);

      red.red.add(false);
      await tester.pumpAndSettle();
      expect(find.text(EstadoConexion.sinConexion.mensaje), findsOneWidget);

      red.red.add(true);
      await tester.pumpAndSettle();
      expect(red.esperas, 1);
      expect(find.text(EstadoConexion.sincronizado.mensaje), findsOneWidget);

      await tester.pump(IndicadorConexion.duracionListo);
      await tester.pumpAndSettle();
      expect(indicador, findsNothing);
    });

    testWidgets('indicador: si la sincronización no termina, queda pendiente', (tester) async {
      final red = _RedFalsa(sincroniza: false);
      await tester.pumpWidget(_app(const IndicadorConexion(), [proveedorConexion.overrideWithValue(red)]));
      red.red.add(false);
      await tester.pumpAndSettle();
      red.red.add(true);
      await tester.pumpAndSettle();
      expect(find.text(EstadoConexion.pendiente.mensaje), findsOneWidget);
    });
  });

  group('Textos legales (DERCAS 18, v2.19)', () {
    test('reales, con responsable y contacto, sin marcas provisionales', () {
      for (final d in [TextosLegales.terminos, TextosLegales.privacidad]) {
        expect(d.texto, contains(TextosLegales.correo));
        expect(d.texto.toLowerCase(), isNot(contains('provisional')));
        expect(d.secciones, isNotEmpty);
      }
      expect(TextosLegales.privacidad.texto, contains(TextosLegales.responsable));
      expect(TextosLegales.privacidad.texto, contains('LOPDP'));
      expect(TextosLegales.privacidad.texto, contains('Eliminar mi cuenta y datos'));
      expect(avisoPrivacidadPdf.toLowerCase(), isNot(contains('provisional')));
    });

    testWidgets('Privacidad y cuenta abre ambos documentos', (tester) async {
      await tester.pumpWidget(_app(const PantallaPrivacidadCuenta(), []));
      for (final (clave, titulo) in [
        ('ver-terminos', TextosLegales.terminos.titulo),
        ('ver-privacidad', TextosLegales.privacidad.titulo),
      ]) {
        await tester.tap(find.byKey(ValueKey(clave)));
        await tester.pumpAndSettle();
        expect(find.text(titulo), findsOneWidget);
        await tester.scrollUntilVisible(find.byKey(const ValueKey('documento-legal-cerrar')), 400);
        await tester.tap(find.byKey(const ValueKey('documento-legal-cerrar')));
        await tester.pumpAndSettle();
      }
    });
  });

  group('Eliminar mi cuenta y datos (DERCAS 18, B4)', () {
    Future<void> confirmar(WidgetTester tester, {String palabra = 'eliminar', String clave = 'secreta123'}) async {
      await tester.tap(find.byKey(const ValueKey('eliminar-cuenta')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('eliminar-continuar')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('eliminar-palabra')), palabra);
      await tester.enterText(find.byKey(const ValueKey('eliminar-contrasena')), clave);
      await tester.pump();
    }

    TextButton botonFinal(WidgetTester tester) =>
        tester.widget<TextButton>(find.byKey(const ValueKey('eliminar-confirmar')));

    testWidgets('doble confirmación: sin la palabra exacta no se habilita', (tester) async {
      final eliminacion = _EliminacionLista();
      await tester.pumpWidget(_app(const PantallaPrivacidadCuenta(), [
        proveedorAutenticacionRepositorio.overrideWithValue(_AuthFalsa()),
        proveedorEliminacionCuenta.overrideWithValue(eliminacion),
      ]));
      await confirmar(tester, palabra: 'borrar');
      expect(botonFinal(tester).onPressed, isNull);
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(eliminacion.solicitudes, 0);
    });

    testWidgets('contraseña incorrecta: no se borra nada', (tester) async {
      final eliminacion = _EliminacionLista();
      final auth = _AuthFalsa();
      await tester.pumpWidget(_app(const PantallaPrivacidadCuenta(), [
        proveedorAutenticacionRepositorio.overrideWithValue(auth),
        proveedorEliminacionCuenta.overrideWithValue(eliminacion),
      ]));
      await confirmar(tester, clave: 'otra');
      await tester.tap(find.byKey(const ValueKey('eliminar-confirmar')));
      await tester.pumpAndSettle();
      expect(eliminacion.solicitudes, 0);
      expect(auth.cierres, 0);
      expect(find.byType(SnackBar), findsOneWidget);
    });

    testWidgets('con B4 disponible: reautentica, solicita y cierra sesión', (tester) async {
      final eliminacion = _EliminacionLista();
      final auth = _AuthFalsa();
      await tester.pumpWidget(_app(const PantallaPrivacidadCuenta(), [
        proveedorAutenticacionRepositorio.overrideWithValue(auth),
        proveedorEliminacionCuenta.overrideWithValue(eliminacion),
      ]));
      await confirmar(tester);
      await tester.tap(find.byKey(const ValueKey('eliminar-confirmar')));
      await tester.pumpAndSettle();
      expect(eliminacion.solicitudes, 1);
      expect(auth.cierres, 1);
    });

    testWidgets('sin B4 verificado: no promete borrado automático, ofrece el correo', (tester) async {
      final auth = _AuthFalsa();
      await tester.pumpWidget(_app(const PantallaPrivacidadCuenta(), [
        proveedorAutenticacionRepositorio.overrideWithValue(auth),
      ]));
      await confirmar(tester);
      await tester.tap(find.byKey(const ValueKey('eliminar-confirmar')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('eliminar-por-correo')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('eliminar-por-correo')),
          matching: find.textContaining(TextosLegales.correo),
        ),
        findsOneWidget,
      );
      expect(auth.cierres, 0);
    });
  });
}
