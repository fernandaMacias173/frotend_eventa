// Catálogo y Portafolio en español e inglés (DERCAS 19.8, v2.32).
import 'package:eventaflex/core/idioma.dart';
import 'package:eventaflex/core/tema/tema_app.dart';
import 'package:eventaflex/datos/repositorios/catalogo_repositorio.dart';
import 'package:eventaflex/datos/repositorios/clientes_repositorio.dart';
import 'package:eventaflex/datos/repositorios/eventos_repositorio.dart';
import 'package:eventaflex/datos/repositorios/gastos_repositorio.dart';
import 'package:eventaflex/datos/repositorios/logo_repositorio.dart';
import 'package:eventaflex/datos/repositorios/perfil_repositorio.dart';
import 'package:eventaflex/datos/repositorios/recordatorios_repositorio.dart';
import 'package:eventaflex/datos/servicios/apariencia_servicio.dart';
import 'package:eventaflex/datos/servicios/notificaciones_servicio.dart';
import 'package:eventaflex/funciones/cotizador/proforma_pdf.dart';
import 'package:eventaflex/funciones/catalogo/textos_catalogo.dart';
import 'package:eventaflex/funciones/dashboard/pantallas/pantalla_principal.dart';
import 'package:eventaflex/l10n/textos.dart';
import 'package:eventaflex/logica/catalogo.dart';
import 'package:eventaflex/logica/catalogo_pdf.dart';
import 'package:eventaflex/logica/flyer.dart';
import 'package:eventaflex/logica/tarjetas_estado.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'apoyo/catalogo_falso.dart';
import 'apoyo/clientes_falso.dart';
import 'apoyo/eventos_falso.dart';
import 'apoyo/gastos_falso.dart';
import 'apoyo/perfil_falso.dart';
import 'apoyo/recordatorios_falso.dart';

final _es = lookupTextos(const Locale('es'));
final _en = lookupTextos(const Locale('en'));

void main() {
  tearDown(() => IdiomaActual.usar('es'));

  test('en español todo dice lo mismo que antes', () {
    Catalogo.controles.forEach((k, v) => expect(controlCapacidad(_es, k), v));
    for (final (c, s) in [('stock', 12), ('stock', null), ('produccion', null), ('ninguno', null)]) {
      expect(capacidadArticulo(_es, c, s), Catalogo.capacidad(c, s));
    }
    for (final p in PlantillaCatalogo.values) {
      expect(nombrePlantillaCatalogo(_es, p), p.nombre);
      expect(detallePlantillaCatalogo(_es, p), p.descripcion);
    }
    for (final a in TipoAnuncio.values) {
      expect(tipoAnuncio(_es, a), a.nombre);
    }
    for (final p in PlantillaFlyer.values.where((p) => p != PlantillaFlyer.temporada)) {
      expect(plantillaFlyer(_es, p), p.nombre);
    }
    for (final k in TipoTarjeta.values) {
      expect(tipoTarjeta(_es, k), k.nombre);
    }
    for (final p in PlantillaTarjeta.values) {
      expect(plantillaTarjeta(_es, p), p.nombre);
    }
    for (final v in ['', '  ', 'Silla', 'x' * (Catalogo.maxNombre + 1)]) {
      expect(validarNombreArticulo(_es, v), Catalogo.validarNombre(v));
    }
    expect(validarDescripcionArticulo(_es, 'x' * 301), Catalogo.validarDescripcion('x' * 301));
    for (final v in ['', '-1', '2.5', '40']) {
      expect(validarStockArticulo(_es, v), Catalogo.validarStock(v));
    }
    for (final (fotos, tipo, eslogan, desde, hasta) in [
      (0, TipoAnuncio.promocion, '', '', ''),
      (5, TipoAnuncio.promocion, '', '', ''),
      (2, TipoAnuncio.promocion, 'x' * 61, '', ''),
      (2, TipoAnuncio.aviso, '', '', ''),
      (2, TipoAnuncio.aviso, '', '2026-12-20', '2026-12-10'),
      (2, TipoAnuncio.aviso, '', '2026-12-10', '2026-12-20'),
    ]) {
      expect(
        problemaFlyer(_es, fotos: fotos, tipo: tipo, eslogan: eslogan, desde: desde, hasta: hasta),
        Flyers.problema(fotos: fotos, tipo: tipo, eslogan: eslogan, desde: desde, hasta: hasta),
      );
    }
    for (final k in TipoTarjeta.values) {
      for (final n in [0, 1]) {
        expect(problemaTarjeta(_es, k, rangos: n, dias: n, items: n), TarjetasEstado.problema(k, rangos: n, dias: n, items: n));
      }
    }
  });

  test('en inglés', () {
    expect(controlCapacidad(_en, 'stock'), 'Physical stock (units)');
    expect(capacidadArticulo(_en, 'stock', 3), 'Stock: 3 units');
    expect(nombrePlantillaCatalogo(_en, PlantillaCatalogo.galaNocturna), 'Night Gala');
    expect(plantillaFlyer(_en, PlantillaFlyer.temporada, temporada: 'Christmas'), 'Christmas');
    expect(tipoTarjeta(_en, TipoTarjeta.ultimosCupos), 'Last spots');
    expect(problemaFlyer(_en, fotos: 0, tipo: TipoAnuncio.promocion, eslogan: ''), 'Choose at least 1 photo.');
    expect(problemaTarjeta(_en, TipoTarjeta.semana, rangos: 0, dias: 0, items: 0), 'Choose at least 1 active product or package.');
  });

  testWidgets('la pestaña Catálogo y Portafolio en inglés', (tester) async {
    SharedPreferences.setMockInitialValues({'apariencia.idioma': 'en'});
    tester.view
      ..physicalSize = const Size(420, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        proveedorPerfilRepositorio.overrideWithValue(PerfilFalso(negocio: negocioPrueba())),
        proveedorLogoRepositorio.overrideWithValue(LogoFalso()),
        proveedorCatalogoRepositorio.overrideWithValue(CatalogoFalso()),
        proveedorClientesRepositorio.overrideWithValue(ClientesFalso()),
        proveedorEventosRepositorio.overrideWithValue(EventosFalso()),
        proveedorGastosRepositorio.overrideWithValue(GastosFalso()),
        proveedorRecordatoriosRepositorio.overrideWithValue(RecordatoriosFalso()),
        proveedorServicioNotificaciones.overrideWithValue(NotificacionesFalsas()),
        proveedorSalidaPdf.overrideWithValue(SalidaPdfFalsa()),
      ],
      child: Consumer(
        builder: (context, ref, _) => MaterialApp(
          theme: TemaEventa.claro,
          locale: ref.watch(proveedorIdioma),
          localizationsDelegates: delegadosIdioma,
          supportedLocales: idiomasSoportados,
          home: const PantallaPrincipal(),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('destino-3')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Products', skipOffstage: false), findsWidgets);
    expect(find.textContaining('Portfolio', skipOffstage: false), findsWidgets);
    expect(find.text('All', skipOffstage: false), findsWidgets);
    expect(find.textContaining('Productos', skipOffstage: false), findsNothing);
  });
}
