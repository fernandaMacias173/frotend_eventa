import 'package:eventaflex/logica/cotizacion.dart';
import 'package:eventaflex/logica/seguimiento.dart';
import 'package:flutter_test/flutter_test.dart';

FichaSeguimiento ficha(
  String id,
  String fecha,
  String estado, {
  String cliente = 'k1',
  String nombre = 'Ana Vera',
  int total = 10000,
  int pagado = 0,
}) =>
    FichaSeguimiento(
      id: id,
      clienteId: cliente,
      clienteNombre: nombre,
      fechaClave: fecha,
      estado: estado,
      totalCentavos: total,
      pagadoCentavos: pagado,
    );

void main() {
  const hoy = '2027-01-15';

  group('cotizaciones pendientes', () {
    test('incluye Borrador y Enviado de meses anteriores, agrupados por mes en orden', () {
      final grupos = Seguimiento.pendientes([
        ficha('e3', '2027-01-20', EstadosEvento.enviado),
        ficha('e1', '2026-12-05', EstadosEvento.borrador),
        ficha('e2', '2026-12-28', EstadosEvento.enviado),
        ficha('e4', '2027-02-01', EstadosEvento.borrador),
        ficha('x1', '2026-12-10', EstadosEvento.reservaParcial),
        ficha('x2', '2026-12-11', EstadosEvento.confirmado),
        ficha('x3', '2026-12-12', EstadosEvento.cancelado),
        ficha('x4', '2026-12-13', EstadosEvento.finalizado),
      ]);
      expect([for (final g in grupos) g.mes], ['2026-12', '2027-01', '2027-02']);
      expect([for (final g in grupos) for (final e in g.eventos) e.id], ['e1', 'e2', 'e3', 'e4']);
    });

    test('el total coincide con la métrica del Dashboard', () {
      final eventos = [
        ficha('e1', '2026-12-05', EstadosEvento.borrador),
        ficha('e2', '2027-01-20', EstadosEvento.enviado),
        ficha('e3', '2027-01-21', EstadosEvento.confirmado),
      ];
      final enLista = Seguimiento.pendientes(eventos).fold(0, (s, g) => s + g.eventos.length);
      final metrica = Metricas.calcular([
        for (final e in eventos)
          ResumenEvento(fechaClave: e.fechaClave, estado: e.estado, totalCentavos: e.totalCentavos, pagadoCentavos: e.pagadoCentavos),
      ], hoy).pendientes;
      expect(enLista, metrica);
    });

    test('marca como vencidas las de fecha pasada, no las de hoy ni futuras', () {
      expect(Seguimiento.vencido(ficha('a', '2026-12-31', EstadosEvento.borrador), hoy), isTrue);
      expect(Seguimiento.vencido(ficha('b', hoy, EstadosEvento.borrador), hoy), isFalse);
      expect(Seguimiento.vencido(ficha('c', '2027-01-16', EstadosEvento.borrador), hoy), isFalse);
    });

    test('sin pendientes devuelve una lista vacía', () {
      expect(Seguimiento.pendientes([ficha('x', hoy, EstadosEvento.confirmado)]), isEmpty);
      expect(Seguimiento.pendientes(const []), isEmpty);
    });
  });

  group('por cobrar', () {
    test('agrupa Reservas Parciales por cliente, del mayor saldo al menor', () {
      final saldos = Seguimiento.porCobrar([
        ficha('a1', '2027-01-20', EstadosEvento.reservaParcial, cliente: 'kA', nombre: 'Ana', total: 10000, pagado: 4000),
        ficha('a2', '2026-12-10', EstadosEvento.reservaParcial, cliente: 'kA', nombre: 'Ana', total: 5000, pagado: 1000),
        ficha('b1', '2027-01-05', EstadosEvento.reservaParcial, cliente: 'kB', nombre: 'Beto', total: 20000, pagado: 5000),
        ficha('c1', '2027-01-06', EstadosEvento.confirmado, cliente: 'kC', nombre: 'Caro', total: 9000, pagado: 9000),
        ficha('d1', '2027-01-07', EstadosEvento.borrador, cliente: 'kD', nombre: 'Dani', total: 9000),
      ]);
      expect([for (final s in saldos) s.clienteId], ['kB', 'kA']);
      expect(saldos.first.saldoCentavos, 15000);
      expect(saldos.last.saldoCentavos, 10000); // 6000 + 4000, al centavo
      // Dentro del cliente, del evento más antiguo (diciembre) al más reciente.
      expect([for (final e in saldos.last.eventos) e.id], ['a2', 'a1']);
    });

    test('la suma coincide con la métrica, al centavo, incluso con sobrepago', () {
      final eventos = [
        ficha('a', '2027-01-20', EstadosEvento.reservaParcial, total: 2551, pagado: 1),
        ficha('b', '2026-12-10', EstadosEvento.reservaParcial, cliente: 'k2', total: 1000, pagado: 1500),
        ficha('c', '2027-02-10', EstadosEvento.reservaParcial, cliente: 'k3', total: 999, pagado: 0),
      ];
      final suma = Seguimiento.porCobrar(eventos).fold(0, (s, c) => s + c.saldoCentavos);
      final metrica = Metricas.calcular([
        for (final e in eventos)
          ResumenEvento(fechaClave: e.fechaClave, estado: e.estado, totalCentavos: e.totalCentavos, pagadoCentavos: e.pagadoCentavos),
      ], hoy).porCobrar;
      expect(suma, 3549);
      expect(suma, metrica);
    });

    test('omite reservas sin saldo y agrupa por nombre si no hay cliente enlazado', () {
      final saldos = Seguimiento.porCobrar([
        ficha('a', '2027-01-20', EstadosEvento.reservaParcial, total: 1000, pagado: 1000),
        ficha('b', '2027-01-21', EstadosEvento.reservaParcial, cliente: '', nombre: 'Luis ', pagado: 2000),
        ficha('c', '2027-01-22', EstadosEvento.reservaParcial, cliente: '', nombre: 'Luis', pagado: 3000),
      ]);
      expect(saldos, hasLength(1));
      expect(saldos.single.clienteId, '');
      expect(saldos.single.saldoCentavos, 15000);
    });

    test('usa el nombre del evento más reciente y desempata por nombre', () {
      final saldos = Seguimiento.porCobrar([
        ficha('a1', '2026-12-01', EstadosEvento.reservaParcial, cliente: 'kA', nombre: 'Ana V.', pagado: 5000),
        ficha('a2', '2027-01-01', EstadosEvento.reservaParcial, cliente: 'kA', nombre: 'Ana Vera', total: 5000),
        ficha('b1', '2027-01-02', EstadosEvento.reservaParcial, cliente: 'kB', nombre: 'beto'),
      ]);
      // Empate a 10 000 centavos: se ordena por nombre sin distinguir mayúsculas.
      expect([for (final s in saldos) s.saldoCentavos], [10000, 10000]);
      expect([for (final s in saldos) s.clienteNombre], ['Ana Vera', 'beto']);
    });
  });
}
