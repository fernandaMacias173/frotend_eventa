// Idioma de la proforma PDF (DERCAS 19.8): sale en el idioma de la app, se
// puede cambiar en la vista previa y la elección no se guarda ni cambia la app.
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:eventaflex/core/idioma.dart';
import 'package:eventaflex/core/textos_app.dart';
import 'package:eventaflex/core/utilidades/dinero.dart';
import 'package:eventaflex/core/utilidades/fechas.dart';
import 'package:eventaflex/datos/modelos/evento.dart';
import 'package:eventaflex/funciones/cotizador/pantallas/pantalla_vista_documento.dart';
import 'package:eventaflex/funciones/cotizador/proforma_pdf.dart';
import 'package:eventaflex/funciones/cotizador/textos_cotizador.dart';
import 'package:eventaflex/l10n/textos.dart';
import 'package:eventaflex/logica/cotizacion.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'apoyo/eventos_falso.dart';
import 'apoyo/perfil_falso.dart';
import 'modulo4_test.dart' show pulsar;

void main() {
  tearDown(() => IdiomaActual.usar('es'));

  test('el idioma del documento vive solo mientras se genera', () async {
    IdiomaActual.usar('es');
    final dentro = await IdiomaActual.enDocumento('en', () async {
      await Future<void>.delayed(Duration.zero);
      return (Dinero.formatear(2550), textosActuales.pdfProforma, Fechas.larga('2026-12-15'));
    });
    expect(dentro, (r'$25.50', 'QUOTE', 'December 15, 2026'));
    expect(Dinero.formatear(2550), r'$25,50', reason: 'la app sigue en español');
    expect(textosActuales.pdfProforma, 'PROFORMA');
  });

  test('el concepto prellenado del envío se traduce; el del dueño no', () {
    final en = lookupTextos(const Locale('en'));
    expect(conceptoEnvio(en, 'Envío y montaje'), 'Delivery and setup');
    expect(conceptoEnvio(en, 'Flete a Samborondón'), 'Flete a Samborondón');
    expect(conceptoEnvio(lookupTextos(const Locale('es')), 'Envío y montaje'), 'Envío y montaje');
  });

  test('la proforma se genera en los dos idiomas', () async {
    final evento = Evento(
      id: 'abc123', clienteId: 'k1', clienteNombre: 'Ana Vera',
      fecha: Timestamp.fromDate(DateTime(2026, 12, 15, 12)), fechaClave: '2026-12-15',
      estado: EstadosEvento.reservaParcial, totalCentavos: 5000, totalPagadoCentavos: 2000,
    );
    for (final idioma in ['es', 'en']) {
      final bytes = await IdiomaActual.enDocumento(
        idioma,
        () => ProformaPdf.generar(negocio: negocioPrueba(), evento: evento),
      );
      expect(String.fromCharCodes(bytes.take(5)), '%PDF-', reason: idioma);
    }
  });

  testWidgets('la vista previa cambia el idioma sin guardarlo', (tester) async {
    final pedidos = <String>[];
    final salida = SalidaPdfFalsa();
    await tester.pumpWidget(ProviderScope(
      overrides: [proveedorSalidaPdf.overrideWithValue(salida)],
      child: MaterialApp(
        home: PantallaVistaDocumento(
          nombreArchivo: 'proforma.pdf',
          generar: (idioma) async {
            pedidos.add(idioma);
            return Uint8List.fromList(idioma.codeUnits);
          },
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(pedidos, ['es'], reason: 'arranca en el idioma de la app');
    await pulsar(tester, find.byKey(const ValueKey('idioma-documento-en')));
    expect(pedidos, ['es', 'en']);
    expect(IdiomaActual.codigo, 'es', reason: 'la app no cambia de idioma');
    await pulsar(tester, find.byKey(const ValueKey('compartir-desde-vista')));
    expect(String.fromCharCodes(salida.generados.single.$2), 'en');
  });
}
