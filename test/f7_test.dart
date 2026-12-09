import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:eventaflex/core/tema/tema_app.dart';
import 'package:eventaflex/core/utilidades/fechas.dart';
import 'package:eventaflex/datos/modelos/cliente.dart';
import 'package:eventaflex/datos/modelos/evento.dart';
import 'package:eventaflex/datos/modelos/recordatorio.dart';
import 'package:eventaflex/datos/repositorios/catalogo_repositorio.dart';
import 'package:eventaflex/datos/repositorios/clientes_repositorio.dart';
import 'package:eventaflex/datos/repositorios/eventos_repositorio.dart';
import 'package:eventaflex/datos/repositorios/gastos_repositorio.dart';
import 'package:eventaflex/datos/repositorios/perfil_repositorio.dart';
import 'package:eventaflex/datos/repositorios/recordatorios_repositorio.dart';
import 'package:eventaflex/datos/servicios/notificaciones_servicio.dart';
import 'package:eventaflex/funciones/cotizador/proforma_pdf.dart';
import 'package:eventaflex/funciones/dashboard/pantallas/pantalla_principal.dart';
import 'package:eventaflex/logica/alertas.dart';
import 'package:eventaflex/logica/cotizacion.dart';
import 'package:eventaflex/logica/plan_notificaciones.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'apoyo/catalogo_falso.dart';
import 'apoyo/clientes_falso.dart';
import 'apoyo/eventos_falso.dart';
import 'apoyo/gastos_falso.dart';
import 'apoyo/perfil_falso.dart';
import 'apoyo/recordatorios_falso.dart';
import 'modulo4_test.dart' show pulsar;

const _hoy = '2026-12-05';

LineaCotizacion _linea(String id, String control, int cantidad, {String regla = 'unidad', int duracion = 1}) =>
    LineaCotizacion(
      inventarioId: id, nombre: id, cantidad: cantidad, duracion: duracion,
      precioUnitarioCentavos: 100, reglaCobro: regla, control: control,
    );

EventoAviso _ev(String id, String fecha, String estado, {int saldo = 0, List<LineaCotizacion> lineas = const []}) =>
    EventoAviso(
      ocupacion: OcupacionEvento(id: id, fechaClave: fecha, estado: estado, lineas: lineas),
      cliente: 'Cliente $id',
      saldoCentavos: saldo,
    );

TareaAviso _tarea(String id, DateTime cuando, {bool hecho = false, String evento = ''}) =>
    TareaAviso(id: id, titulo: 'Tarea $id', fechaHora: cuando, completado: hecho, eventoId: evento);

List<Alerta> _alertas(List<EventoAviso> eventos, {List<TareaAviso> tareas = const [], int limite = 0}) =>
    Alertas.calcular(
      eventos: eventos, recordatorios: tareas, stockTotales: const {'carpa': 10},
      nombres: const {'carpa': 'Carpa'}, limiteProduccionDiario: limite, hoy: _hoy,
    );

