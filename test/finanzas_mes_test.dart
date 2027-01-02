import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:eventaflex/datos/modelos/gasto.dart';
import 'package:eventaflex/logica/cotizacion.dart';
import 'package:eventaflex/logica/finanzas.dart';
import 'package:eventaflex/logica/finanzas_mes.dart';
import 'package:eventaflex/logica/presupuesto_mensual.dart';
import 'package:eventaflex/logica/seguimiento.dart';
import 'package:flutter_test/flutter_test.dart';

ResumenEvento ev(String fecha, String estado, {int total = 10000, int pagado = 10000}) =>
    ResumenEvento(fechaClave: fecha, estado: estado, totalCentavos: total, pagadoCentavos: pagado);

FichaSeguimiento ficha(String id, String fecha, String estado, {int total = 10000, int pagado = 0}) =>
    FichaSeguimiento(id: id, clienteId: 'k', clienteNombre: 'Ana', fechaClave: fecha, estado: estado,
        totalCentavos: total, pagadoCentavos: pagado);

PagoDelMes pago(String evento, String fechaPago, int monto, {String metodo = 'efectivo', String fechaEvento = '2027-01-20'}) =>
    PagoDelMes(eventoId: evento, clienteNombre: 'Ana', fechaClaveEvento: fechaEvento, fechaClave: fechaPago,
        montoCentavos: monto, metodoPago: metodo);

