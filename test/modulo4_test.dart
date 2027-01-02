import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:eventaflex/core/tema/tema_app.dart';
import 'package:eventaflex/core/utilidades/dinero.dart';
import 'package:eventaflex/core/utilidades/fechas.dart';
import 'package:eventaflex/datos/modelos/cliente.dart';
import 'package:eventaflex/datos/modelos/evento.dart';
import 'package:eventaflex/datos/modelos/item_inventario.dart';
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

Future<void> pulsar(WidgetTester tester, Finder f) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

const torta = ItemInventario(
  id: 'torta', nombre: 'Torta de chocolate', categoria: 'Tortas',
  precioCentavos: 2500, control: 'produccion',
);
const sillas = ItemInventario(
  id: 'silla', nombre: 'Silla Tiffany', categoria: 'Tortas', precioCentavos: 150,
  control: 'stock', stockTotal: 100,
  descuentosVolumen: [{'desdeCantidad': 2, 'porcentaje': 10}],
);

const carpaDia = ItemInventario(
  id: 'carpa', nombre: 'Carpa', categoria: 'Tortas', precioCentavos: 1500,
  reglaCobro: 'dia', control: 'stock', stockTotal: 10,
);

/// fechaClave que produce "OK" en el selector de fecha (hoy).
String get hoyElegido => Fechas.fechaClave(Fechas.mediodiaEcuador(DateTime.now()));

