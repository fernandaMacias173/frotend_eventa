import 'package:eventaflex/logica/cotizacion.dart';
import 'package:eventaflex/logica/ocupacion_dia.dart';
import 'package:flutter_test/flutter_test.dart';

OcupacionEvento ev(
  String id,
  String estado, {
  String dia = '2026-12-12',
  int sillas = 0,
  bool torta = false,
}) => OcupacionEvento(
  id: id,
  fechaClave: dia,
  estado: estado,
  lineas: [
    if (sillas > 0)
      LineaCotizacion(
        inventarioId: 'silla',
        nombre: 'Silla',
        precioUnitarioCentavos: 100,
        cantidad: sillas,
        control: 'stock',
      ),
    if (torta)
      const LineaCotizacion(
        inventarioId: 'torta',
        nombre: 'Torta',
        precioUnitarioCentavos: 2500,
        control: 'produccion',
      ),
  ],
);

Map<String, OcupacionDia> calcular(
  List<OcupacionEvento> eventos, {
  int limite = 0,
  int stock = 100,
  int umbral = 80,
}) => OcupacionDia.calcular(
  eventos: eventos,
  stockTotales: {'silla': stock},
  limiteProduccionDiario: limite,
  umbralAmarillo: umbral,
);

void main() {
  const reserva = EstadosEvento.reservaParcial;
  const confirmado = EstadosEvento.confirmado;

  test('Borrador y Enviada marcan el día pero no ocupan (RN-02)', () {
    final d = calcular([
      ev('a', EstadosEvento.borrador, sillas: 100),
      ev('b', EstadosEvento.enviado, torta: true),
    ], limite: 1)['2026-12-12']!;
    expect(d.eventosActivos, 2);
    expect(d.nivel, NivelDia.verde);
    expect(d.porcentaje, 0);
    expect(d.etiqueta, 'Disponible');
  });

  test('Cancelados no cuentan ni marcan el día', () {
    expect(calcular([ev('a', EstadosEvento.cancelado, sillas: 100)]), isEmpty);
  });

  test('stock: 79 % verde, 80 % amarillo, 100 % rojo', () {
    expect(calcular([ev('a', reserva, sillas: 79)]).values.single.nivel,
        NivelDia.verde);
    final amarillo = calcular([ev('a', reserva, sillas: 80)]).values.single;
    expect(amarillo.nivel, NivelDia.amarillo);
    expect(amarillo.etiqueta, 'Casi lleno');
    final rojo = calcular([
      ev('a', reserva, sillas: 60),
      ev('b', confirmado, sillas: 40),
    ]).values.single;
    expect(rojo.nivel, NivelDia.rojo);
    expect(rojo.porcentaje, 100);
    expect(rojo.conflicto, isFalse);
    expect(rojo.etiqueta, 'Lleno');
  });

  test('umbral amarillo configurable y sin redondeos engañosos', () {
    // 2 de 3 = 66,6 %: con umbral 67 sigue verde; con 66, amarillo.
    expect(calcular([ev('a', reserva, sillas: 2)], stock: 3, umbral: 67)
        .values.single.nivel, NivelDia.verde);
    expect(calcular([ev('a', reserva, sillas: 2)], stock: 3, umbral: 66)
        .values.single.nivel, NivelDia.amarillo);
  });

  test('producción: cada evento cuenta 1 y el día se llena', () {
    final d = calcular([
      ev('a', confirmado, torta: true),
      ev('b', reserva, torta: true),
      ev('c', EstadosEvento.borrador, torta: true),
    ], limite: 2).values.single;
    expect(d.pedidosProduccion, 2);
    expect(d.produccionLlena, isTrue);
    expect(d.nivel, NivelDia.rojo);
  });

  test('el nivel del día es el mayor entre sus límites', () {
    final d = calcular([
      ev('a', confirmado, torta: true, sillas: 10),
    ], limite: 1).values.single;
    expect(d.nivel, NivelDia.rojo);
    expect(d.porcentaje, 100);
  });

  test('capacidad superada se marca como conflicto (DERCAS 16)', () {
    final d = calcular([
      ev('a', confirmado, sillas: 70),
      ev('b', confirmado, sillas: 70),
    ]).values.single;
    expect(d.conflicto, isTrue);
    expect(d.nivel, NivelDia.rojo);
    expect(d.porcentaje, 140);
    expect(d.etiqueta, 'Conflicto');
  });

  test('días distintos se calculan por separado (fechaClave)', () {
    final r = calcular([
      ev('a', confirmado, sillas: 100, dia: '2026-12-12'),
      ev('b', confirmado, sillas: 10, dia: '2026-12-13'),
    ]);
    expect(r['2026-12-12']!.nivel, NivelDia.rojo);
    expect(r['2026-12-13']!.nivel, NivelDia.verde);
  });
}
