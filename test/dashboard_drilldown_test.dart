// Drill-down del Dashboard (DERCAS v2.18): "Cotizaciones pendientes" y "Por
// cobrar (reservas)" abren una hoja con el detalle, incluidas las de meses
// anteriores, y desde ahí se llega a la cotización o a la ficha del cliente.
import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:eventaflex/core/tema/tema_app.dart';
import 'package:eventaflex/core/utilidades/fechas.dart';
import 'package:eventaflex/datos/modelos/cliente.dart';
import 'package:eventaflex/datos/modelos/evento.dart';
import 'package:eventaflex/datos/modelos/item_inventario.dart';
import 'package:eventaflex/datos/repositorios/catalogo_repositorio.dart';
import 'package:eventaflex/datos/repositorios/clientes_repositorio.dart';
import 'package:eventaflex/datos/repositorios/eventos_repositorio.dart';
import 'package:eventaflex/datos/repositorios/gastos_repositorio.dart';
import 'package:eventaflex/datos/repositorios/perfil_repositorio.dart';
import 'package:eventaflex/datos/repositorios/recordatorios_repositorio.dart';
import 'package:eventaflex/datos/servicios/notificaciones_servicio.dart';
import 'package:eventaflex/funciones/clientes_finanzas/pantallas/pantalla_cliente.dart';
import 'package:eventaflex/funciones/cotizador/pantallas/pantalla_cotizador.dart';
import 'package:eventaflex/funciones/cotizador/proforma_pdf.dart';
import 'package:eventaflex/funciones/dashboard/pantallas/pantalla_principal.dart';
import 'package:eventaflex/logica/cotizacion.dart';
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

const torta = ItemInventario(
  id: 'torta', nombre: 'Torta de chocolate', categoria: 'Tortas',
  precioCentavos: 2500, control: 'produccion',
);

