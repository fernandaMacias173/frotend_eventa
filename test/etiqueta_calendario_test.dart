import 'package:eventaflex/core/tema/tema_app.dart';
import 'package:eventaflex/funciones/agenda/widgets/calendario_ocupacion.dart';
import 'package:eventaflex/logica/cotizacion.dart';
import 'package:eventaflex/logica/etiqueta_dia.dart';
import 'package:eventaflex/logica/ocupacion_dia.dart';
// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:table_calendar/table_calendar.dart';

EventoEtiqueta ev(String estado, {String notas = '', String articulo = '', String categoria = '', String dia = '2026-12-12'}) =>
    EventoEtiqueta(fechaClave: dia, estado: estado, notas: notas, primerArticulo: articulo, categoriaPrimerArticulo: categoria);

void main() {
  group('Palabra clave del evento', () {
    test('primero las notas, con o sin tildes', () {
      expect(EtiquetasCalendario.claveDeTexto('Boda de Ana · Hora: 17:00'), 'Boda');
      expect(EtiquetasCalendario.claveDeTexto('Cumpleaños de Luis'), 'Cumple');
      expect(EtiquetasCalendario.claveDeTexto('XV años de Camila'), 'XV Años');
      expect(EtiquetasCalendario.claveDeTexto('Quince años'), 'XV Años');
      expect(EtiquetasCalendario.claveDeTexto('Pastel de 3 pisos'), 'Pastel');
      expect(EtiquetasCalendario.claveDeTexto('Primera comunión'), 'Comunión');
      expect(EtiquetasCalendario.claveDeTexto('Llevar extensiones'), isNull);
      expect(EtiquetasCalendario.claveDeTexto(''), isNull);
    });

    test('sin palabra clave: categoría, luego artículo, luego la nota', () {
      expect(EtiquetasCalendario.deEvento(ev(EstadosEvento.confirmado, articulo: 'Sillas Tiffany', categoria: 'Sillas')), 'Sillas');
      expect(EtiquetasCalendario.deEvento(ev(EstadosEvento.confirmado, articulo: 'Mesa redonda')), 'Mesa');
      expect(EtiquetasCalendario.deEvento(ev(EstadosEvento.borrador, notas: 'Entrega en Chone · Hora: 09:00')), 'Entrega');
      expect(EtiquetasCalendario.deEvento(ev(EstadosEvento.confirmado, categoria: 'Sillas y mesas')), 'Sillas');
      expect(EtiquetasCalendario.deEvento(ev(EstadosEvento.borrador)), 'Evento');
      expect(
        EtiquetasCalendario.deEvento(ev(EstadosEvento.confirmado, notas: 'Boda en la playa', categoria: 'Sillas')),
        'Boda',
        reason: 'las notas mandan sobre el artículo',
      );
    });

    test('varios eventos: el más firme y "+N"; Cancelado no cuenta', () {
      final e = EtiquetasCalendario.calcular([
        ev(EstadosEvento.borrador, notas: 'Cumple de Leo'),
        ev(EstadosEvento.confirmado, notas: 'Boda'),
        ev(EstadosEvento.enviado, categoria: 'Mesas'),
        ev(EstadosEvento.cancelado, notas: 'XV años'),
        ev(EstadosEvento.cancelado, notas: 'Bautizo', dia: '2026-12-13'),
      ]);
      expect(e['2026-12-12']!.visible, 'Boda +2');
      expect(e['2026-12-12']!.estado, EstadosEvento.confirmado);
      expect(e.containsKey('2026-12-13'), isFalse);
      expect(EtiquetasCalendario.calcular([ev(EstadosEvento.reservaParcial, notas: 'Pastel')])['2026-12-12']!.visible, 'Pastel');
    });
  });

  for (final oscuro in [false, true]) {
    for (final escala in [1.0, 2.0]) {
      testWidgets('celdas de 360 dp sin desbordes (${oscuro ? 'oscuro' : 'claro'}, texto x$escala)', (tester) async {
        tester.view.physicalSize = const Size(360, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final etiquetas = EtiquetasCalendario.calcular([
          ev(EstadosEvento.confirmado, notas: 'Boda de Ana'),
          ev(EstadosEvento.reservaParcial, notas: 'Cumpleaños'),
          ev(EstadosEvento.reservaParcial, notas: 'Graduación de la promoción 2026', dia: '2026-12-15'),
          ev(EstadosEvento.finalizado, articulo: 'Carpas', categoria: 'Carpas y toldos gigantes', dia: '2026-12-03'),
          ev(EstadosEvento.borrador, categoria: 'Mantelería', dia: '2026-12-05'),
        ]);
        await tester.pumpWidget(MaterialApp(
          theme: oscuro ? TemaEventa.oscuro : TemaEventa.claro,
          home: MediaQuery(
            data: MediaQueryData(size: const Size(360, 900), textScaler: TextScaler.linear(escala)),
            child: Scaffold(
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: CalendarioOcupacion(
                  ocupacion: const <String, OcupacionDia>{},
                  etiquetas: etiquetas,
                  seleccionado: DateTime.utc(2026, 12, 12),
                  foco: DateTime.utc(2026, 12, 12),
                  formato: CalendarFormat.month,
                  hoy: DateTime.utc(2026, 12, 5),
                  alSeleccionar: (_) {},
                  alCambiarPagina: (_) {},
                  alCambiarFormato: (_) {},
                ),
              ),
            ),
          ),
        ));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byKey(const ValueKey('etiqueta-Boda +1')), findsOneWidget);
        expect(find.byKey(const ValueKey('etiqueta-Graduación')), findsOneWidget);
        expect(find.byKey(const ValueKey('etiqueta-Mantelería')), findsOneWidget);
        // La píldora no supera el ancho de su celda.
        final celda = tester.getSize(find.byKey(const ValueKey('dia-2026-12-15')));
        final pildora = tester.getSize(find.byKey(const ValueKey('etiqueta-Graduación')));
        expect(pildora.width, lessThanOrEqualTo(celda.width));
      });
    }
  }
}
