import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:eventaflex/core/utilidades/fechas.dart';
import 'package:eventaflex/datos/modelos/cliente.dart';
import 'package:eventaflex/datos/modelos/evento.dart';
import 'package:eventaflex/funciones/cotizador/proforma_pdf.dart';
import 'package:eventaflex/logica/cotizacion.dart';
import 'package:flutter_test/flutter_test.dart';

import 'apoyo/perfil_falso.dart';

LineaCotizacion linea(
  String id, {
  int precio = 1000,
  int cantidad = 1,
  int duracion = 1,
  String regla = 'unidad',
  String control = 'ninguno',
  List<Map<String, dynamic>> volumen = const [],
}) => LineaCotizacion(
  inventarioId: id,
  nombre: 'Ítem $id',
  precioUnitarioCentavos: precio,
  cantidad: cantidad,
  duracion: duracion,
  reglaCobro: regla,
  control: control,
  descuentosVolumen: volumen,
);

void main() {
  group('Cálculo de la cotización (DERCAS 13)', () {
    test('unidad, hora y descuento por volumen al centavo', () {
      expect(linea('a', precio: 2550, cantidad: 3).subtotalCentavos, 7650);
      expect(linea('b', precio: 1500, cantidad: 2, duracion: 3, regla: 'hora').subtotalCentavos, 9000);
      // Paquete no multiplica horas.
      expect(linea('c', precio: 1500, cantidad: 2, duracion: 3, regla: 'paquete').subtotalCentavos, 3000);
      final vol = [
        {'desdeCantidad': 10, 'porcentaje': 5},
        {'desdeCantidad': 50, 'porcentaje': 12.5},
      ];
      expect(linea('d', precio: 199, cantidad: 9, volumen: vol).subtotalCentavos, 1791);
      // 199 × 10 = 1990 − 5 % = 1890,5 → 1891 (mitad hacia arriba).
      expect(linea('d', precio: 199, cantidad: 10, volumen: vol).subtotalCentavos, 1891);
      // 199 × 50 = 9950 − 12,5 % = 8706,25 → 8706.
      expect(linea('d', precio: 199, cantidad: 50, volumen: vol).subtotalCentavos, 8706);
    });

    test('descuento general sobre la suma y nunca total negativo', () {
      final lineas = [linea('a', precio: 2550, cantidad: 2), linea('b', precio: 999)];
      final t = Totales.de(lineas, 1000);
      expect(t.subtotal, 6099);
      expect(t.total, 5099);
      expect(Totales.de(lineas, 999999).total, 0);
      expect(Totales.de(const [], 0).total, 0);
    });
  });

  group('Estados (DERCAS 15) y CRM (DERCAS 10)', () {
    test('transiciones automáticas por pagos', () {
      String por(String a, int pagado) =>
          EstadosEvento.porPagos(actual: a, totalCentavos: 10000, pagadoCentavos: pagado);
      expect(por('borrador', 0), 'borrador');
      expect(por('enviado', 0), 'enviado');
      expect(por('enviado', 3000), 'reservaParcial');
      expect(por('reservaParcial', 10000), 'confirmado');
      expect(por('borrador', 12000), 'confirmado');
      expect(por('cancelado', 10000), 'cancelado');
      expect(por('finalizado', 0), 'finalizado');
    });

    test('ajuste de totalEventos del cliente', () {
      expect(EstadosEvento.deltaCliente('reservaParcial', 'confirmado'), 1);
      expect(EstadosEvento.deltaCliente('confirmado', 'finalizado'), 0);
      expect(EstadosEvento.deltaCliente('confirmado', 'cancelado'), -1);
      expect(EstadosEvento.deltaCliente('enviado', 'cancelado'), 0);
    });
  });

  group('Capacidad (DERCAS 14)', () {
    final ocupados = [
      OcupacionEvento(id: '1', fechaClave: '2027-03-15', estado: 'confirmado',
          lineas: [linea('torta', control: 'produccion'), linea('silla', cantidad: 80, control: 'stock')]),
      OcupacionEvento(id: '2', fechaClave: '2027-03-15', estado: 'reservaParcial',
          lineas: [linea('torta', control: 'produccion')]),
      // Borrador y Cancelado no cuentan (RN-02).
      OcupacionEvento(id: '3', fechaClave: '2027-03-15', estado: 'borrador',
          lineas: [linea('torta', control: 'produccion'), linea('silla', cantidad: 100, control: 'stock')]),
      OcupacionEvento(id: '4', fechaClave: '2027-03-15', estado: 'cancelado',
          lineas: [linea('silla', cantidad: 100, control: 'stock')]),
    ];

    ResultadoCapacidad validar(List<LineaCotizacion> l, {int limite = 2, String? excluir}) =>
        Capacidad.validar(
          fechaClave: '2027-03-15',
          lineas: l,
          eventos: ocupados,
          stockTotales: {'silla': 100},
          limiteProduccionDiario: limite,
          excluirId: excluir,
        );

    test('límite de producción alcanzado bloquea; otro día o excluido no', () {
      expect(validar([linea('torta', control: 'produccion')]).superaProduccion, isTrue);
      expect(validar([linea('torta', control: 'produccion')], limite: 3).superaProduccion, isFalse);
      expect(validar([linea('torta', control: 'produccion')], excluir: '2').superaProduccion, isFalse);
      expect(validar([linea('torta', control: 'produccion')], limite: 0).superaProduccion, isFalse);
      // Un día en rojo por producción no impide alquilar sillas disponibles.
      expect(validar([linea('silla', cantidad: 20, control: 'stock')]).superaProduccion, isFalse);
    });

    test('stock disponible por fecha', () {
      expect(validar([linea('silla', cantidad: 20, control: 'stock')]).faltantesStock, isEmpty);
      expect(validar([linea('silla', cantidad: 21, control: 'stock')]).faltantesStock, {'Ítem silla': 20});
    });
  });

  test('métricas del Dashboard', () {
    final m = Metricas.calcular(const [
      ResumenEvento(fechaClave: '2027-03-02', estado: 'confirmado', totalCentavos: 5000, pagadoCentavos: 5000),
      ResumenEvento(fechaClave: '2027-03-20', estado: 'finalizado', totalCentavos: 2000, pagadoCentavos: 2000),
      ResumenEvento(fechaClave: '2027-02-20', estado: 'confirmado', totalCentavos: 9000, pagadoCentavos: 9000),
      ResumenEvento(fechaClave: '2027-03-25', estado: 'reservaParcial', totalCentavos: 8000, pagadoCentavos: 3000),
      ResumenEvento(fechaClave: '2027-03-26', estado: 'borrador', totalCentavos: 100, pagadoCentavos: 0),
      ResumenEvento(fechaClave: '2027-03-27', estado: 'enviado', totalCentavos: 100, pagadoCentavos: 0),
      ResumenEvento(fechaClave: '2027-03-28', estado: 'cancelado', totalCentavos: 100, pagadoCentavos: 50),
    ], '2027-03-10');
    expect(m.ingresosMes, 7000);
    expect(m.porCobrar, 5000);
    expect(m.pendientes, 2);
    expect(m.proximos, 1);
  });

  test('fechas: mediodía de Ecuador conserva el día elegido', () {
    expect(Fechas.fechaClave(Fechas.mediodiaEcuador(DateTime(2027, 3, 15))), '2027-03-15');
    expect(Fechas.larga('2027-03-15'), '15 de marzo de 2027');
    expect(Fechas.legible('2027-03-05'), '05/03/2027');
  });

  test('PDF de 2 páginas con tildes, sin logo (iniciales), en menos de 3 s', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final reloj = Stopwatch()..start();
    final bytes = await ProformaPdf.generar(
      negocio: negocioPrueba(),
      evento: Evento(
        id: 'abc123xyz',
        clienteId: 'c1',
        clienteNombre: 'María Ñúñez',
        fecha: Timestamp.fromDate(DateTime.utc(2027, 3, 15, 17)),
        fechaClave: '2027-03-15',
        items: [linea('a', precio: 2550, cantidad: 3), linea('b', precio: 1500, cantidad: 2, duracion: 3, regla: 'hora')],
        totalCentavos: 16650,
        totalPagadoCentavos: 5000,
        direccionReferencia: 'Av. Malecón y Olmedo',
      ),
      cliente: const Cliente(id: 'c1', nombre: 'María Ñúñez', whatsapp: '+593991111111', identificacion: '1312345678'),
    );
    reloj.stop();
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    expect(RegExp('/Type\\s*/Page[^s]').allMatches(String.fromCharCodes(bytes)).length, 2);
    expect(reloj.elapsedMilliseconds, lessThan(3000));
    // Un logo ilegible no rompe la proforma: se usan las iniciales.
    final conLogoMalo = await ProformaPdf.generar(
      negocio: negocioPrueba(),
      evento: Evento(id: 'x', clienteId: '', clienteNombre: 'Ana', fecha: Timestamp.now(), fechaClave: '2027-03-15'),
      logo: Uint8List.fromList([1, 2, 3, 4, 5, 6, 7, 8]),
    );
    expect(String.fromCharCodes(conLogoMalo.take(5)), '%PDF-');
  });
}