void main() {
  group('Alertas del Dashboard (DERCAS 9)', () {
    test('eventos en los próximos 3 días; Borrador, Cancelado y pasados no cuentan', () {
      final a = _alertas([
        _ev('hoy', '2026-12-05', EstadosEvento.confirmado),
        _ev('tres', '2026-12-08', EstadosEvento.reservaParcial),
        _ev('cuatro', '2026-12-09', EstadosEvento.confirmado),
        _ev('borrador', '2026-12-06', EstadosEvento.borrador),
        _ev('cancelado', '2026-12-06', EstadosEvento.cancelado),
        _ev('ayer', '2026-12-04', EstadosEvento.confirmado),
      ]).where((a) => a.tipo == TipoAlerta.eventoProximo).toList();
      expect(a.map((x) => x.eventoId), ['hoy', 'tres']);
      expect(a.first.titulo, 'Hoy: evento de Cliente hoy');
      expect(a.last.titulo, 'En 3 días: evento de Cliente tres');
    });

    test('un evento con saldo por cobrar no se repite como evento próximo', () {
      final a = _alertas([
        _ev('cobro', '2026-12-06', EstadosEvento.reservaParcial, saldo: 2000),
        _ev('pagado', '2026-12-06', EstadosEvento.confirmado),
      ]);
      expect(a.where((x) => x.eventoId == 'cobro').map((x) => x.tipo), [TipoAlerta.saldoPendiente]);
      expect(a.where((x) => x.eventoId == 'pagado').map((x) => x.tipo), [TipoAlerta.eventoProximo]);
    });

    test('saldo pendiente solo en Reserva parcial dentro de 7 días', () {
      final a = _alertas([
        _ev('siete', '2026-12-12', EstadosEvento.reservaParcial, saldo: 5050),
        _ev('ocho', '2026-12-13', EstadosEvento.reservaParcial, saldo: 5050),
        _ev('pagado', '2026-12-06', EstadosEvento.confirmado),
      ]).where((a) => a.tipo == TipoAlerta.saldoPendiente).toList();
      expect(a.single.eventoId, 'siete');
      expect(a.single.titulo, r'Cobrar saldo de Cliente siete: $50,50');
    });

    test('conflicto de stock (incluye alquiler por días) y de producción tras sincronizar', () {
      final a = _alertas([
        _ev('a', '2026-12-10', EstadosEvento.confirmado, lineas: [_linea('carpa', 'stock', 6, regla: 'dia', duracion: 2)]),
        _ev('b', '2026-12-11', EstadosEvento.reservaParcial, lineas: [_linea('carpa', 'stock', 5)]),
        _ev('t1', '2026-12-20', EstadosEvento.confirmado, lineas: [_linea('torta', 'produccion', 1)]),
        _ev('t2', '2026-12-20', EstadosEvento.confirmado, lineas: [_linea('torta', 'produccion', 1)]),
        _ev('t3', '2026-12-20', EstadosEvento.borrador, lineas: [_linea('torta', 'produccion', 1)]),
      ], limite: 1).where((a) => a.tipo == TipoAlerta.conflicto).toList();
      expect(a.map((x) => x.titulo), ['Conflicto de stock el 11/12/2026', 'Conflicto de producción el 20/12/2026']);
      expect(a.first.detalle, 'Carpa: reservaste 11 y solo tienes 10.');
      expect(a.last.detalle, 'Hay 2 pedidos y tu límite es 1 por día.');
    });

    test('recordatorios vencidos y de hoy; completados y futuros no alertan; orden por prioridad', () {
      final a = _alertas(
        [_ev('e', '2026-12-06', EstadosEvento.confirmado)],
        tareas: [
          _tarea('hoy', DateTime.utc(2026, 12, 5, 20)),
          _tarea('vencida', DateTime.utc(2026, 12, 3, 15)),
          _tarea('hecha', DateTime.utc(2026, 12, 1, 15), hecho: true),
          _tarea('futura', DateTime.utc(2026, 12, 9, 15)),
        ],
      );
      expect(a.map((x) => x.tipo), [TipoAlerta.recordatorioVencido, TipoAlerta.recordatorioHoy, TipoAlerta.eventoProximo]);
      expect(a.first.detalle, 'Vencido desde el 03/12/2026');
    });

    test('recordatorio a las 23:30 del 5 en Ecuador es "de hoy" (zona horaria)', () {
      final a = _alertas(const [], tareas: [_tarea('noche', Fechas.instanteEcuador(_hoy, 23, 30))]);
      expect(a.single.tipo, TipoAlerta.recordatorioHoy);
    });
  });

  group('Plan de notificaciones locales', () {
    final ahora = DateTime.utc(2026, 12, 5, 15); // 10:00 en Ecuador

    test('víspera a las 09:00, saldo 3 días antes y recordatorios futuros', () {
      final plan = PlanNotificaciones.calcular(
        ahora: ahora,
        eventos: [
          _ev('r', '2026-12-10', EstadosEvento.reservaParcial, saldo: 2000),
          _ev('mañana', '2026-12-06', EstadosEvento.confirmado),
          _ev('borrador', '2026-12-12', EstadosEvento.borrador),
        ],
        recordatorios: [
          _tarea('1', DateTime.utc(2026, 12, 5, 22), evento: 'r'),
          _tarea('pasado', DateTime.utc(2026, 12, 5, 14)),
          _tarea('hecho', DateTime.utc(2026, 12, 8, 14), hecho: true),
        ],
      );
      expect(plan.map((n) => (n.titulo, n.cuando)).toList(), [
        ('Tarea 1', DateTime.utc(2026, 12, 5, 22)),
        // "mañana" (6/12): su víspera 5/12 09:00 ya pasó → no se programa.
        ('Saldo pendiente de Cliente r', DateTime.utc(2026, 12, 7, 14)),
        ('Mañana: evento de Cliente r', DateTime.utc(2026, 12, 9, 14)),
      ]);
      expect(plan.first.cuerpo, 'Evento de Cliente r');
      expect(plan[1].cuerpo, r'Cobra $20,00 antes del evento del 10/12/2026.');
    });

    test('ids estables y distintos; máximo 50 avisos', () {
      expect(PlanNotificaciones.idDe('e:abc'), PlanNotificaciones.idDe('e:abc'));
      expect(PlanNotificaciones.idDe('e:abc'), isNot(PlanNotificaciones.idDe('s:abc')));
      expect(PlanNotificaciones.idDe('e:abc'), inInclusiveRange(0, 0x7fffffff));
      final muchos = PlanNotificaciones.calcular(
        ahora: ahora,
        eventos: const [],
        recordatorios: [for (var i = 0; i < 80; i++) _tarea('$i', ahora.add(Duration(hours: i + 1)))],
      );
      expect(muchos, hasLength(50));
      expect(muchos.last.titulo, 'Tarea 49');
    });

    test('validación del título del recordatorio', () {
      expect(ValidacionRecordatorio.titulo('  '), isNotNull);
      expect(ValidacionRecordatorio.titulo('x' * 101), isNotNull);
      expect(ValidacionRecordatorio.titulo('Comprar insumos'), isNull);
      expect(Recordatorio(id: 'a', titulo: 't', fechaHora: ahora).aMapa().containsKey('eventoId'), isFalse);
    });
  });

  group('Dashboard', () {
    final hoy = Fechas.fechaClave(Fechas.mediodiaEcuador(DateTime.now()));
    Evento evento(String id, String fecha, String estado, {int pagado = 0}) => Evento(
          id: id, clienteId: 'k1', clienteNombre: 'Ana Vera',
          fecha: Timestamp.fromDate(Fechas.instanteEcuador(fecha, 12, 0)), fechaClave: fecha,
          estado: estado, totalCentavos: 10000, totalPagadoCentavos: pagado,
        );

    late RecordatoriosFalso recordatorios;
    late NotificacionesFalsas notificaciones;

    Widget marco(List<Evento> eventos) => ProviderScope(
          overrides: [
            proveedorPerfilRepositorio.overrideWithValue(PerfilFalso(negocio: negocioPrueba())),
            proveedorCatalogoRepositorio.overrideWithValue(CatalogoFalso(const [])),
            proveedorClientesRepositorio.overrideWithValue(
                ClientesFalso([const Cliente(id: 'k1', nombre: 'Ana Vera', whatsapp: '+593991111111')])),
            proveedorEventosRepositorio.overrideWithValue(EventosFalso(eventos)),
            proveedorGastosRepositorio.overrideWithValue(GastosFalso()),
            proveedorRecordatoriosRepositorio.overrideWithValue(recordatorios),
            proveedorServicioNotificaciones.overrideWithValue(notificaciones),
            proveedorSalidaPdf.overrideWithValue(SalidaPdfFalsa()),
          ],
          child: MaterialApp(theme: TemaEventa.claro, home: const PantallaPrincipal()),
        );

    setUp(() {
      recordatorios = RecordatoriosFalso();
      notificaciones = NotificacionesFalsas();
    });

    testWidgets('muestra alertas automáticas y abre la ficha del evento', (tester) async {
      await tester.pumpWidget(marco([evento('e1', Fechas.sumarDias(hoy, 2), EstadosEvento.reservaParcial, pagado: 4000)]));
      await tester.pumpAndSettle();
      expect(find.text(r'Cobrar saldo de Ana Vera: $60,00'), findsOneWidget);
      // El cobro ya abre el evento: no se repite como "En 2 días: evento de…".
      expect(find.text('En 2 días: evento de Ana Vera'), findsNothing);
      await pulsar(tester, find.text(r'Cobrar saldo de Ana Vera: $60,00'));
      expect(find.byKey(const ValueKey('accion-recordatorio')), findsOneWidget);
    });

    testWidgets('sin alertas muestra "Todo en orden" y programa el plan', (tester) async {
      await tester.pumpWidget(marco([evento('lejos', Fechas.sumarDias(hoy, 20), EstadosEvento.confirmado, pagado: 10000)]));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('sin-alertas')), findsOneWidget);
      expect(notificaciones.ultimo.map((n) => n.titulo), ['Mañana: evento de Ana Vera']);
      expect(find.byKey(const ValueKey('activar-notificaciones')), findsNothing);
    });

    testWidgets('crea un recordatorio con sugerencia, lo programa y lo completa', (tester) async {
      await tester.pumpWidget(marco(const []));
      await tester.pumpAndSettle();
      await pulsar(tester, find.byKey(const ValueKey('nuevo-recordatorio')));
      await pulsar(tester, find.byKey(const ValueKey('recordatorio-guardar')));
      expect(find.text('Escribe qué tienes que recordar.'), findsOneWidget);
      await pulsar(tester, find.byKey(const ValueKey('sugerencia-0')));
      await pulsar(tester, find.byKey(const ValueKey('recordatorio-guardar')));

      final r = recordatorios.recordatorios.single;
      expect(r.titulo, 'Comprar insumos');
      // Mañana a las 09:00 de Ecuador.
      expect(r.fechaHora, Fechas.instanteEcuador(Fechas.sumarDias(Fechas.ahora(), 1), 9, 0));
      expect(find.text('Recordatorio guardado.'), findsOneWidget);
      expect(notificaciones.ultimo.single.titulo, 'Comprar insumos');

      await pulsar(tester, find.descendant(of: find.byKey(const ValueKey('recordatorio-r0')), matching: find.byType(Checkbox)));
      expect(recordatorios.recordatorios.single.completado, isTrue);
      expect(find.byKey(const ValueKey('recordatorio-r0')), findsNothing);
      expect(notificaciones.ultimo, isEmpty);
    });

    testWidgets('el permiso se pide solo al tocar "Activar"', (tester) async {
      notificaciones.permitido = false;
      await tester.pumpWidget(marco(const []));
      await tester.pumpAndSettle();
      expect(notificaciones.pedidos, 0);
      await pulsar(tester, find.descendant(of: find.byKey(const ValueKey('activar-notificaciones')), matching: find.text('Activar')));
      expect(notificaciones.pedidos, 1);
      expect(find.byKey(const ValueKey('activar-notificaciones')), findsNothing);
    });

    testWidgets('desde la ficha: recordatorio ligado al evento, por defecto la víspera', (tester) async {
      final fecha = Fechas.sumarDias(hoy, 10);
      await tester.pumpWidget(marco([evento('e1', fecha, EstadosEvento.confirmado, pagado: 10000)]));
      await tester.pumpAndSettle();
      await pulsar(tester, find.byKey(const ValueKey('destino-1')));
      // La agenda abre en hoy; el evento está en otro día: se abre desde el Dashboard.
      await pulsar(tester, find.byKey(const ValueKey('destino-0')));
      await recordatorios.crear(Recordatorio(id: 'x', titulo: 'Confirmar diseño', fechaHora: Fechas.instanteEcuador(hoy, 8, 0), eventoId: 'e1'));
      await tester.pumpAndSettle();
      await pulsar(tester, find.byKey(const ValueKey('alerta-0')));
      await pulsar(tester, find.byKey(const ValueKey('accion-recordatorio')));
      await tester.enterText(find.byKey(const ValueKey('recordatorio-titulo')), 'Comprar fondant');
      await pulsar(tester, find.byKey(const ValueKey('recordatorio-guardar')));
      final nuevo = recordatorios.recordatorios.last;
      expect((nuevo.titulo, nuevo.eventoId), ('Comprar fondant', 'e1'));
      expect(Fechas.fechaClave(nuevo.fechaHora), Fechas.sumarDias(fecha, -1));
    });
  });
}
