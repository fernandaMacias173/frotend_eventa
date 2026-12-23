// Mensajes de WhatsApp para el cliente (DERCAS 19.8): en español son los
// mismos de siempre; en inglés se traducen los textos fijos y se elige el
// idioma en la vista previa, sin guardarlo ni cambiar la app.
import 'package:eventaflex/core/idioma.dart';
import 'package:eventaflex/core/textos_app.dart';
import 'package:eventaflex/funciones/agenda/mensajes_cliente.dart';
import 'package:eventaflex/l10n/textos.dart';
import 'package:eventaflex/logica/agenda_operativa.dart';
import 'package:eventaflex/logica/cotizacion.dart';
import 'package:eventaflex/logica/hoja_ruta.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() => IdiomaActual.usar('es'));
  final es = lookupTextos(const Locale('es'));
  final en = lookupTextos(const Locale('en'));
  final lineas = [
    for (var i = 1; i <= 9; i++)
      LineaCotizacion(inventarioId: 'i$i', nombre: 'Silla $i', cantidad: i, precioUnitarioCentavos: 100),
  ];

  test('en español son idénticos a los mensajes de siempre', () {
    IdiomaActual.usar('es');
    expect(mensajeCobro(es, cliente: 'Ana Vera', negocio: 'Dulces Ana', saldoCentavos: 15000, fechaClave: '2026-12-19'),
        MensajesWhatsapp.cobro(cliente: 'Ana Vera', negocio: 'Dulces Ana', saldoCentavos: 15000, fechaClave: '2026-12-19'));
    expect(mensajeSaludo(es, cliente: '', negocio: '', fechaClave: '2026-12-19'),
        MensajesWhatsapp.saludo(cliente: '', negocio: '', fechaClave: '2026-12-19'));
    for (final (entrega, hoy) in [(true, true), (true, false), (false, true), (false, false)]) {
      expect(mensajeMovimiento(es, cliente: 'Ana', negocio: 'X', entrega: entrega, hoy: hoy),
          MensajesWhatsapp.movimiento(cliente: 'Ana', negocio: 'X', entrega: entrega, hoy: hoy));
    }
    expect(
      mensajeCotizacion(es, cliente: 'Ana', negocio: 'X', fechaClave: '2026-12-19', lineas: lineas, totalCentavos: 4500),
      MensajesWhatsapp.cotizacionDetallada(cliente: 'Ana', negocio: 'X', fechaClave: '2026-12-19', lineas: lineas, totalCentavos: 4500),
    );
  });

  test('en inglés con fecha y dinero en inglés', () {
    IdiomaActual.enIdioma('en', () {
      final m = mensajeCobro(en, cliente: 'Ana Vera', negocio: 'Dulces Ana', saldoCentavos: 15050, fechaClave: '2026-12-19');
      expect(m, startsWith('Hi Ana, this is Dulces Ana.'));
      expect(m, contains(r'$150.50'));
      expect(m, contains('Saturday'));
      final c = mensajeCotizacion(en, cliente: 'Ana', negocio: '', fechaClave: '2026-12-19', lineas: lineas, totalCentavos: 4500);
      expect(c, contains('• and 1 more items'));
      expect(c, contains('• 1 Silla 1'), reason: 'los productos van como los escribió el dueño');
    });
    expect(IdiomaActual.codigo, 'es');
  });

  test('las indicaciones de la hoja de ruta usan las etiquetas dadas', () {
    const i = IndicacionesAyudante(
      nombreNegocio: 'Dulces Ana', clienteNombre: 'Ana Vera', telefonoCliente: '', fechaTexto: 'x',
      horaLlegada: '', lugar: '', direccion: '', articulos: ['2 Sillas'], notas: '', pendientes: [],
    );
    expect(i.mensaje(), startsWith('*Indicaciones del evento · Dulces Ana*'));
    final ingles = i.mensaje(EtiquetasIndicaciones(titulo: en.hrTitulo, cliente: en.hrCliente, articulos: en.hrArticulos));
    expect(ingles, contains('*Event instructions · Dulces Ana*'));
    expect(ingles, contains('Client: Ana Vera'));
    expect(ingles, contains('*Items*'));
  });

  testWidgets('la vista previa cambia el idioma del mensaje sin guardarlo', (tester) async {
    String? enviado;
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: Textos.localizationsDelegates,
      supportedLocales: Textos.supportedLocales,
      locale: const Locale('es'),
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async => enviado = await vistaPreviaMensaje(
            context,
            generar: () => mensajeSaludo(textosActuales, cliente: 'Ana', negocio: '', fechaClave: '2026-12-19'),
          ),
          child: const Text('abrir'),
        ),
      ),
    ));
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Hola Ana'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('idioma-documento-en')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Hi Ana'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('mensaje-enviar')));
    await tester.pumpAndSettle();
    expect(enviado, startsWith('Hi Ana.'));
    expect(IdiomaActual.codigo, 'es');
  });
}
