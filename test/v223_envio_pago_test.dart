import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:eventaflex/core/tema/tema_app.dart';
import 'package:eventaflex/core/utilidades/dinero.dart';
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
import 'package:eventaflex/funciones/clientes_finanzas/pantallas/pantalla_clientes.dart' show proveedorAbrirEnlace;
import 'package:eventaflex/funciones/cotizador/proforma_pdf.dart';
import 'package:eventaflex/funciones/dashboard/pantallas/pantalla_principal.dart';
import 'package:eventaflex/logica/agenda_operativa.dart';
import 'package:eventaflex/logica/asistente/asistente.dart';
import 'package:eventaflex/logica/asistente/intenciones_negocio.dart';
import 'package:eventaflex/logica/asistente/texto_voz.dart';
import 'package:eventaflex/logica/cotizacion.dart';
import 'package:eventaflex/logica/presupuesto_mensual.dart';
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
import 'asistente_test.dart' show ahora, hoy;
import 'modulo4_test.dart' show pulsar, torta;

/// Transporte / Envío y método de pago (DERCAS v2.23).
void main() {
  const linea = LineaCotizacion(inventarioId: 'a', nombre: 'Mesa', precioUnitarioCentavos: 10000, control: 'stock');

  group('Envío en los totales', () {
    test('total = subtotal − descuento + envío cobrado; el descuento no toca el envío', () {
      const cobrar = Envio(costoCentavos: 550, concepto: 'Norte de Quito');
      expect(Totales.de([linea], 1000, envio: cobrar).total, 9550);
      expect(Totales.de([linea], 1000, envio: Envio.cortesia).total, 9000);
      expect(Totales.de([linea], 1000).total, 9000);
      // Descuento mayor que el subtotal: se limita al subtotal y el envío queda.
      final t = Totales.de([linea], 50000, envio: cobrar);
      expect((t.descuento, t.envio, t.total), (10000, 550, 550));
    });

    test('validación y mapa de Firestore', () {
      expect(Envio.validar(concepto: 'Zona sur', centavos: 300), isNull);
      expect(Envio.validar(concepto: '', centavos: 300), 'Escribe el concepto o la zona del envío.');
      expect(Envio.validar(concepto: 'Sur', centavos: 0), 'Escribe el monto del envío (mayor que 0).');
      expect(Envio.validar(concepto: 'x' * 81, centavos: 300), contains('80'));
      expect(Envio.ninguno.aMapa(), isEmpty);
      expect(Envio.cortesia.aMapa(), {'envioGratis': true, 'costoEnvioCentavos': 0, 'conceptoEnvio': ''});
      const e = Envio(costoCentavos: 300, concepto: ' Sur ');
      expect(e.aMapa(), {'envioGratis': false, 'costoEnvioCentavos': 300, 'conceptoEnvio': 'Sur'});
      final leido = Envio.deMapa(e.aMapa());
      expect((leido.cobrado, leido.costoCentavos, leido.concepto), (true, 300, 'Sur'));
      expect(Envio.deMapa(const {}).definido, isFalse);
      expect(Envio.deMapa(const {'envioGratis': true}).gratis, isTrue);
    });
  });

  group('Método de pago', () {
    test('Pago guarda metodoPago solo si se eligió', () {
      final f = Timestamp.fromMillisecondsSinceEpoch(0);
      expect(Pago(id: '1', montoCentavos: 100, fecha: f).aMapa().containsKey('metodoPago'), isFalse);
      final p = Pago(id: '1', montoCentavos: 100, fecha: f, metodoPago: MetodosPago.transferencia);
      expect(Pago.desdeMapa(p.aMapa()).metodoPago, 'transferencia');
      expect(MetodosPago.etiqueta(''), 'Sin especificar');
    });

    test('suma por método en orden fijo', () {
      expect(
        MetodosPago.sumar([
          (metodo: 'transferencia', centavos: 500),
          (metodo: '', centavos: 100),
          (metodo: 'efectivo', centavos: 200),
          (metodo: 'efectivo', centavos: 300),
        ]),
        {'efectivo': 500, 'transferencia': 500, '': 100},
      );
    });

    test('el asistente reconoce cómo se pagó', () {
      expect(ReglasNegocioVoz.metodoPago('me deposito 20'), 'transferencia');
      expect(ReglasNegocioVoz.metodoPago('pago 20 en efectivo'), 'efectivo');
      expect(ReglasNegocioVoz.metodoPago('ana me pago 20'), '');
    });
  });

  test('frases coloquiales y errores de dictado', () {
    expect(TextoVoz.normalizar('Q tengo pa mañana'), 'que tengo para manana');
    expect(TextoVoz.normalizar('¿Qué más?'), 'hola');
    expect(TextoVoz.normalizar('quién me debe'), 'cuanto me deben');
    expect(TextoVoz.normalizar('cuanto e ganado'), 'cuanto he ganado');
    expect(TextoVoz.normalizar('cómo estamos de plata'), 'como voy este mes');
  });

  test('aviso de Caja en el saludo, salvo con finanzas protegidas', () {
    ContextoVoz ctx({bool protegidas = false}) => ContextoVoz(
          hoy: hoy,
          ahora: ahora,
          caja: const EstadoCaja(topeCentavos: 10000, gastadoCentavos: 8500, porCategoria: {}),
          finanzasProtegidas: protegidas,
        );
    expect(AvisosVoz.proactivos(ctx()).first, r'Ojo con la Caja: ya usaste el 85 % del tope; te quedan $15,00 para gastos.');
    expect(AvisosVoz.proactivos(ctx(protegidas: true)), isEmpty);
  });

  test('mensajes de WhatsApp de cotización y entrega', () {
    expect(
      MensajesWhatsapp.cotizacion(cliente: 'Ana Vera', negocio: 'Fiestas Luz', fechaClave: '2026-12-12', totalCentavos: 2700),
      allOf(startsWith('Hola Ana, te escribe Fiestas Luz.'), contains(r'por $27,00')),
    );
    expect(
      MensajesWhatsapp.movimiento(cliente: 'Ana', negocio: '', entrega: true, hoy: true),
      'Hola Ana. Hoy vamos con la entrega de tu pedido. Te escribo cuando estemos en camino. ¡Gracias!',
    );
  });

  testWidgets('Cotizador: envío cobrado suma al total, se guarda y WhatsApp abre wa.me', (tester) async {
    final clientes = ClientesFalso([const Cliente(id: 'k1', nombre: 'Ana Vera', whatsapp: '+593991111111')]);
    final eventos = EventosFalso(null, clientes);
    final abiertos = <Uri>[];
    await tester.pumpWidget(ProviderScope(
      overrides: [
        proveedorPerfilRepositorio.overrideWithValue(PerfilFalso(negocio: negocioPrueba())),
        proveedorCatalogoRepositorio.overrideWithValue(CatalogoFalso([torta])),
        proveedorClientesRepositorio.overrideWithValue(clientes),
        proveedorEventosRepositorio.overrideWithValue(eventos),
        proveedorGastosRepositorio.overrideWithValue(GastosFalso()),
        proveedorRecordatoriosRepositorio.overrideWithValue(RecordatoriosFalso()),
        proveedorServicioNotificaciones.overrideWithValue(NotificacionesFalsas()),
        proveedorSalidaPdf.overrideWithValue(SalidaPdfFalsa()),
        proveedorAbrirEnlace.overrideWithValue((u) async => (abiertos..add(u)).isNotEmpty),
      ],
      child: MaterialApp(theme: TemaEventa.claro, home: const PantallaPrincipal()),
    ));
    await tester.pumpAndSettle();
    await pulsar(tester, find.byKey(const ValueKey('destino-2')));
    await pulsar(tester, find.byKey(const ValueKey('elegir-cliente')));
    await pulsar(tester, find.byKey(const ValueKey('elegir-k1')));
    await pulsar(tester, find.byKey(const ValueKey('elegir-fecha')));
    await pulsar(tester, find.text('OK'));
    await pulsar(tester, find.byKey(const ValueKey('agregar-torta')));

    // Cortesía: $0,00 visible y el total no cambia.
    await pulsar(tester, find.text('Gratis'));
    expect(find.text('Envío gratis / Cortesía'), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const ValueKey('cotizacion-total'))).data, Dinero.formatear(2500));

    // Cobrar sin datos: no guarda y explica qué falta.
    await pulsar(tester, find.text('Cobrar'));
    await pulsar(tester, find.byKey(const ValueKey('guardar-cotizacion')));
    expect(find.text('Escribe el monto del envío (mayor que 0).'), findsWidgets);
    expect(eventos.eventos, isEmpty);

    await tester.enterText(find.byKey(const ValueKey('envio-concepto')), 'Valle de los Chillos');
    await tester.enterText(find.byKey(const ValueKey('envio-monto')), '5');
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(find.byKey(const ValueKey('resumen-envio'))).data, r'$5,00');
    expect(tester.widget<Text>(find.byKey(const ValueKey('cotizacion-total'))).data, Dinero.formatear(3000));

    await pulsar(tester, find.byKey(const ValueKey('guardar-cotizacion')));
    final e = eventos.eventos.single;
    expect((e.totalCentavos, e.envio.costoCentavos, e.envio.concepto, e.envio.gratis), (3000, 500, 'Valle de los Chillos', false));
    expect(e.aMapa()['costoEnvioCentavos'], 500);

    await pulsar(tester, find.byKey(const ValueKey('whatsapp-cotizacion')));
    await pulsar(tester, find.byKey(const ValueKey('mensaje-enviar')));
    expect(abiertos.single.host, 'wa.me');
    // v2.26: cotización detallada (artículos, total y cómo reservar).
    expect(abiertos.single.queryParameters['text'], contains(r'Total: $30,00'));
    expect(abiertos.single.queryParameters['text'], contains('• 1 Torta de chocolate'));
  });

  testWidgets('Cotizador v2.26: venta cruzada con un toque', (tester) async {
    const combo = ItemInventario(id: 'combo', nombre: 'Combo cumpleaños', categoria: 'Combos', precioCentavos: 4000);
    final clientes = ClientesFalso([const Cliente(id: 'k1', nombre: 'Ana Vera', whatsapp: '+593991111111')]);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        proveedorPerfilRepositorio.overrideWithValue(PerfilFalso(negocio: negocioPrueba())),
        proveedorCatalogoRepositorio.overrideWithValue(CatalogoFalso([torta, combo])),
        proveedorClientesRepositorio.overrideWithValue(clientes),
        proveedorEventosRepositorio.overrideWithValue(EventosFalso(null, clientes)),
        proveedorGastosRepositorio.overrideWithValue(GastosFalso()),
        proveedorRecordatoriosRepositorio.overrideWithValue(RecordatoriosFalso()),
        proveedorServicioNotificaciones.overrideWithValue(NotificacionesFalsas()),
        proveedorSalidaPdf.overrideWithValue(SalidaPdfFalsa()),
      ],
      child: MaterialApp(theme: TemaEventa.claro, home: const PantallaPrincipal()),
    ));
    await tester.pumpAndSettle();
    await pulsar(tester, find.byKey(const ValueKey('destino-2')));
    expect(find.byKey(const ValueKey('venta-cruzada')), findsNothing);
    await pulsar(tester, find.byKey(const ValueKey('agregar-torta')));
    // Sin historial de ventas: sugiere el Combo.
    await pulsar(tester, find.byKey(const ValueKey('sugerencia-combo')));
    expect(tester.widget<Text>(find.byKey(const ValueKey('cotizacion-total'))).data, Dinero.formatear(6500));
    expect(find.byKey(const ValueKey('venta-cruzada')), findsNothing);
  });
}