void main() {
  group('meses', () {
    test('desplaza entre años sin double ni DateTime', () {
      expect(FinanzasMes.desplazar('2027-01', -1), '2026-12');
      expect(FinanzasMes.desplazar('2026-12', 1), '2027-01');
      expect(FinanzasMes.desplazar('2027-03', -14), '2026-01');
      expect(FinanzasMes.desplazar('2027-03', 0), '2027-03');
    });

    test('valida el formato AAAA-MM', () {
      expect(FinanzasMes.esMes('2026-12'), isTrue);
      for (final malo in ['2026-13', '2026-00', '2026-1', '26-12', '2026-12-01']) {
        expect(FinanzasMes.esMes(malo), isFalse, reason: malo);
      }
    });
  });

  group('ganancia por eventos del mes', () {
    test('diciembre se calcula igual que la Ganancia del mes, y sin los anulados', () {
      final eventos = {
        'd1': ev('2026-12-05', EstadosEvento.confirmado, pagado: 10000),
        'd2': ev('2026-12-20', EstadosEvento.finalizado, pagado: 5000),
        'd3': ev('2026-12-21', EstadosEvento.reservaParcial, pagado: 2000),
        'e1': ev('2027-01-02', EstadosEvento.confirmado, pagado: 9999),
      };
      expect(FinanzasMes.eventosConGastos(eventos, '2026-12'), ['d1', 'd2']);
      final r = ResumenMes.calcular(
        eventos: eventos,
        gastosPorEvento: {
          'd1': const [
            MovimientoGasto(tipo: TiposGasto.insumo, montoCentavos: 1000),
            // Anulado y su corrección: solo cuenta la corrección.
            MovimientoGasto(tipo: TiposGasto.insumo, montoCentavos: 2550, anulado: true),
            MovimientoGasto(tipo: TiposGasto.insumo, montoCentavos: 2505),
          ],
          'd2': const [MovimientoGasto(tipo: TiposGasto.ayudante, montoCentavos: 1)],
        },
        hoy: FinanzasMes.primerDia('2026-12'),
      );
      expect((r.cobradoCentavos, r.gastosCentavos, r.gananciaCentavos, r.eventos), (15000, 3506, 11494, 2));
    });

    test('la rentabilidad del evento y la Caja también excluyen los anulados', () {
      final rent = Rentabilidad.calcular(cobradoCentavos: 10000, gastos: const [
        MovimientoGasto(tipo: TiposGasto.insumo, montoCentavos: 3000, anulado: true),
        MovimientoGasto(tipo: TiposGasto.insumo, montoCentavos: 1000),
        MovimientoGasto(tipo: TiposGasto.ayudante, montoCentavos: 500, anulado: true),
      ]);
      expect((rent.operativosCentavos, rent.ayudantesCentavos, rent.gananciaCentavos), (1000, 0, 9000));
      final caja = EstadoCaja.calcular(
        topeCentavos: 5000,
        eventos: {'d1': ev('2026-12-05', EstadosEvento.confirmado)},
        gastosPorEvento: {
          'd1': const [
            MovimientoGasto(tipo: TiposGasto.insumo, montoCentavos: 4000, anulado: true),
            MovimientoGasto(tipo: TiposGasto.insumo, montoCentavos: 1200),
          ],
        },
        hoy: '2026-12-15',
      );
      expect(caja.gastadoCentavos, 1200);
    });
  });

  group('cobrado en el mes', () {
    test('agrupa por la fecha real del pago, no por la del evento', () {
      final c = FinanzasMes.cobrado([
        // Anticipo de diciembre para un evento de enero: cuenta en diciembre.
        pago('e1', '2026-12-10', 3000, metodo: 'transferencia'),
        pago('e1', '2027-01-20', 7000),
        pago('e2', '2026-12-31', 1, fechaEvento: '2026-11-30'),
        pago('e3', '2026-12-01', 2500, metodo: ''),
      ], '2026-12');
      expect(c.totalCentavos, 5501);
      expect([for (final p in c.pagos) p.fechaClave], ['2026-12-01', '2026-12-10', '2026-12-31']);
      expect(c.porMetodo, {'': 2500, 'transferencia': 3000, 'efectivo': 1});
    });

    test('un mes sin pagos da cero', () {
      final c = FinanzasMes.cobrado([pago('e1', '2027-01-20', 7000)], '2026-12');
      expect(c.totalCentavos, 0);
      expect(c.pagos, isEmpty);
      expect(c.porMetodo, isEmpty);
    });
  });

  group('pendientes / por conciliar', () {
    test('reservas con saldo del mes y cotizaciones vencidas', () {
      final c = FinanzasMes.conciliar([
        ficha('r1', '2026-12-05', EstadosEvento.reservaParcial, pagado: 4000),
        ficha('r2', '2026-12-06', EstadosEvento.reservaParcial, pagado: 10000), // sin saldo
        ficha('b1', '2026-12-07', EstadosEvento.borrador),
        ficha('s1', '2026-12-28', EstadosEvento.enviado), // aún no vence
        ficha('c1', '2026-12-08', EstadosEvento.confirmado),
        ficha('r3', '2027-01-05', EstadosEvento.reservaParcial, pagado: 1000), // otro mes
      ], '2026-12', '2026-12-20');
      expect([for (final e in c.reservasConSaldo) e.id], ['r1']);
      expect([for (final e in c.cotizacionesVencidas) e.id], ['b1']);
      expect(c.saldoCentavos, 6000);
      expect(c.vacia, isFalse);
    });
  });

  group('anulación', () {
    test('motivo entre 3 y 120 caracteres, sin contar espacios de los extremos', () {
      expect(ValidacionGasto.motivoAnulacion('  ab  '), isNotNull);
      expect(ValidacionGasto.motivoAnulacion('abc'), isNull);
      expect(ValidacionGasto.motivoAnulacion('x' * 120), isNull);
      expect(ValidacionGasto.motivoAnulacion('x' * 121), isNotNull);
    });

    test('se puede anular en Finalizado, nunca en Cancelado', () {
      expect(ValidacionGasto.admiteAnulacion(EstadosEvento.finalizado), isTrue);
      expect(ValidacionGasto.admiteAnulacion(EstadosEvento.confirmado), isTrue);
      expect(ValidacionGasto.admiteAnulacion(EstadosEvento.cancelado), isFalse);
    });

    test('el gasto corregido lleva corrigeA y el alta nunca lleva campos de anulación', () {
      final original = Gasto(id: 'g', concepto: 'Harina', tipo: TiposGasto.insumo, montoCentavos: 500,
          fecha: Timestamp.fromMillisecondsSinceEpoch(0));
      expect(original.aMapa().keys, isNot(contains('corrigeA')));
      final corregido = original.comoCorreccionDe('g2', 'g');
      expect((corregido.id, corregido.corrigeA, corregido.esCorreccion), ('g2', 'g', true));
      expect(corregido.aMapa()['corrigeA'], 'g');
      for (final clave in ['anulado', 'anuladoEn', 'motivoAnulacion', 'reemplazadoPor']) {
        expect(corregido.aMapa().containsKey(clave), isFalse, reason: clave);
      }
      final leido = Gasto.desdeMapa('g', {
        ...original.aMapa(),
        'anulado': true,
        'motivoAnulacion': 'Monto mal escrito',
        'reemplazadoPor': 'g2',
      });
      expect((leido.anulado, leido.motivoAnulacion, leido.reemplazadoPor, leido.movimiento.anulado),
          (true, 'Monto mal escrito', 'g2', true));
    });
  });
}
