// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:eventaflex/funciones/dashboard/pantallas/pantalla_principal.dart';
import 'package:eventaflex/funciones/perfil/pantallas/pantalla_perfil.dart';
import 'package:eventaflex/logica/perfil_rubro.dart';

import 'apoyo/perfil_falso.dart';
import 'f2_widgets_test.dart' show marco, pulsar;

/// Mejoras de interfaz (rama mejoras-ui-mobbin): límite de producción con
/// el nombre del rubro y accesos rápidos simétricos en Inicio.
void main() {
  test('el límite de producción se nombra según el rubro', () {
    expect(PerfilRubro.limiteProduccion('Eventos y Alquiler de Mobiliario').etiqueta, 'Máximo de montajes por día');
    expect(PerfilRubro.limiteProduccion('Decoración').etiqueta, 'Máximo de montajes por día');
    expect(PerfilRubro.limiteProduccion('Repostería y Postres').etiqueta, 'Máximo de pedidos por día');
    expect(PerfilRubro.limiteProduccion('Catering y Banquetes').etiqueta, 'Máximo de banquetes por día');
    expect(PerfilRubro.limiteProduccion('Fotografía').etiqueta, 'Máximo de pedidos o servicios por día');
  });

  testWidgets('Perfil: al cambiar de rubro cambia al instante el nombre del límite', (tester) async {
    await tester.pumpWidget(marco(const PantallaPerfil(), PerfilFalso(negocio: negocioPrueba())));
    await tester.pumpAndSettle();
    expect(find.text('Máximo de pedidos por día'), findsOneWidget);
    await pulsar(tester, find.byKey(const ValueKey('rubro')));
    await tester.tap(find.text('Catering y Banquetes').last);
    await tester.pumpAndSettle();
    expect(find.text('Máximo de banquetes por día'), findsOneWidget);
    expect(find.text('Máximo de pedidos por día'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final ancho in [320.0, 360.0]) {
    testWidgets('Inicio: 4 accesos rápidos del mismo ancho en una fila ($ancho dp)', (tester) async {
      tester.view.physicalSize = Size(ancho, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(marco(const PantallaPrincipal(), PerfilFalso(negocio: negocioPrueba())));
      await tester.pumpAndSettle();
      final claves = ['atajo-cotizacion', 'atajo-articulo', 'atajo-cliente', 'atajo-perfil'];
      final rects = [for (final c in claves) tester.getRect(find.byKey(ValueKey(c)))];
      for (final r in rects) {
        expect(r.top, rects.first.top, reason: 'misma fila');
        expect(r.width, closeTo(rects.first.width, 0.5), reason: 'mismo ancho');
        expect(r.height, greaterThanOrEqualTo(48));
        expect(r.right, lessThanOrEqualTo(ancho));
      }
      for (final t in ['Cotizar', 'Artículo', 'Cliente', 'Perfil']) {
        expect(find.text(t), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
      await pulsar(tester, find.byKey(const ValueKey('atajo-perfil')));
      expect(find.byType(PantallaPerfil), findsOneWidget);
    });
  }
}
