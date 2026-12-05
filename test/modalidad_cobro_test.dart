import 'package:eventaflex/core/utilidades/fechas.dart';
import 'package:eventaflex/logica/cotizacion.dart';
import 'package:eventaflex/logica/modalidad_cobro.dart';
import 'package:eventaflex/logica/ocupacion_dia.dart';
import 'package:flutter_test/flutter_test.dart';

const carpa = 'carpa';

LineaCotizacion carpas(int cantidad, {int dias = 1}) => LineaCotizacion(
  inventarioId: carpa,
  nombre: 'Carpas',
  precioUnitarioCentavos: 1500,
  cantidad: cantidad,
  duracion: dias,
  reglaCobro: 'dia',
  control: 'stock',
);

OcupacionEvento alquiler(String id, String dia, int cantidad, int dias,
        {String estado = EstadosEvento.confirmado}) =>
    OcupacionEvento(id: id, fechaClave: dia, estado: estado, lineas: [
      carpas(cantidad, dias: dias),
    ]);

void main() {
  group('Rubro → perfil de cobro', () {
    test('consumo: repostería, catering y texto libre de bocaditos', () {
      for (final r in [
        'Repostería y Postres',
        'Catering y Banquetes',
        'Bocaditos Doña Ana',
        'Pastelería fina',
      ]) {
        expect(ModalidadCobro.perfilDe(r), PerfilCobro.consumo, reason: r);
      }
    });

    test('alquiler: mobiliario, decoración, sonido, carpas y vacío', () {
      for (final r in [
        'Eventos y Alquiler de Mobiliario',
        'Decoración',
        'Sonido e iluminación',
        'Carpas y locales',
        '',
      ]) {
        expect(ModalidadCobro.perfilDe(r), PerfilCobro.alquiler, reason: r);
      }
    });

    test('consumo no ofrece día ni hora; alquiler sí', () {
      expect(ModalidadCobro.opciones(PerfilCobro.consumo), ['unidad', 'paquete']);
      expect(ModalidadCobro.opciones(PerfilCobro.alquiler), ['unidad', 'dia', 'hora']);
      // La regla ya guardada se conserva aunque el rubro no la sugiera.
      expect(ModalidadCobro.opciones(PerfilCobro.consumo, actual: 'hora'),
          contains('hora'));
      expect(ModalidadCobro.etiqueta('unidad', PerfilCobro.alquiler), 'Por evento');
      expect(ModalidadCobro.etiqueta('unidad', PerfilCobro.consumo), 'Por unidad');
    });
  });

  group('Cobro directo (consumo)', () {
    test('50 bocaditos a 1,50: solo cantidad, la duración no cuenta', () {
      const l = LineaCotizacion(
        inventarioId: 'b',
        nombre: 'Bocadillos variados',
        precioUnitarioCentavos: 150,
        cantidad: 50,
        duracion: 7, // ignorada: la regla es unidad
      );
      expect(l.usaDuracion, isFalse);
      expect(l.subtotalCentavos, 7500);
      expect(ModalidadCobro.desglose(l), '50 Bocadillos variados');
      expect(l.aMapa()['duracion'], 1);
      expect(ModalidadCobro.sufijo('unidad'), ' c/u');
    });
  });

  group('Alquiler por días y horas', () {
    test('5 carpas × 2 días a 15,00 = 150,00', () {
      final l = carpas(5, dias: 2);
      expect(l.subtotalCentavos, 15000);
      expect(ModalidadCobro.desglose(l), '5 Carpas × 2 días');
      expect(l.aMapa()['duracion'], 2);
    });

    test('por hora con descuento por volumen al centavo', () {
      const l = LineaCotizacion(
        inventarioId: 's',
        nombre: 'Sonido',
        precioUnitarioCentavos: 2555,
        cantidad: 3,
        duracion: 4,
        reglaCobro: 'hora',
        descuentosVolumen: [
          {'desdeCantidad': 3, 'porcentaje': 12.5},
        ],
      );
      // 25,55 × 3 × 4 = 306,60; −12,5 % = 268,275 → 268,28.
      expect(l.subtotalCentavos, 26828);
      expect(ModalidadCobro.desglose(l), '3 Sonido × 4 horas');
    });

    test('lee eventos anteriores a v2.9 que guardaban horas', () {
      final viejo = LineaCotizacion.desdeMapa({
        'inventarioId': 's', 'nombre': 'Sonido', 'precioUnitarioCentavos': 1000,
        'cantidad': 1, 'horas': 3, 'reglaCobro': 'hora',
      });
      expect(viejo.duracion, 3);
      expect(viejo.subtotalCentavos, 3000);
      final unidad = LineaCotizacion.desdeMapa({
        'inventarioId': 'x', 'nombre': 'X', 'precioUnitarioCentavos': 100,
        'cantidad': 2, 'horas': 0, 'reglaCobro': 'unidad',
      });
      expect(unidad.duracion, 1);
    });
  });

  group('Ocupación multi-día (DERCAS v2.9, 14)', () {
    test('un alquiler por 3 días ocupa el stock 3 días seguidos', () {
      expect(carpas(1, dias: 3).diasOcupados('2026-12-30'),
          ['2026-12-30', '2026-12-31', '2027-01-01']);
      // Producción y servicios sin stock solo ocupan el día del evento.
      const torta = LineaCotizacion(
        inventarioId: 't', nombre: 'Torta', precioUnitarioCentavos: 1,
        control: 'produccion', reglaCobro: 'dia', duracion: 3);
      expect(torta.diasOcupados('2026-12-30'), ['2026-12-30']);
    });

    test('el calendario marca los días siguientes aunque no tengan eventos', () {
      final r = OcupacionDia.calcular(
        eventos: [alquiler('a', '2026-12-12', 10, 3)],
        stockTotales: {carpa: 10},
        limiteProduccionDiario: 0,
      );
      for (final d in ['2026-12-12', '2026-12-13', '2026-12-14']) {
        expect(r[d]!.nivel, NivelDia.rojo, reason: d);
      }
      expect(r['2026-12-13']!.eventosActivos, 0);
      expect(r.containsKey('2026-12-15'), isFalse);
    });

    test('un Borrador por días no reserva (RN-02)', () {
      final r = OcupacionDia.calcular(
        eventos: [alquiler('a', '2026-12-12', 10, 3, estado: EstadosEvento.borrador)],
        stockTotales: {carpa: 10},
        limiteProduccionDiario: 0,
      );
      expect(r.keys, ['2026-12-12']);
      expect(r['2026-12-12']!.nivel, NivelDia.verde);
    });

    test('el cotizador detecta el choque en un día intermedio', () {
      final existentes = [alquiler('a', '2026-12-13', 8, 1)];
      // 5 carpas del 12 al 14: el 13 solo quedan 2.
      final r = Capacidad.validar(
        fechaClave: '2026-12-12',
        lineas: [carpas(5, dias: 3)],
        eventos: existentes,
        stockTotales: {carpa: 10},
        limiteProduccionDiario: 0,
      );
      expect(r.faltantesStock, {'Carpas': 2});
      // Por un solo día (el 12) sí hay stock.
      expect(
        Capacidad.validar(
          fechaClave: '2026-12-12',
          lineas: [carpas(5)],
          eventos: existentes,
          stockTotales: {carpa: 10},
          limiteProduccionDiario: 0,
        ).faltantesStock,
        isEmpty,
      );
    });

    test('un alquiler anterior que sigue en curso bloquea el día nuevo', () {
      final r = Capacidad.validar(
        fechaClave: Fechas.sumarDias('2026-12-10', 2),
        lineas: [carpas(3)],
        eventos: [alquiler('a', '2026-12-10', 9, 3)],
        stockTotales: {carpa: 10},
        limiteProduccionDiario: 0,
      );
      expect(r.faltantesStock, {'Carpas': 1});
    });
  });
}
