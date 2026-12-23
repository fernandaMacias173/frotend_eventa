// Idioma del catálogo PDF, el flyer y las tarjetas para Estados (DERCAS 19.8):
// los textos fijos siguen el idioma elegido; la firma y los datos del dueño no.
import 'package:eventaflex/core/idioma.dart';
import 'package:eventaflex/datos/modelos/item_inventario.dart';
import 'package:eventaflex/funciones/catalogo/textos_documentos.dart';
import 'package:eventaflex/funciones/catalogo/widgets/lienzo_flyer.dart';
import 'package:eventaflex/funciones/catalogo/widgets/lienzo_tarjeta_estado.dart';
import 'package:eventaflex/l10n/textos.dart';
import 'package:eventaflex/logica/flyer.dart';
import 'package:eventaflex/logica/ocupacion_dia.dart';
import 'package:eventaflex/logica/tarjetas_estado.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() => IdiomaActual.usar('es'));
  final en = lookupTextos(const Locale('en'));
  final es = lookupTextos(const Locale('es'));

  test('fechas y días en el idioma del documento', () {
    IdiomaActual.usar('es');
    expect(fechasDocumento('2026-12-20', '2026-12-24'), 'Del 20 al 24 de diciembre');
    expect(diaCortoDocumento('2026-12-19'), 'Sáb 19 dic');
    IdiomaActual.enIdioma('en', () {
      expect(fechasDocumento('2026-12-20', '2026-12-20'), 'December 20');
      expect(fechasDocumento('2026-12-20', '2026-12-24'), 'December 20–24');
      expect(fechasDocumento('2026-12-28', '2027-01-03'), 'December 28 – January 3');
      expect(diaCortoDocumento('2026-12-19'), 'Sat Dec 19');
    });
    expect(IdiomaActual.codigo, 'es');
  });

  test('textos fijos traducidos; el eslogan del dueño va tal cual', () {
    expect(cintaAnuncio(en, TipoAnuncio.agendaAbierta), 'BOOKINGS OPEN');
    expect(cintaAnuncio(es, TipoAnuncio.agendaAbierta), TipoAnuncio.agendaAbierta.cinta);
    expect(esloganDocumento(en, '  ', TipoAnuncio.aviso), 'Save these dates');
    expect(esloganDocumento(en, 'Tortas de ensueño', TipoAnuncio.aviso), 'Tortas de ensueño');
    expect(titularTarjeta(es, TipoTarjeta.semana), TipoTarjeta.semana.titular);
    expect(contactoWhatsapp(en, ''), 'Message us on WhatsApp');
    expect(contactoWhatsapp(en, '0991234567'), 'WhatsApp 0991234567');
  });

  testWidgets('la tarjeta se dibuja en inglés sin cambiar la app', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Center(
        child: LienzoTarjetaEstado(
          plantilla: PlantillaTarjeta.menta,
          tipo: TipoTarjeta.ultimosCupos,
          nombreNegocio: 'Dulces Ana',
          telefono: '',
          dias: const [DiaCupo('2026-12-19', NivelDia.rojo)],
          idioma: 'en',
        ),
      ),
    ));
    expect(find.text('LAST SPOTS'), findsOneWidget);
    expect(find.text('Sold out'), findsOneWidget);
    expect(find.text('Sat Dec 19'), findsOneWidget);
    expect(find.text('Message us on WhatsApp'), findsOneWidget);
    expect(find.text(Flyers.firma), findsOneWidget, reason: 'la firma no cambia');
    expect(IdiomaActual.codigo, 'es');
  });

  testWidgets('la tarjeta de la semana muestra el precio en inglés', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Center(
        child: LienzoTarjetaEstado(
          plantilla: PlantillaTarjeta.noche,
          tipo: TipoTarjeta.semana,
          nombreNegocio: 'Dulces Ana',
          telefono: '0991234567',
          items: [ItemInventario(id: 'p', nombre: 'Combo cumpleaños', categoria: 'Tortas', precioCentavos: 4550, reglaCobro: 'paquete')],
          idioma: 'en',
        ),
      ),
    ));
    expect(find.text('THIS WEEK'), findsOneWidget);
    expect(find.text('Combo cumpleaños'), findsOneWidget);
    expect(find.textContaining(r'$45.50'), findsOneWidget);
  });

  testWidgets('el flyer se dibuja en inglés', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Center(
        child: LienzoFlyer(
          plantilla: PlantillaFlyer.dulce,
          tipo: TipoAnuncio.promocion,
          nombreNegocio: 'Dulces Ana',
          telefono: '',
          eslogan: 'Tortas de ensueño',
          lineas: [],
          fotos: [],
          idioma: 'en',
        ),
      ),
    ));
    expect(find.text('SPECIAL OFFER'), findsOneWidget);
    expect(find.text('Featured catalog'), findsOneWidget);
    expect(find.text('Tortas de ensueño'), findsOneWidget);
    expect(find.text(Flyers.firma), findsOneWidget);
  });
}
