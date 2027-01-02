// Maqueta visual en español e inglés (DERCAS 19.8, v2.32).
import 'dart:io';

import 'package:eventaflex/core/idioma.dart';
import 'package:eventaflex/core/tema/tema_app.dart';
import 'package:eventaflex/datos/modelos/cliente.dart';
import 'package:eventaflex/datos/modelos/item_inventario.dart';
import 'package:eventaflex/datos/repositorios/catalogo_repositorio.dart';
import 'package:eventaflex/datos/repositorios/clientes_repositorio.dart';
import 'package:eventaflex/datos/repositorios/eventos_repositorio.dart';
import 'package:eventaflex/datos/repositorios/gastos_repositorio.dart';
import 'package:eventaflex/datos/repositorios/perfil_repositorio.dart';
import 'package:eventaflex/datos/repositorios/recordatorios_repositorio.dart';
import 'package:eventaflex/datos/servicios/apariencia_servicio.dart';
import 'package:eventaflex/datos/servicios/maqueta_local.dart';
import 'package:eventaflex/datos/servicios/notificaciones_servicio.dart';
import 'package:eventaflex/funciones/cotizador/proforma_pdf.dart';
import 'package:eventaflex/funciones/dashboard/pantallas/pantalla_principal.dart';
import 'package:eventaflex/funciones/maqueta/textos_maqueta.dart';
import 'package:eventaflex/l10n/textos.dart';
import 'package:eventaflex/logica/maqueta/pieza_maqueta.dart';
import 'package:eventaflex/logica/maqueta/plantilla_maqueta.dart';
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
import 'modulo4_test.dart' show pulsar;

final _es = lookupTextos(const Locale('es'));
final _en = lookupTextos(const Locale('en'));

/// Almacén de la maqueta sin disco.
class _LocalEnMemoria extends MaquetaLocal {
  _LocalEnMemoria() : super(Directory('no-se-usa'));

  @override
  Future<Map<String, RecorteArticulo>> cargarRecortes() async => {};
  @override
  Future<List<String>> cargarFondos() async => [];
  @override
  Future<List<PlantillaMaqueta>> cargarPlantillas() async => [];
  @override
  Future<List<PiezaMaqueta>> cargarPiezas() async => [];
}

void main() {
  tearDown(() => IdiomaActual.usar('es'));

  test('en español los mensajes dicen lo mismo que la lógica', () {
    expect(agotadoMaqueta(_es, 'Silla', 4), mensajeAgotado('Silla', 4));
    expect(produccionLlenaMaqueta(_es, 3, 5), mensajeProduccionLlena(3, 5));
    for (final v in ['', '  ', 'Empanadas', 'x' * (maxNombrePieza + 1)]) {
      expect(validarNombrePiezaTraducido(_es, v), validarNombrePieza(v));
    }
    for (final v in ['', 'Tortas']) {
      expect(validarCategoriaPiezaTraducido(_es, v), validarCategoriaPieza(v));
    }
    for (final v in [null, 0, 250]) {
      expect(validarPrecioPiezaTraducido(_es, v), validarPrecioPieza(v));
    }
    for (final v in ['', '0', '2.5', 'abc', '50', '${maxTopePieza + 1}']) {
      expect(errorTopePieza(_es, v), leerTopePieza(v).error);
    }
  });

  test('en inglés', () {
    expect(agotadoMaqueta(_en, 'Chair', 2), "Out of stock: you can't add more units of Chair (maximum available: 2).");
    expect(validarNombrePiezaTraducido(_en, ''), 'Enter the name of the piece.');
    expect(errorTopePieza(_en, '0'), 'Enter a whole number from 1 to $maxTopePieza, or leave it empty.');
  });

  testWidgets('la maqueta en inglés', (tester) async {
    SharedPreferences.setMockInitialValues({'apariencia.idioma': 'en'});
    tester.view
      ..physicalSize = const Size(1080, 2340)
      ..devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    const silla = ItemInventario(
      id: 'silla', nombre: 'Silla Tiffany', categoria: 'Mobiliario', precioCentavos: 200, control: 'stock', stockTotal: 2,
    );
    final clientes = ClientesFalso([const Cliente(id: 'k1', nombre: 'Ana Vera', whatsapp: '+593991111111')]);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        proveedorPerfilRepositorio.overrideWithValue(PerfilFalso(negocio: negocioPrueba(categorias: const ['Mobiliario'], rubro: 'Decoración'))),
        proveedorCatalogoRepositorio.overrideWithValue(CatalogoFalso([silla])),
        proveedorClientesRepositorio.overrideWithValue(clientes),
        proveedorEventosRepositorio.overrideWithValue(EventosFalso(null, clientes)),
        proveedorGastosRepositorio.overrideWithValue(GastosFalso()),
        proveedorRecordatoriosRepositorio.overrideWithValue(RecordatoriosFalso()),
        proveedorServicioNotificaciones.overrideWithValue(NotificacionesFalsas()),
        proveedorSalidaPdf.overrideWithValue(SalidaPdfFalsa()),
        proveedorAbrirMaquetaLocal.overrideWithValue((_) async => _LocalEnMemoria()),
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
    await pulsar(tester, find.byKey(const ValueKey('destino-2')));
    await pulsar(tester, find.byKey(const ValueKey('elegir-fecha')));
    await pulsar(tester, find.text('OK'));
    await pulsar(tester, find.byKey(const ValueKey('cotizacion-maqueta')));

    expect(find.text('Visual mockup'), findsOneWidget);
    expect(find.text('Avail: 2'), findsOneWidget);
    expect(find.text('Add to Quote', skipOffstage: false), findsWidgets);
    final colocar = find.byKey(const ValueKey('maqueta-articulo-silla'));
    await pulsar(tester, colocar);
    await pulsar(tester, colocar);
    expect(find.text('Sold out'), findsOneWidget);
    await pulsar(tester, colocar);
    expect(find.text("Out of stock: you can't add more units of Silla Tiffany (maximum available: 2)."), findsOneWidget);
    await pulsar(tester, find.byKey(const ValueKey('maqueta-modo-rapido')));
    expect(find.text('Quick mode: everything is drawn without photos.'), findsOneWidget);
    expect(find.textContaining('Agotado', skipOffstage: false), findsNothing);
  });
}
