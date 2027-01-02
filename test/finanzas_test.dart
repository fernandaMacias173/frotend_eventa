import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:eventaflex/core/tema/tema_app.dart';
import 'package:eventaflex/core/utilidades/fechas.dart';
import 'package:eventaflex/datos/modelos/cliente.dart';
import 'package:eventaflex/datos/modelos/evento.dart';
import 'package:eventaflex/datos/modelos/gasto.dart';
import 'package:eventaflex/datos/repositorios/catalogo_repositorio.dart';
import 'package:eventaflex/datos/repositorios/clientes_repositorio.dart';
import 'package:eventaflex/datos/repositorios/eventos_repositorio.dart';
import 'package:eventaflex/datos/repositorios/gastos_repositorio.dart';
import 'package:eventaflex/datos/repositorios/recordatorios_repositorio.dart';
import 'package:eventaflex/datos/servicios/notificaciones_servicio.dart';
import 'package:eventaflex/datos/repositorios/perfil_repositorio.dart';
import 'package:eventaflex/funciones/cotizador/proforma_pdf.dart';
import 'package:eventaflex/funciones/dashboard/pantallas/pantalla_principal.dart';
import 'package:eventaflex/logica/cotizacion.dart';
import 'package:eventaflex/logica/finanzas.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'apoyo/catalogo_falso.dart';
import 'apoyo/clientes_falso.dart';
import 'apoyo/eventos_falso.dart';
import 'apoyo/gastos_falso.dart';
import 'apoyo/recordatorios_falso.dart';
import 'apoyo/perfil_falso.dart';
import 'modulo4_test.dart' show pulsar;


ResumenEvento _r(String fecha, String estado, {int total = 10000, int pagado = 10000}) =>
    ResumenEvento(fechaClave: fecha, estado: estado, totalCentavos: total, pagadoCentavos: pagado);

