// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:eventaflex/core/tema/colores.dart';
import 'package:eventaflex/core/tema/tema_app.dart';
import 'package:eventaflex/funciones/dashboard/widgets/barra_destinos.dart';
import 'package:eventaflex/funciones/dashboard/widgets/textos_dashboard.dart';
import 'package:eventaflex/l10n/textos.dart';

/// Pantalla mínima con la barra, como en PantallaPrincipal.
class _Marco extends StatefulWidget {
  const _Marco({this.animar = true});
  final bool animar;
  @override
  State<_Marco> createState() => _MarcoState();
}

class _MarcoState extends State<_Marco> {
  int indice = 0;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(child: Text('modulo-$indice')),
    bottomNavigationBar: SafeArea(
      top: false,
      child: BarraDestinos(
        indice: indice,
        animar: widget.animar,
        seleccionar: (i) => setState(() => indice = i),
      ),
    ),
  );
}

Future<void> montar(
  WidgetTester tester, {
  double ancho = 360,
  double escalaTexto = 1,
  bool oscuro = false,
  bool animar = true,
}) async {
  tester.view.physicalSize = Size(ancho, 800);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = escalaTexto;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(
    MaterialApp(
      theme: oscuro ? TemaEventa.oscuro : TemaEventa.claro,
      home: _Marco(animar: animar),
    ),
  );
  await tester.pumpAndSettle();
}

Color colorPildora(WidgetTester tester, int i) {
  // Color pintado en este cuadro (valor intermedio durante la animación).
  final caja = tester.widget<DecoratedBox>(
    find.descendant(of: find.byKey(ValueKey('pildora-$i')), matching: find.byType(DecoratedBox)).first,
  );
  return (caja.decoration as BoxDecoration).color!;
}

/// Textos en español (idioma por defecto, DERCAS 19.8).
final _es = lookupTextos(const Locale('es'));

/// Comprueba que cada etiqueta se ve entera y dentro de la pantalla.
void etiquetasCompletas(WidgetTester tester, double ancho) {
  for (var i = 0; i < 5; i++) {
    final texto = find.text(etiquetasDestinos(_es)[i]);
    expect(texto, findsOneWidget);
    final parrafo = tester.renderObject<RenderParagraph>(texto);
    expect(parrafo.didExceedMaxLines, isFalse, reason: etiquetasDestinos(_es)[i]);
    expect(parrafo.size.width, greaterThanOrEqualTo(parrafo.getMaxIntrinsicWidth(double.infinity) - 0.01));
    final caja = tester.getRect(find.byKey(ValueKey('destino-$i')));
    final visto = tester.getRect(texto);
    expect(caja.left, greaterThanOrEqualTo(0));
    expect(caja.right, lessThanOrEqualTo(ancho));
    expect(caja.height, greaterThanOrEqualTo(48));
    // La etiqueta (ya escalada si hizo falta) queda dentro de su pestaña.
    expect(visto.left, greaterThanOrEqualTo(caja.left - 0.01));
    expect(visto.right, lessThanOrEqualTo(caja.right + 0.01));
  }
}

void main() {
  testWidgets('360x800: las 5 pestañas se ven completas, sin desbordes', (tester) async {
    await montar(tester);
    etiquetasCompletas(tester, 360);
    expect(find.text('Clientes'), findsOneWidget);
    // Compacta (alto de Material 3): no le quita espacio al contenido.
    expect(tester.getSize(find.byType(BarraDestinos)).height, lessThanOrEqualTo(80));
    expect(tester.takeException(), isNull);
  });

  for (final (ancho, escala) in [(320.0, 1.0), (360.0, 1.3), (320.0, 2.0)]) {
    testWidgets('Pantalla angosta $ancho dp y texto ${escala}x: sin overflow ni recortes', (tester) async {
      await montar(tester, ancho: ancho, escalaTexto: escala);
      etiquetasCompletas(tester, ancho);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Al tocar, la píldora Lila se anima, cambia el ícono y vibra', (tester) async {
    final vibraciones = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (llamada) async {
      if (llamada.method == 'HapticFeedback.vibrate') vibraciones.add(llamada.arguments);
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    await montar(tester);

    expect(colorPildora(tester, 0), ColoresEventa.secundario);
    expect(find.byIcon(Icons.dashboard_rounded), findsOneWidget);
    expect(find.byIcon(Icons.people_outline), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('destino-4')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    // A mitad de la transición: la píldora de Clientes aparece poco a poco.
    final aMitad = colorPildora(tester, 4).a;
    expect(aMitad, greaterThan(0));
    expect(aMitad, lessThan(1));
    await tester.pumpAndSettle();

    expect(colorPildora(tester, 4), ColoresEventa.secundario);
    expect(colorPildora(tester, 0).a, 0);
    expect(find.byIcon(Icons.people_rounded), findsOneWidget);
    expect(find.byIcon(Icons.dashboard_outlined), findsOneWidget);
    expect(find.text('modulo-4'), findsOneWidget);
    expect(vibraciones, ['HapticFeedbackType.lightImpact']);
    final escala = tester.widget<AnimatedScale>(
      find.descendant(of: find.byKey(const ValueKey('pildora-4')), matching: find.byType(AnimatedScale)),
    );
    expect(escala.scale, greaterThan(1));
    expect(escala.duration, BarraDestinos.duracion);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Lector de pantalla: nombre completo y pestaña seleccionada', (tester) async {
    final semantica = tester.ensureSemantics();
    await montar(tester);
    await tester.tap(find.byKey(const ValueKey('destino-3')));
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.byKey(const ValueKey('destino-3'))),
      matchesSemantics(label: 'Catálogo y Portafolio', isButton: true, isSelected: true, hasSelectedState: true, hasTapAction: true),
    );
    semantica.dispose();
  });

  testWidgets('Sin animaciones (Apariencia o accesibilidad) el cambio es inmediato', (tester) async {
    await montar(tester, animar: false);
    await tester.tap(find.byKey(const ValueKey('destino-2')));
    await tester.pump();
    expect(colorPildora(tester, 2), ColoresEventa.secundario);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Modo oscuro: cápsula Azul noche y píldora Lila con ícono Azul noche', (tester) async {
    await montar(tester, oscuro: true);
    etiquetasCompletas(tester, 360);
    expect(colorPildora(tester, 0), ColoresEventa.secundario);
    final icono = tester.widget<Icon>(find.byIcon(Icons.dashboard_rounded));
    expect(icono.color, ColoresEventa.primario);
    final capsula = tester.widget<DecoratedBox>(
      find.descendant(of: find.byType(BarraDestinos), matching: find.byType(DecoratedBox)).first,
    );
    expect((capsula.decoration as BoxDecoration).color, ColoresEventa.primario);
    expect(tester.takeException(), isNull);
  });
}
