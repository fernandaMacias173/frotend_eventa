// Cotizador en español e inglés (DERCAS 19.8, v2.32).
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
import 'package:eventaflex/funciones/cotizador/datos_operacion.dart';
import 'package:eventaflex/funciones/cotizador/proforma_pdf.dart';
import 'package:eventaflex/funciones/cotizador/textos_cotizador.dart';
import 'package:eventaflex/funciones/dashboard/pantallas/pantalla_principal.dart';
import 'package:eventaflex/l10n/textos.dart';
import 'package:eventaflex/logica/cotizacion.dart';
import 'package:eventaflex/logica/modalidad_cobro.dart';
import 'package:eventaflex/logica/perfil_rubro.dart';
import 'package:eventaflex/logica/rubros.dart';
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

const _reglas = ['unidad', 'dia', 'hora', 'paquete'];

void main() {
  tearDown(() => IdiomaActual.usar('es'));

  test('en español todo dice lo mismo que antes', () {
    final rubros = [...Rubros.sugerencias.keys, Rubros.otro, 'Panadería artesanal', 'Quinta con piscina', ''];
    for (final regla in _reglas) {
      expect(sufijoPrecio(_es, regla), ModalidadCobro.sufijo(regla));
      for (final rubro in rubros) {
        expect(modalidadRubro(_es, regla, rubro), PerfilRubro.etiquetaModalidad(regla, rubro), reason: '$regla/$rubro');
      }
    }
    for (final r in const [
      ResultadoCapacidad(pedidosProduccion: 0, limiteProduccion: 0, faltantesStock: {}),
      ResultadoCapacidad(pedidosProduccion: 3, limiteProduccion: 3, faltantesStock: {}),
      ResultadoCapacidad(pedidosProduccion: 3, limiteProduccion: 3, faltantesStock: {'Sillas': 4, 'Carpas': 0}),
    ]) {
      expect(alertaCapacidadTraducida(_es, r), alertaCapacidad(r));
    }
    for (final (concepto, centavos) in [
      ('Norte', 500), ('Norte', null), ('Norte', 0), ('Norte', Envio.maxCentavos + 1), ('  ', 500),
      ('x' * (Envio.maxConcepto + 1), 500),
    ]) {
      expect(validarEnvio(_es, concepto: concepto, centavos: centavos), Envio.validar(concepto: concepto, centavos: centavos));
    }
    for (final n in [0, 2, 3, 4, 12]) {
      expect(stockLibreDia(_es, n), switch (n) { 0 => 'Sin stock ese día', <= 3 => 'Últimas $n ese día', _ => '$n libres ese día' });
    }
  });

  test('en inglés', () {
    expect(sufijoPrecio(_en, 'dia'), ' / day');
    expect(sufijoPrecio(_en, 'unidad'), ' each');
    expect(modalidadRubro(_en, 'unidad', Rubros.sugerencias.keys.first), isNot(contains('Por')));
    expect(
      alertaCapacidadTraducida(_en, const ResultadoCapacidad(pedidosProduccion: 2, limiteProduccion: 2, faltantesStock: {'Sillas': 4})),
      'Production limit reached: there are already 2 of 2 orders that day.\nNot enough stock of "Sillas": 4 left that day.',
    );
    expect(validarEnvio(_en, concepto: '', centavos: 500), 'Enter the delivery concept or area.');
    expect(stockLibreDia(_en, 2), 'Last 2 that day');
  });

  testWidgets('la pestaña Cotizador en inglés', (tester) async {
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
    await tester.tap(find.byKey(const ValueKey('destino-2')));
    await tester.pumpAndSettle();
    for (final s in ['1. Client', 'Choose or create a client', '2. Date and place', 'Choose the event date', '4. Summary', 'Save quote']) {
      expect(find.text(s, skipOffstage: false), findsWidgets, reason: s);
    }
    await tester.ensureVisible(find.byKey(const ValueKey('guardar-cotizacion')));
    await tester.tap(find.byKey(const ValueKey('guardar-cotizacion')));
    await tester.pumpAndSettle();
    expect(find.text('Choose the client.', skipOffstage: false), findsWidgets);
  });
}
