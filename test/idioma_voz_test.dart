// Aviso de la voz y Flexi (DERCAS 19.8, v2.32): siguen en español; con la
// app en inglés se muestra "The voice assistant and Flexi work in Spanish."
import 'package:eventaflex/core/idioma.dart';
import 'package:eventaflex/core/tema/tema_app.dart';
import 'package:eventaflex/datos/repositorios/catalogo_repositorio.dart';
import 'package:eventaflex/datos/repositorios/clientes_repositorio.dart';
import 'package:eventaflex/datos/repositorios/eventos_repositorio.dart';
import 'package:eventaflex/datos/repositorios/gastos_repositorio.dart';
import 'package:eventaflex/datos/repositorios/perfil_repositorio.dart';
import 'package:eventaflex/datos/repositorios/recordatorios_repositorio.dart';
import 'package:eventaflex/datos/servicios/apariencia_servicio.dart';
import 'package:eventaflex/datos/servicios/notificaciones_servicio.dart';
import 'package:eventaflex/datos/servicios/voz_servicio.dart';
import 'package:eventaflex/funciones/cotizador/proforma_pdf.dart';
import 'package:eventaflex/funciones/dashboard/pantallas/pantalla_principal.dart';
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
import 'asistente_panel_test.dart' show VozFalsa;
import 'modulo4_test.dart' show pulsar;

void main() {
  tearDown(() => IdiomaActual.usar('es'));

  Future<void> abrir(WidgetTester tester, String idioma) async {
    SharedPreferences.setMockInitialValues({'apariencia.idioma': idioma});
    tester.view.physicalSize = const Size(1080, 2400);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        proveedorPerfilRepositorio.overrideWithValue(PerfilFalso(negocio: negocioPrueba())),
        proveedorCatalogoRepositorio.overrideWithValue(CatalogoFalso()),
        proveedorClientesRepositorio.overrideWithValue(ClientesFalso()),
        proveedorEventosRepositorio.overrideWithValue(EventosFalso()),
        proveedorGastosRepositorio.overrideWithValue(GastosFalso()),
        proveedorRecordatoriosRepositorio.overrideWithValue(RecordatoriosFalso()),
        proveedorServicioNotificaciones.overrideWithValue(NotificacionesFalsas()),
        proveedorServicioVoz.overrideWithValue(VozFalsa()),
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
    await pulsar(tester, find.byKey(const ValueKey('abrir-asistente')));
  }

  testWidgets('en inglés Flexi muestra el aviso y sigue en español', (tester) async {
    await abrir(tester, 'en');
    expect(find.text('The voice assistant and Flexi work in Spanish.'), findsOneWidget);
    expect(find.text('¿Cuánto me deben?'), findsOneWidget, reason: 'las sugerencias siguen en español');
  });

  testWidgets('en español no hay aviso', (tester) async {
    await abrir(tester, 'es');
    expect(find.byKey(const ValueKey('flexi-solo-espanol')), findsNothing);
  });
}