void main() {
  late ClientesFalso clientes;
  late EventosFalso eventos;
  late SalidaPdfFalsa salida;

  Widget marco() => ProviderScope(
    overrides: [
      proveedorPerfilRepositorio.overrideWithValue(PerfilFalso(negocio: negocioPrueba())),
      proveedorCatalogoRepositorio.overrideWithValue(CatalogoFalso([torta, sillas, carpaDia])),
      proveedorClientesRepositorio.overrideWithValue(clientes),
      proveedorEventosRepositorio.overrideWithValue(eventos),
      proveedorGastosRepositorio.overrideWithValue(GastosFalso()),
      proveedorRecordatoriosRepositorio.overrideWithValue(RecordatoriosFalso()),
      proveedorServicioNotificaciones.overrideWithValue(NotificacionesFalsas()),
      proveedorSalidaPdf.overrideWithValue(salida),
    ],
    child: MaterialApp(theme: TemaEventa.claro, home: const PantallaPrincipal()),
  );

  setUp(() {
    clientes = ClientesFalso([const Cliente(id: 'k1', nombre: 'Ana Vera', whatsapp: '+593991111111')]);
    salida = SalidaPdfFalsa();
  });

  testWidgets('métricas del Dashboard: navegan o avisan si están en 0 (v2.18)', (tester) async {
    eventos = EventosFalso(null, clientes);
    await tester.pumpWidget(marco());
    await tester.pumpAndSettle();
    await tester.dragUntilVisible(find.byKey(const ValueKey('ir-metrica-pendientes')), find.byType(ListView).first, const Offset(0, -200));
    await pulsar(tester, find.byKey(const ValueKey('ir-metrica-pendientes')));
    expect(find.text('No tienes cotizaciones pendientes. Crea una en el Cotizador.'), findsOneWidget);
    expect(find.byKey(const ValueKey('modulo-0')), findsOneWidget);
    await pulsar(tester, find.byKey(const ValueKey('ir-metrica-clientes')));
    expect(find.byKey(const ValueKey('modulo-4')), findsOneWidget);
  });

  testWidgets('cotizar → PDF → enviada → saldo confirma y el cliente sube a Recurrente', (tester) async {
    eventos = EventosFalso(null, clientes);
    await tester.pumpWidget(marco());
    await tester.pumpAndSettle();
    await pulsar(tester, find.byKey(const ValueKey('destino-2')));

    await pulsar(tester, find.byKey(const ValueKey('guardar-cotizacion')));
    // En el formulario y en el SnackBar.
    expect(find.text('Elige el cliente.'), findsNWidgets(2));

    await pulsar(tester, find.byKey(const ValueKey('elegir-cliente')));
    await pulsar(tester, find.byKey(const ValueKey('elegir-k1')));
    expect(find.text('Cotización para: Ana Vera'), findsOneWidget);
    await pulsar(tester, find.byKey(const ValueKey('elegir-fecha')));
    await pulsar(tester, find.text('OK'));
    await pulsar(tester, find.byKey(const ValueKey('agregar-torta')));
    await pulsar(tester, find.byKey(const ValueKey('agregar-silla')));
    await pulsar(tester, find.byKey(const ValueKey('mas-silla')));
    // 2500 + (150 × 2 − 10 %) = 2500 + 270.
    expect(tester.widget<Text>(find.byKey(const ValueKey('cotizacion-total'))).data, Dinero.formatear(2770));
    await tester.enterText(find.byKey(const ValueKey('cotizacion-descuento')), '0,70');
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(find.byKey(const ValueKey('cotizacion-total'))).data, '\$27,00');

    await pulsar(tester, find.byKey(const ValueKey('guardar-cotizacion')));
    final e = eventos.eventos.single;
    expect(e.estado, EstadosEvento.borrador);
    expect(e.totalCentavos, 2700);
    expect(e.fechaClave, hoyElegido);
    expect(e.items.map((l) => l.subtotalCentavos), [2500, 270]);

    // Ver PDF abre la vista previa con el selector de idioma (DERCAS 19.8).
    await pulsar(tester, find.byKey(const ValueKey('ver-pdf')));
    expect(find.byKey(const ValueKey('idioma-documento')), findsOneWidget);
    await pulsar(tester, find.byKey(const ValueKey('compartir-desde-vista')));
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(salida.generados.single.$1, contains('proforma_Ana_Vera'));
    expect(String.fromCharCodes(salida.generados.single.$2.take(5)), '%PDF-');
    await pulsar(tester, find.byKey(const ValueKey('marcar-enviada')));
    expect(eventos.eventos.single.estado, EstadosEvento.enviado);

    await pulsar(tester, find.byKey(const ValueKey('destino-1')));
    await pulsar(tester, find.byKey(const ValueKey('evento-e0')));
    await pulsar(tester, find.byKey(const ValueKey('accion-abono')));
    await tester.enterText(find.byKey(const ValueKey('monto-abono')), '10');
    await pulsar(tester, find.byKey(const ValueKey('confirmar-abono')));
    expect(eventos.eventos.single.estado, EstadosEvento.reservaParcial);
    expect(clientes.clientes.single.totalEventos, 0);

    await pulsar(tester, find.byKey(const ValueKey('evento-e0')));
    await pulsar(tester, find.byKey(const ValueKey('accion-saldo')));
    // Saldo completo: pregunta Efectivo o Transferencia (v2.23).
    await pulsar(tester, find.text('Transferencia'));
    await pulsar(tester, find.byKey(const ValueKey('confirmar-metodo-pago')));
    expect(eventos.eventos.single.estado, EstadosEvento.confirmado);
    expect([for (final p in eventos.eventos.single.pagos) p.metodoPago], ['efectivo', 'transferencia']);
    expect(eventos.eventos.single.totalPagadoCentavos, 2700);
    expect(eventos.eventos.single.pagos, hasLength(2));
    expect(clientes.clientes.single.totalEventos, 1);
    expect(clientes.clientes.single.categoria, 'recurrente');

    await pulsar(tester, find.byKey(const ValueKey('destino-0')));
    expect(tester.widget<Text>(find.byKey(const ValueKey('finanzas-cobrado'), skipOffstage: false)).data, '\$27,00');
    await tester.dragUntilVisible(find.byKey(const ValueKey('metrica-clientes')), find.byType(ListView).first, const Offset(0, -200));
    expect(tester.widget<Text>(find.byKey(const ValueKey('metrica-clientes'))).data, '1 · 0');
    await tester.dragUntilVisible(find.text('Ana Vera'), find.byType(ListView).first, const Offset(0, -200));
    expect(find.text('Ana Vera'), findsOneWidget); // próximo evento

    await pulsar(tester, find.byKey(const ValueKey('destino-4')));
    expect(find.text('Recurrente'), findsWidgets);
  });

  testWidgets('límite diario de producción: alerta y no guarda', (tester) async {
    eventos = EventosFalso([
      for (var i = 0; i < 3; i++)
        Evento(
          id: 'p$i', clienteId: 'k1', clienteNombre: 'Ana Vera',
          fecha: Timestamp.now(), fechaClave: hoyElegido, estado: EstadosEvento.confirmado,
          items: [const LineaCotizacion(inventarioId: 'torta', nombre: 'Torta', precioUnitarioCentavos: 1, control: 'produccion')],
        ),
    ]);
    await tester.pumpWidget(marco());
    await tester.pumpAndSettle();
    await pulsar(tester, find.byKey(const ValueKey('destino-2')));
    await pulsar(tester, find.byKey(const ValueKey('elegir-cliente')));
    await pulsar(tester, find.byKey(const ValueKey('elegir-k1')));
    await pulsar(tester, find.byKey(const ValueKey('elegir-fecha')));
    await pulsar(tester, find.text('OK'));
    await pulsar(tester, find.byKey(const ValueKey('agregar-torta')));
    expect(find.byKey(const ValueKey('alerta-capacidad')), findsOneWidget);
    expect(find.textContaining('ya hay 3 de 3 pedidos'), findsWidgets);
    await pulsar(tester, find.byKey(const ValueKey('guardar-cotizacion')));
    expect(eventos.eventos, hasLength(3));
    // Esperar a que se cierre el SnackBar del aviso antes de seguir.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // Las sillas sí se pueden cotizar ese día (bloqueo por ítem, DERCAS 14).
    await pulsar(tester, find.byKey(const ValueKey('menos-torta')));
    await pulsar(tester, find.byKey(const ValueKey('agregar-silla')));
    expect(find.byKey(const ValueKey('alerta-capacidad')), findsNothing);
    await pulsar(tester, find.byKey(const ValueKey('guardar-cotizacion')));
    expect(eventos.eventos, hasLength(4));

    // Agenda: el día muestra la producción llena con texto.
    await pulsar(tester, find.byKey(const ValueKey('destino-1')));
    expect(find.text('Producción 3/3 · Lleno'), findsOneWidget);
  });

  testWidgets('calendario: semáforo con texto, filtra por día y agenda ese día', (tester) async {
    // Pantalla alta: a fin de mes el otro día cae en la última fila del
    // calendario, que con 800x600 queda bajo la barra inferior y no recibe el toque.
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final hoy = DateTime.parse(hoyElegido);
    // Otro día del mismo mes para que su celda esté en la vista mensual.
    final otro = Fechas.fechaClave(Fechas.mediodiaEcuador(
      hoy.day < 28 ? hoy.add(const Duration(days: 1)) : hoy.subtract(const Duration(days: 1)),
    ));
    LineaCotizacion tortaL() => const LineaCotizacion(
      inventarioId: 'torta', nombre: 'Torta', precioUnitarioCentavos: 2500, control: 'produccion');
    eventos = EventosFalso([
      for (var i = 0; i < 3; i++)
        Evento(
          id: 'h$i', clienteId: 'k1', clienteNombre: 'Cliente $i',
          fecha: Timestamp.now(), fechaClave: hoyElegido, estado: EstadosEvento.confirmado,
          totalCentavos: 2500, totalPagadoCentavos: 2500, items: [tortaL()],
        ),
      Evento(
        id: 'o1', clienteId: 'k1', clienteNombre: 'Ana Vera',
        fecha: Timestamp.now(), fechaClave: otro, estado: EstadosEvento.borrador,
        totalCentavos: 2500, items: [tortaL()],
      ),
    ]);
    await tester.pumpWidget(marco());
    await tester.pumpAndSettle();
    await pulsar(tester, find.byKey(const ValueKey('destino-1')));

    // Hoy: producción llena, con ícono y texto además del color.
    expect(find.byKey(const ValueKey('calendario-agenda')), findsOneWidget);
    expect(find.text('Lleno · 100 %'), findsOneWidget);
    expect(find.text('Producción 3/3 · Lleno'), findsOneWidget);
    expect(find.byKey(const ValueKey('evento-h0')), findsOneWidget);
    expect(find.byKey(const ValueKey('evento-o1')), findsNothing);

    // Otro día: solo su Borrador, que no ocupa capacidad (RN-02).
    // Sin ensureVisible sobre la celda: desplazaría también las páginas del calendario.
    await tester.tap(find.byKey(ValueKey('dia-$otro')));
    await tester.pumpAndSettle();
    // Vista ampliada (v2.17): el día con eventos abre su panel con el detalle.
    expect(find.byKey(const ValueKey('panel-dia')), findsOneWidget);
    expect(find.byKey(const ValueKey('panel-evento-o1')), findsOneWidget);
    expect(find.byKey(const ValueKey('panel-etiqueta-o1')), findsOneWidget);
    expect(find.byKey(const ValueKey('panel-agendar-otro')), findsOneWidget);
    await tester.tapAt(const Offset(20, 20)); // cierra el panel
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('panel-dia')), findsNothing);
    expect(find.byKey(const ValueKey('evento-o1')), findsOneWidget);
    expect(find.byKey(const ValueKey('evento-h0')), findsNothing);
    expect(find.text('Disponible'), findsWidgets);

    // Vista semanal y regreso a hoy.
    await tester.tap(find.byKey(const ValueKey('formato-semana')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('ir-hoy')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('evento-h0')), findsOneWidget);

    // Agendar en el día elegido abre el Cotizador con esa fecha.
    await pulsar(tester, find.byKey(const ValueKey('agendar-dia')));
    expect(find.text('Nueva cotización'), findsOneWidget);
    expect(find.text(Fechas.larga(hoyElegido)), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('alquiler por días: duración en el cotizador y desglose en el resumen', (tester) async {
    eventos = EventosFalso([]);
    await tester.pumpWidget(marco());
    await tester.pumpAndSettle();
    await pulsar(tester, find.byKey(const ValueKey('destino-2')));
    // El artículo por evento no muestra duración; el de días sí.
    await pulsar(tester, find.byKey(const ValueKey('agregar-torta')));
    expect(find.byKey(const ValueKey('mas-d-torta')), findsNothing);
    await pulsar(tester, find.byKey(const ValueKey('agregar-carpa')));
    expect(find.textContaining('\$15,00 / día'), findsOneWidget);
    await pulsar(tester, find.byKey(const ValueKey('mas-d-carpa')));
    expect(tester.widget<Text>(find.byKey(const ValueKey('valor-d-carpa'))).data, '2');
    expect(find.text('1 Carpa × 2 días'), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const ValueKey('resumen-carpa'))).data, '\$30,00');
    expect(tester.widget<Text>(find.byKey(const ValueKey('cotizacion-total'))).data, '\$55,00');
  });
}