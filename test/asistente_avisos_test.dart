import 'package:eventaflex/logica/asistente/asistente.dart';
import 'package:eventaflex/logica/cotizacion.dart';
import 'package:flutter_test/flutter_test.dart';

import 'asistente_test.dart' show ahora, hoy;

/// Saludo por rubro y avisos proactivos del asistente (F13, 19.6, v2.23).
/// Hoy es sábado 5 de diciembre de 2026.
const _mesa = LineaCotizacion(inventarioId: 'mesa', nombre: 'Mesa redonda', precioUnitarioCentavos: 1500, control: 'stock');
const _silla = LineaCotizacion(inventarioId: 'silla', nombre: 'Silla Tiffany', precioUnitarioCentavos: 300, control: 'stock');
const _torta = LineaCotizacion(inventarioId: 'torta', nombre: 'Torta', precioUnitarioCentavos: 5000, control: 'produccion');

EventoVoz _ev(String id, String fecha, String estado, List<LineaCotizacion> lineas) => EventoVoz(
      id: id, clienteId: id, clienteNombre: 'Cliente $id', fechaClave: fecha, estado: estado,
      totalCentavos: 1000, lineas: lineas,
    );

ContextoVoz _ctx(List<EventoVoz> eventos, {int limite = 0, String rubro = ''}) => ContextoVoz(
      hoy: hoy,
      ahora: ahora,
      eventos: eventos,
      limiteProduccion: limite,
      rubro: rubro,
      inventario: const [
        ArticuloVoz(id: 'mesa', nombre: 'mesas', control: 'stock', stockTotal: 20),
        ArticuloVoz(id: 'silla', nombre: 'sillas', control: 'stock', stockTotal: 100),
        ArticuloVoz(id: 'torta', nombre: 'Torta', control: 'produccion'),
      ],
    );

void main() {
  group('Avisos proactivos', () {
    test('sin reservas no hay avisos', () {
      expect(AvisosVoz.proactivos(_ctx(const [])), isEmpty);
    });

    test('stock agotado y bajo (20 % o menos) solo con eventos que bloquean', () {
      final avisos = AvisosVoz.proactivos(_ctx([
        _ev('a', '2026-12-05', EstadosEvento.confirmado, [_mesa.con(cantidad: 20)]),
        _ev('b', '2026-12-06', EstadosEvento.reservaParcial, [_silla.con(cantidad: 85)]),
        // Borrador y lejano: no cuentan (RN-02 y solo 7 días).
        _ev('c', '2026-12-07', EstadosEvento.borrador, [_mesa.con(cantidad: 20)]),
        _ev('d', '2026-12-20', EstadosEvento.confirmado, [_mesa.con(cantidad: 20)]),
      ]));
      expect(avisos, [
        'Hoy no te quedan mesas libres (todo reservado).',
        'Mañana solo te quedan 15 de 100 sillas.',
      ]);
    });

    test('tope de producción alcanzado o superado', () {
      final avisos = AvisosVoz.proactivos(_ctx([
        _ev('a', '2026-12-05', EstadosEvento.confirmado, [_torta.con(cantidad: 1)]),
        _ev('b', '2026-12-05', EstadosEvento.confirmado, [_torta.con(cantidad: 1)]),
        _ev('c', '2026-12-08', EstadosEvento.confirmado, [_torta.con(cantidad: 1)]),
        _ev('d', '2026-12-08', EstadosEvento.confirmado, [_torta.con(cantidad: 1)]),
        _ev('e', '2026-12-08', EstadosEvento.reservaParcial, [_torta.con(cantidad: 1)]),
      ], limite: 2));
      expect(avisos, [
        'Hoy ya llegaste a tu tope de 2 pedidos.',
        'El 08/12/2026 tienes 3 pedidos y tu tope es 2: revisa si alcanzas con todos.',
      ]);
    });

    test('como mucho 4 avisos', () {
      final eventos = [
        for (var d = 5; d <= 11; d++)
          _ev('$d', '2026-12-${d.toString().padLeft(2, '0')}', EstadosEvento.confirmado, [_mesa.con(cantidad: 20)]),
      ];
      expect(AvisosVoz.proactivos(_ctx(eventos)), hasLength(AvisosVoz.maximo));
    });
  });

  group('Saludo', () {
    test('cambia según el rubro', () {
      expect(AvisosVoz.saludo('Repostería y Postres'), contains('tortas'));
      expect(AvisosVoz.saludo('Catering y Banquetes'), contains('menús por persona'));
      expect(AvisosVoz.saludo('Eventos y Alquiler de Mobiliario'), contains('mesas y sillas'));
      expect(AvisosVoz.saludo('Decoración'), contains('decoraciones'));
      expect(AvisosVoz.saludo('Fotografía'), startsWith('¡Hola!'));
    });

    test('"hola" incluye los avisos como líneas', () {
      final asistente = Asistente(() => _ctx([
            _ev('a', '2026-12-05', EstadosEvento.confirmado, [_mesa.con(cantidad: 20)]),
          ], rubro: 'Eventos y Alquiler de Mobiliario'));
      final r = asistente.procesar('hola') as RespuestaInfo;
      expect(r.texto, contains('Antes, ten en cuenta esto:'));
      expect(r.lineas, ['Hoy no te quedan mesas libres (todo reservado).']);
    });
  });
}
