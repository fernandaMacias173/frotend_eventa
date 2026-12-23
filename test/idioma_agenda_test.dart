// Agenda en español e inglés (DERCAS 19.8, v2.32).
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
import 'package:eventaflex/datos/servicios/ubicacion_gps.dart';
import 'package:eventaflex/funciones/agenda/textos_agenda.dart';
import 'package:eventaflex/funciones/agenda/widgets/insignia_estado.dart';
import 'package:eventaflex/funciones/cotizador/proforma_pdf.dart';
import 'package:eventaflex/funciones/dashboard/pantallas/pantalla_principal.dart';
import 'package:eventaflex/l10n/textos.dart';
import 'package:eventaflex/logica/cotizacion.dart';
import 'package:eventaflex/logica/etiqueta_dia.dart';
import 'package:eventaflex/logica/hoja_ruta.dart';
import 'package:eventaflex/logica/modalidad_cobro.dart';
import 'package:eventaflex/logica/ocupacion_dia.dart';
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

OcupacionDia _dia(NivelDia nivel, {int eventos = 1, bool conflicto = false}) => OcupacionDia(
      fechaClave: '2026-12-20', nivel: nivel, porcentaje: 80, pedidosProduccion: 0,
      limiteProduccion: 0, eventosActivos: eventos, conflicto: conflicto,
    );

LineaCotizacion _linea(String regla, int duracion) => LineaCotizacion(
      inventarioId: 'c', nombre: 'Carpas', cantidad: 5, duracion: duracion,
      precioUnitarioCentavos: 100, reglaCobro: regla, control: 'stock',
    );

const _palabras = [
  'XV Años', 'Boda', 'Baby shower', 'Revelación', 'Cumple', 'Bautizo', 'Comunión', 'Confirmación', 'Graduación',
  'Aniversario', 'Despedida', 'Corporativo', 'Navidad', 'Pastel', 'Bocaditos', 'Catering', 'Fiesta', 'Evento',
];

void main() {
  tearDown(() => IdiomaActual.usar('es'));

  test('en español todo dice lo mismo que antes', () {
    EstadosEvento.etiquetas.forEach((k, v) => expect(estadoEvento(_es, k), v));
    for (final d in [
      _dia(NivelDia.verde), _dia(NivelDia.amarillo), _dia(NivelDia.rojo), _dia(NivelDia.verde, conflicto: true),
    ]) {
      expect(nivelDia(_es, d), d.etiqueta);
    }
    for (final p in _palabras) {
      for (final extra in [0, 2]) {
        final e = EtiquetaDia(texto: p, estado: EstadosEvento.confirmado, extra: extra);
        expect(etiquetaDia(_es, e), e.visible);
      }
    }
    for (final (regla, n) in [('unidad', 1), ('dia', 1), ('dia', 2), ('hora', 1), ('hora', 3)]) {
      expect(desgloseLinea(_es, _linea(regla, n)), ModalidadCobro.desglose(_linea(regla, n)));
    }
    for (final m in [MetodosPago.efectivo, MetodosPago.transferencia, '']) {
      expect(metodoPago(_es, m), MetodosPago.etiqueta(m));
    }
    for (final f in FallaUbicacion.values) {
      expect(fallaGps(_es, f), f.mensaje);
    }
    for (final v in ['', '  ', 'x' * (HojaRuta.maxTexto + 1), 'Cargar sillas']) {
      expect(validarTarea(_es, v), ValidacionHojaRuta.tarea(v));
    }
    for (final v in ['', '9:30', '25:00', 'abc']) {
      expect(validarHora(_es, v), ValidacionHojaRuta.hora(v));
    }
    expect(notaPago(_es, 'Abono'), 'Abono');
  });

  test('en inglés; lo escrito por el dueño no se traduce', () {
    expect(estadoEvento(_en, EstadosEvento.reservaParcial), 'Partial booking');
    expect(nivelDia(_en, _dia(NivelDia.amarillo)), 'Almost full');
    expect(resumenDia(_en, _dia(NivelDia.rojo, eventos: 2)), 'Full, 2 events');
    expect(resumenDia(_en, null), 'no events');
    expect(etiquetaDia(_en, const EtiquetaDia(texto: 'Boda', estado: 'confirmado', extra: 1)), 'Wedding +1');
    expect(etiquetaDia(_en, const EtiquetaDia(texto: 'Sillas', estado: 'confirmado', extra: 0)), 'Sillas');
    expect(desgloseLinea(_en, _linea('dia', 2)), '5 Carpas × 2 days');
    expect(metodoPago(_en, MetodosPago.transferencia), 'Transfer');
    expect(notaPago(_en, 'Saldo'), 'Balance');
    expect(notaPago(_en, 'Pago adelantado'), 'Pago adelantado');
    expect(validarHora(_en, '25:00'), 'Use 24-hour format, for example 15:30.');
  });

  testWidgets('la insignia de estado y la pestaña Agenda en inglés', (tester) async {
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
    await tester.tap(find.byKey(const ValueKey('destino-1')));
    await tester.pumpAndSettle();
    for (final s in ['Month', 'Week', 'Today', 'Book on this day', 'Free day. Book an event to start quoting.']) {
      expect(find.text(s, skipOffstage: false), findsWidgets, reason: s);
    }
    expect(find.byKey(const ValueKey('titulo-mes')), findsOneWidget);
    expect(find.byTooltip('Next month'), findsOneWidget);

    await tester.pumpWidget(Localizations(
      locale: const Locale('en'),
      delegates: delegadosIdioma,
      child: const Directionality(
        textDirection: TextDirection.ltr,
        child: InsigniaEstado(estado: EstadosEvento.reservaParcial),
      ),
    ));
    expect(find.text('Partial booking'), findsOneWidget);
  });
}