Future<void> pulsar(WidgetTester tester, Finder f) async {
  await tester.pumpAndSettle();
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

void main() {
  final hoy = Fechas.ahora();
  // Un mes anterior (como diciembre visto en enero) y una fecha futura.
  final mesPasado = Fechas.sumarDias(hoy, -40);
  final futuro = Fechas.sumarDias(hoy, 10);
  const linea = LineaCotizacion(
      inventarioId: 'torta', nombre: 'Torta', precioUnitarioCentavos: 2500, control: 'produccion');

  Evento evento(String id, String fecha, String estado, {String cliente = 'k1', String nombre = 'Ana Vera', int pagado = 0}) =>
      Evento(
        id: id, clienteId: cliente, clienteNombre: nombre, fecha: Timestamp.now(), fechaClave: fecha,
        estado: estado, totalCentavos: 2500, totalPagadoCentavos: pagado, items: const [linea],
      );

  late ClientesFalso clientes;
  late EventosFalso eventos;

  Widget marco() => ProviderScope(
        overrides: [
          proveedorPerfilRepositorio.overrideWithValue(PerfilFalso(negocio: negocioPrueba())),
          proveedorCatalogoRepositorio.overrideWithValue(CatalogoFalso([torta])),
          proveedorClientesRepositorio.overrideWithValue(clientes),
          proveedorEventosRepositorio.overrideWithValue(eventos),
          proveedorGastosRepositorio.overrideWithValue(GastosFalso()),
          proveedorRecordatoriosRepositorio.overrideWithValue(RecordatoriosFalso()),
          proveedorServicioNotificaciones.overrideWithValue(NotificacionesFalsas()),
          proveedorSalidaPdf.overrideWithValue(SalidaPdfFalsa()),
        ],
        child: MaterialApp(theme: TemaEventa.claro, home: const PantallaPrincipal()),
      );

  Finder cotizadorDe(String id) =>
      find.byWidgetPredicate((w) => w is PantallaCotizador && w.evento?.id == id);

  Future<void> abrirMetrica(WidgetTester tester, String clave) async {
    await tester.pumpWidget(marco());
    await tester.pumpAndSettle();
    final f = find.byKey(ValueKey('ir-$clave'));
    await tester.dragUntilVisible(f, find.byType(ListView).first, const Offset(0, -200));
    await pulsar(tester, f);
  }

  setUp(() {
    clientes = ClientesFalso([
      const Cliente(id: 'k1', nombre: 'Ana Vera', whatsapp: '+593991111111'),
      const Cliente(id: 'k2', nombre: 'Beto Loor', whatsapp: '+593992222222'),
    ]);
    eventos = EventosFalso([
      evento('p-viejo', mesPasado, EstadosEvento.borrador),
      evento('p-nuevo', futuro, EstadosEvento.enviado, cliente: 'k2', nombre: 'Beto Loor'),
      evento('r1', mesPasado, EstadosEvento.reservaParcial, pagado: 1000),
      evento('r2', futuro, EstadosEvento.reservaParcial, pagado: 500),
      evento('c1', futuro, EstadosEvento.confirmado, cliente: 'k2', nombre: 'Beto Loor', pagado: 2500),
    ], clientes);
  });

  testWidgets('pendientes: lista también los de meses anteriores y abre la cotización', (tester) async {
    await abrirMetrica(tester, 'metrica-pendientes');
    expect(find.byKey(const ValueKey('hoja-pendientes')), findsOneWidget);
    expect(find.byKey(const ValueKey('pendiente-p-viejo')), findsOneWidget);
    expect(find.byKey(const ValueKey('pendiente-p-nuevo')), findsOneWidget);
    expect(find.byKey(ValueKey('mes-${mesPasado.substring(0, 7)}')), findsOneWidget);
    // Las reservas y confirmados no son cotizaciones pendientes.
    expect(find.byKey(const ValueKey('pendiente-r1')), findsNothing);
    expect(find.byKey(const ValueKey('pendiente-c1')), findsNothing);
    // Solo la de fecha pasada lleva el aviso.
    expect(find.textContaining('La fecha ya pasó'), findsOneWidget);

    await pulsar(tester, find.byKey(const ValueKey('pendiente-p-viejo')));
    expect(find.byKey(const ValueKey('hoja-pendientes')), findsNothing);
    expect(cotizadorDe('p-viejo'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('por cobrar: agrupa por cliente y abre la cotización del evento', (tester) async {
    await abrirMetrica(tester, 'metrica-por-cobrar');
    expect(find.byKey(const ValueKey('hoja-por-cobrar')), findsOneWidget);
    expect(find.byKey(const ValueKey('saldo-cliente-k1')), findsOneWidget);
    // Beto solo tiene un Confirmado pagado: no aparece.
    expect(find.byKey(const ValueKey('saldo-cliente-k2')), findsNothing);
    // Saldo total de Ana: (25,00 − 10,00) + (25,00 − 5,00) = 35,00.
    expect(find.descendant(of: find.byKey(const ValueKey('saldo-cliente-k1')), matching: find.text('\$35,00')), findsOneWidget);
    expect(find.byKey(const ValueKey('saldo-evento-r1')), findsOneWidget);
    expect(find.byKey(const ValueKey('saldo-evento-r2')), findsOneWidget);

    await pulsar(tester, find.byKey(const ValueKey('saldo-evento-r1')));
    expect(cotizadorDe('r1'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('por cobrar: el cliente abre su ficha', (tester) async {
    await abrirMetrica(tester, 'metrica-por-cobrar');
    await pulsar(tester, find.byKey(const ValueKey('saldo-cliente-k1')));
    expect(find.byKey(const ValueKey('hoja-por-cobrar')), findsNothing);
    expect(find.byWidgetPredicate((w) => w is PantallaCliente && w.cliente?.id == 'k1'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('en 0 explican en vez de abrir la hoja', (tester) async {
    eventos = EventosFalso([evento('c1', futuro, EstadosEvento.confirmado, pagado: 2500)], clientes);
    await abrirMetrica(tester, 'metrica-por-cobrar');
    expect(find.byKey(const ValueKey('hoja-por-cobrar')), findsNothing);
    expect(find.text('No tienes saldos por cobrar en tus reservas.'), findsOneWidget);
  });
}
