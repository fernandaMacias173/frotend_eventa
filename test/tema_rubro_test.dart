import 'dart:async';

import 'package:eventaflex/core/tema/colores.dart';
import 'package:eventaflex/core/tema/tema_app.dart';
import 'package:eventaflex/core/tema/tema_rubro.dart';
import 'package:eventaflex/datos/modelos/negocio.dart';
import 'package:eventaflex/datos/repositorios/perfil_repositorio.dart';
import 'package:eventaflex/funciones/apariencia/widgets/fondo_rubro.dart';
import 'package:eventaflex/logica/apariencia.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'apoyo/perfil_falso.dart';

/// Ambiente visual por rubro en Catálogo, Cotizador y Clientes (19.7).
void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('TemaRubro', () {
    test('solo acentos de la paleta, nunca Coral ni Ámbar', () {
      for (final e in EstiloRubro.values) {
        final t = TemaRubro.de(e, '');
        expect([ColoresEventa.secundario, ColoresEventa.terciario], contains(t.acento), reason: e.name);
      }
    });

    test('fondo pastel: distinto del blanco y muy cerca de Blanco humo', () {
      for (final e in EstiloRubro.values) {
        final fondo = TemaRubro.de(e, '').fondo(base: ColoresEventa.fondo, oscuro: false);
        expect(fondo, isNot(ColoresEventa.superficie), reason: e.name);
        // Las tarjetas blancas siguen resaltando: el fondo es más oscuro que el blanco…
        expect(fondo.computeLuminance(), lessThan(ColoresEventa.superficie.computeLuminance()));
        // …pero sigue siendo luminoso (tinte suave, no un color lleno).
        expect(fondo.computeLuminance(), greaterThan(0.8), reason: e.name);
      }
    });

    test('marca de agua entre 0,05 y 0,08 de opacidad', () {
      final t = TemaRubro.de(EstiloRubro.geometrico, '');
      for (final oscuro in [false, true]) {
        expect(t.marca(oscuro: oscuro).a, inInclusiveRange(0.05, 0.08));
      }
    });

    test('íconos según el rubro del perfil', () {
      expect(TemaRubro.de(EstiloRubro.geometrico, 'Eventos y Alquiler de Mobiliario').icono, Icons.chair_outlined);
      expect(TemaRubro.de(EstiloRubro.calido, 'Catering y Banquetes').icono, Icons.room_service_outlined);
      expect(TemaRubro.de(EstiloRubro.dulce, 'Repostería y Postres').icono, Icons.cake_outlined);
      expect(TemaRubro.de(EstiloRubro.floral, 'Decoración').icono, Icons.local_florist_outlined);
      // "Otro": manda el estilo (Sonido y luces → Ritmo).
      expect(TemaRubro.de(EstiloRubro.ritmo, 'Sonido y luces').icono, Icons.graphic_eq);
    });
  });

  testWidgets('el fondo cambia al instante cuando el dueño cambia el rubro en Perfil', (tester) async {
    final perfil = StreamController<Negocio?>();
    addTearDown(perfil.close);
    Negocio conRubro(String rubro) {
      final n = negocioPrueba();
      return Negocio.desdeMapa({...n.aMapa(), 'rubro': rubro});
    }

    await tester.pumpWidget(ProviderScope(
      overrides: [proveedorPerfilRepositorio.overrideWithValue(PerfilFalso(lectura: perfil.stream))],
      child: MaterialApp(
        theme: TemaEventa.claro,
        home: const Scaffold(body: FondoRubro(child: Text('contenido'))),
      ),
    ));
    perfil.add(conRubro('Eventos y Alquiler de Mobiliario'));
    await tester.pumpAndSettle();
    expect(tester.widget<Icon>(find.byKey(const ValueKey('marca-rubro'))).icon, Icons.chair_outlined);
    expect(find.byKey(const ValueKey('fondo-rubro-geometrico')), findsOneWidget);
    expect(find.text('contenido'), findsOneWidget);

    perfil.add(conRubro('Catering y Banquetes'));
    await tester.pumpAndSettle();
    expect(tester.widget<Icon>(find.byKey(const ValueKey('marca-rubro'))).icon, Icons.room_service_outlined);
    expect(find.byKey(const ValueKey('fondo-rubro-calido')), findsOneWidget);
  });
}
