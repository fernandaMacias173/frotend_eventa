// Clientes y Finanzas en español e inglés (DERCAS 19.8, v2.32).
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
import 'package:eventaflex/funciones/clientes_finanzas/pantallas/pantalla_cliente.dart';
import 'package:eventaflex/funciones/clientes_finanzas/textos_clientes.dart';
import 'package:eventaflex/funciones/dashboard/pantallas/pantalla_principal.dart';
import 'package:eventaflex/l10n/textos.dart';
import 'package:eventaflex/logica/clientes.dart';
import 'package:eventaflex/logica/finanzas.dart';
import 'package:eventaflex/logica/perfil_rubro.dart';
import 'package:eventaflex/logica/presupuesto_mensual.dart';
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

void main() {
  tearDown(() => IdiomaActual.usar('es'));

  test('en español todo dice lo mismo que antes', () {
    for (final c in ['nuevo', 'recurrente', 'vip']) {
      expect(categoriaCliente(_es, c), ReglasClientes.etiquetas[c]);
    }
    CategoriasCaja.etiquetas.forEach((k, v) => expect(categoriaCaja(_es, k), v));
    TiposGasto.etiquetas.forEach((_, v) => expect(categoriaGasto(_es, v), v));
    final rubros = [...Rubros.sugerencias.keys, Rubros.otro, 'Quinta con piscina'];
    for (final rubro in rubros) {
      for (final c in PerfilRubro.categoriasGasto(rubro)) {
        // Cada categoría de gasto tiene su traducción (no cae en "otra").
        expect(categoriaGasto(_es, c.etiqueta), c.etiqueta);
        expect(categoriaGasto(_en, c.etiqueta), isNot(c.etiqueta == 'Transporte' ? 'Transporte' : c.etiqueta), reason: c.etiqueta);
        for (final v in ['', 'Camión', 'x' * 75, 'x' * 81]) {
          expect(validarConceptoConCategoria(_es, c, v), PerfilRubro.validarConcepto(c, v), reason: '${c.etiqueta}/$v');
        }
        final guardado = PerfilRubro.conceptoConCategoria(c, 'camión');
        expect(categoriaDeGasto(_es, guardado, c.tipo), PerfilRubro.leerConcepto(guardado, c.tipo).categoria);
      }
    }
    for (final v in ['', '  ', 'Ana', 'x' * (ReglasClientes.maxNombre + 1)]) {
      expect(validarNombreCliente(_es, v), ReglasClientes.validarNombre(v));
    }
    for (final v in ['', '099', '0991234567']) {
      expect(validarWhatsappCliente(_es, v), ReglasClientes.validarWhatsapp(v));
    }
    for (final v in ['', 'ana@', 'ana@correo.ec']) {
      expect(validarCorreoCliente(_es, v), ReglasClientes.validarCorreo(v));
    }
    for (final v in ['', '123', '0912345678', '0912345678001']) {
      expect(validarIdentificacionCliente(_es, v), ReglasClientes.validarIdentificacion(v));
    }
    expect(validarLargoCliente(_es, 'x' * 300, 200), ReglasClientes.validarLargo('x' * 300, 200));
    for (final c in [null, 0, 500, ValidacionGasto.maxMontoCentavos + 1]) {
      expect(validarTope(_es, c), ValidacionPresupuesto.tope(c));
      expect(validarMontoGasto(_es, c), ValidacionGasto.monto(c));
    }
    for (final v in ['', 'Mesero', 'x' * 81]) {
      expect(validarConceptoGasto(_es, v), ValidacionGasto.concepto(v));
      expect(validarNombreAyudante(_es, v), ValidacionGasto.nombreAyudante(v));
    }
  });

  test('en inglés; lo escrito por el dueño no se traduce', () {
    expect(categoriaCliente(_en, 'recurrente'), 'Returning');
    expect(categoriaCaja(_en, TiposGasto.transporte), 'Fares and freight');
    expect(conceptoGasto(_en, 'Flete / Transporte · camión', TiposGasto.transporte), 'Freight / Transport · camión');
    expect(conceptoGasto(_en, 'Harina para 3 pasteles', TiposGasto.insumo), 'Harina para 3 pasteles');
    expect(validarIdentificacionCliente(_en, '123'), 'An ID has 10 digits and a RUC has 13.');
    expect(validarTope(_en, 0), 'Enter a limit greater than 0.');
  });

  testWidgets('la pestaña Clientes y Finanzas en inglés', (tester) async {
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
    await tester.tap(find.byKey(const ValueKey('destino-4')));
    await tester.pumpAndSettle();
    for (final s in ['Search by name or phone', 'All', 'Returning', 'Regular', 'New']) {
      expect(find.text(s, skipOffstage: false), findsWidgets, reason: s);
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(ProviderScope(
      overrides: [proveedorClientesRepositorio.overrideWithValue(ClientesFalso())],
      child: MaterialApp(
        theme: TemaEventa.claro,
        locale: const Locale('en'),
        localizationsDelegates: delegadosIdioma,
        supportedLocales: idiomasSoportados,
        home: const PantallaCliente(umbralRecurrente: 2, umbralVip: 5),
      ),
    ));
    await tester.pumpAndSettle();
    for (final s in ['New client', 'Full name', 'Phone / WhatsApp', 'Only record the data your client allowed you to keep.']) {
      expect(find.text(s, skipOffstage: false), findsWidgets, reason: s);
    }
    await tester.ensureVisible(find.byKey(const ValueKey('guardar-cliente')));
    await tester.tap(find.byKey(const ValueKey('guardar-cliente')));
    await tester.pumpAndSettle();
    expect(find.text("Enter the client's name.", skipOffstage: false), findsOneWidget);
  });
}