void main() {
  group('Rentabilidad (DERCAS 11)', () {
    test('Ganancia Neta Real = cobrado − gastos − ayudantes, al centavo', () {
      final r = Rentabilidad.calcular(cobradoCentavos: 27000, gastos: const [
        MovimientoGasto(tipo: 'insumo', montoCentavos: 4599),
        MovimientoGasto(tipo: 'transporte', montoCentavos: 1501),
        MovimientoGasto(tipo: 'dano', montoCentavos: 1),
        MovimientoGasto(tipo: 'ayudante', montoCentavos: 2500),
        MovimientoGasto(tipo: 'ayudante', montoCentavos: 2500),
      ]);
      expect(r.operativosCentavos, 6101);
      expect(r.ayudantesCentavos, 5000);
      expect(r.gastosCentavos, 11101);
      expect(r.gananciaCentavos, 15899);
      expect(r.hayPerdida, isFalse);
      // 15899 / 27000 = 58,885 % → 59 %.
      expect(r.margenPorcentaje, 59);
    });

    test('margen redondea medio hacia arriba y admite pérdida', () {
      expect(Rentabilidad.calcular(cobradoCentavos: 10000, gastos: const [MovimientoGasto(tipo: 'otro', montoCentavos: 2550)])
          .margenPorcentaje, 75); // 74,5 %
      final perdida = Rentabilidad.calcular(cobradoCentavos: 1000, gastos: const [MovimientoGasto(tipo: 'insumo', montoCentavos: 1500)]);
      expect(perdida.gananciaCentavos, -500);
      expect(perdida.hayPerdida, isTrue);
      expect(perdida.margenPorcentaje, -50);
    });

    test('sin cobros no hay margen', () {
      final r = Rentabilidad.calcular(cobradoCentavos: 0, gastos: const [MovimientoGasto(tipo: 'ayudante', montoCentavos: 900)]);
      expect(r.margenPorcentaje, isNull);
      expect(r.gananciaCentavos, -900);
    });
  });

  group('ResumenMes (Dashboard)', () {
    test('solo Confirmados y Finalizados del mes; reserva parcial va a por cobrar', () {
      final m = ResumenMes.calcular(
        hoy: '2026-12-04',
        eventos: {
          'conf': _r('2026-12-20', EstadosEvento.confirmado),
          'fin': _r('2026-12-01', EstadosEvento.finalizado, total: 5000, pagado: 5000),
          'reserva': _r('2026-12-10', EstadosEvento.reservaParcial, pagado: 3000),
          'borrador': _r('2026-12-11', EstadosEvento.borrador, pagado: 0),
          'cancelado': _r('2026-12-12', EstadosEvento.cancelado, pagado: 2000),
          'otroMes': _r('2026-11-30', EstadosEvento.finalizado),
        },
        gastosPorEvento: const {
          'conf': [MovimientoGasto(tipo: 'insumo', montoCentavos: 1234), MovimientoGasto(tipo: 'ayudante', montoCentavos: 2000)],
          'fin': [MovimientoGasto(tipo: 'transporte', montoCentavos: 500)],
          'reserva': [MovimientoGasto(tipo: 'insumo', montoCentavos: 999)],
          'otroMes': [MovimientoGasto(tipo: 'insumo', montoCentavos: 999)],
        },
      );
      expect(m.eventos, 2);
      expect(m.cobradoCentavos, 15000);
      expect(m.gastosCentavos, 3734);
      expect(m.gananciaCentavos, 11266);
      expect(m.porCobrarCentavos, 7000);
    });
  });

  group('ValidacionGasto', () {
    test('concepto, nombre de ayudante y monto', () {
      expect(ValidacionGasto.concepto('  '), isNotNull);
      expect(ValidacionGasto.concepto('a' * 81), isNotNull);
      expect(ValidacionGasto.concepto('Harina'), isNull);
      expect(ValidacionGasto.nombreAyudante(''), isNotNull);
      expect(ValidacionGasto.monto(null), isNotNull);
      expect(ValidacionGasto.monto(0), isNotNull);
      expect(ValidacionGasto.monto(100000001), isNotNull);
      expect(ValidacionGasto.monto(2550), isNull);
    });

    test('solo Reserva parcial y Confirmado admiten gastos', () {
      expect(ValidacionGasto.admiteGastos(EstadosEvento.reservaParcial), isTrue);
      expect(ValidacionGasto.admiteGastos(EstadosEvento.confirmado), isTrue);
      for (final e in [EstadosEvento.borrador, EstadosEvento.enviado, EstadosEvento.finalizado, EstadosEvento.cancelado]) {
        expect(ValidacionGasto.admiteGastos(e), isFalse);
      }
    });

    test('nombreAyudante solo se guarda en gastos de ayudante', () {
      final f = Timestamp.fromDate(DateTime.utc(2026, 12, 4, 17));
      expect(Gasto(id: 'a', concepto: 'Flete', tipo: 'transporte', montoCentavos: 1, fecha: f, nombreAyudante: 'X')
          .aMapa().containsKey('nombreAyudante'), isFalse);
      expect(Gasto(id: 'b', concepto: 'Mesero', tipo: 'ayudante', montoCentavos: 1, fecha: f, nombreAyudante: 'Luis')
          .aMapa()['nombreAyudante'], 'Luis');
    });
  });

  group('Pantallas', () {
    final hoy = Fechas.fechaClave(Fechas.mediodiaEcuador(DateTime.now()));
    Evento evento(String id, String estado) => Evento(
          id: id, clienteId: 'k1', clienteNombre: 'Ana Vera',
          fecha: Timestamp.fromDate(Fechas.mediodiaEcuador(DateTime.now())), fechaClave: hoy,
          estado: estado, totalCentavos: 10000, totalPagadoCentavos: 10000,
          pagos: [Pago(id: 'p1', montoCentavos: 10000, fecha: Timestamp.now())],
        );
    final harina = Gasto(
      id: 'h', concepto: 'Harina y fondant', tipo: 'insumo', montoCentavos: 2550,
      fecha: Timestamp.fromDate(Fechas.mediodiaEcuador(DateTime.now())),
    );

    Widget marco(EventosFalso eventos, GastosFalso gastos) {
      final clientes = ClientesFalso([const Cliente(id: 'k1', nombre: 'Ana Vera', whatsapp: '+593991111111')]);
      return ProviderScope(
        overrides: [
          proveedorPerfilRepositorio.overrideWithValue(PerfilFalso(negocio: negocioPrueba())),
          proveedorCatalogoRepositorio.overrideWithValue(CatalogoFalso(const [])),
          proveedorClientesRepositorio.overrideWithValue(clientes),
          proveedorEventosRepositorio.overrideWithValue(eventos),
          proveedorGastosRepositorio.overrideWithValue(gastos),
          proveedorRecordatoriosRepositorio.overrideWithValue(RecordatoriosFalso()),
          proveedorServicioNotificaciones.overrideWithValue(NotificacionesFalsas()),
          proveedorSalidaPdf.overrideWithValue(SalidaPdfFalsa()),
        ],
        child: MaterialApp(theme: TemaEventa.claro, home: const PantallaPrincipal()),
      );
    }

    String texto(WidgetTester t, String clave) => t.widget<Text>(find.byKey(ValueKey(clave), skipOffstage: false)).data!;

    testWidgets('Dashboard: cobrado, gastos y Ganancia Neta del mes con margen', (tester) async {
      await tester.pumpWidget(marco(EventosFalso([evento('e1', EstadosEvento.confirmado)]), GastosFalso({'e1': [harina]})));
      await tester.pumpAndSettle();
      expect(texto(tester, 'finanzas-cobrado'), '\$100,00');
      expect(texto(tester, 'finanzas-gastos'), '− \$25,50');
      expect(texto(tester, 'finanzas-ganancia'), '\$74,50');
      expect(find.text('Margen 75 %', skipOffstage: false), findsOneWidget);
    });

    testWidgets('ficha: registra un pago a ayudante y recalcula la ganancia', (tester) async {
      final gastos = GastosFalso({'e1': [harina]});
      await tester.pumpWidget(marco(EventosFalso([evento('e1', EstadosEvento.confirmado)]), gastos));
      await tester.pumpAndSettle();
      await pulsar(tester, find.byKey(const ValueKey('destino-1')));
      await pulsar(tester, find.byKey(const ValueKey('evento-e1')));
      expect(texto(tester, 'rent-ganancia'), '\$74,50');

      await pulsar(tester, find.byKey(const ValueKey('registrar-ayudante')));
      await pulsar(tester, find.byKey(const ValueKey('gasto-guardar')));
      expect(find.text('Escribe el nombre del ayudante.'), findsOneWidget);
      expect(find.text('Escribe un monto mayor que 0.'), findsOneWidget);
      await tester.enterText(find.byKey(const ValueKey('gasto-nombre-ayudante')), 'Luis Mera');
      await tester.enterText(find.byKey(const ValueKey('gasto-monto')), '20');
      await pulsar(tester, find.byKey(const ValueKey('gasto-guardar')));

      final nuevo = gastos.gastos['e1']!.last;
      expect((nuevo.tipo, nuevo.nombreAyudante, nuevo.montoCentavos, nuevo.concepto),
          ('ayudante', 'Luis Mera', 2000, 'Pago a ayudante'));
      expect(Fechas.fechaClave(nuevo.fecha.toDate()), hoy);
      expect(texto(tester, 'rent-ayudantes'), '− \$20,00');
      expect(texto(tester, 'rent-ganancia'), '\$54,50');

      // v2.35: un gasto no se borra; se anula y queda visible sin sumar.
      await pulsar(tester, find.byKey(const ValueKey('anular-gasto-h')));
      await tester.enterText(find.byKey(const ValueKey('motivo-anulacion')), 'Repetido');
      await pulsar(tester, find.byKey(const ValueKey('anular-con-correccion')));
      await pulsar(tester, find.byKey(const ValueKey('confirmar-anular-gasto')));
      expect(gastos.gastos['e1']!.map((g) => (g.id, g.anulado)), [('h', true), ('g0', false)]);
      expect(texto(tester, 'rent-ganancia'), '\$80,00');
    });

    testWidgets('evento finalizado: muestra la ganancia; no agrega gastos, solo permite anular', (tester) async {
      await tester.pumpWidget(marco(EventosFalso([evento('e1', EstadosEvento.finalizado)]), GastosFalso({'e1': [harina]})));
      await tester.pumpAndSettle();
      await pulsar(tester, find.byKey(const ValueKey('destino-1')));
      await pulsar(tester, find.byKey(const ValueKey('evento-e1')));
      expect(texto(tester, 'rent-ganancia'), '\$74,50');
      expect(find.byKey(const ValueKey('registrar-gasto')), findsNothing);
      expect(find.byKey(const ValueKey('anular-gasto-h')), findsOneWidget);
    });
  });
}
