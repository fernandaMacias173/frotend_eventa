import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:eventaflex/core/tema/tema_app.dart';
import 'package:eventaflex/datos/modelos/cliente.dart';
import 'package:eventaflex/datos/modelos/evento.dart';
import 'package:eventaflex/datos/modelos/item_inventario.dart';
import 'package:eventaflex/datos/modelos/negocio.dart';
import 'package:eventaflex/datos/servicios/combos_local.dart';
import 'package:eventaflex/funciones/agenda/acciones_rapidas.dart';
import 'package:eventaflex/funciones/agenda/widgets/tarjeta_evento.dart';
import 'package:eventaflex/funciones/clientes_finanzas/pantallas/pantalla_clientes.dart' show proveedorAbrirEnlace;
import 'package:eventaflex/funciones/cotizador/datos_operacion.dart';
import 'package:eventaflex/funciones/cotizador/widgets/barra_combos.dart';
import 'package:eventaflex/funciones/dashboard/widgets/entregas_retiros.dart';
import 'package:eventaflex/logica/agenda_operativa.dart';
import 'package:eventaflex/logica/combos.dart';
import 'package:eventaflex/logica/cotizacion.dart';
// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class CombosFalsos implements AlmacenCombos {
  CombosFalsos([List<Combo>? iniciales]) : guardados = iniciales ?? [];
  List<Combo> guardados;

  @override
  Future<List<Combo>> leer(String uid) async => guardados;

  @override
  Future<void> guardar(String uid, List<Combo> combos) async => guardados = combos;
}

const sillas = LineaCotizacion(inventarioId: 'sillas', nombre: 'Sillas Tiffany', precioUnitarioCentavos: 150, control: 'stock');
const mesas = LineaCotizacion(inventarioId: 'mesas', nombre: 'Mesa redonda', precioUnitarioCentavos: 800, control: 'stock');
const carpa = LineaCotizacion(
    inventarioId: 'carpa', nombre: 'Carpa', precioUnitarioCentavos: 5000, control: 'stock', reglaCobro: 'dia', duracion: 3);

ItemInventario item(String id, String nombre, {bool activo = true}) =>
    ItemInventario(id: id, nombre: nombre, categoria: 'Mobiliario', precioCentavos: 100, activo: activo);

Evento evento(String id, String dia, String estado, {int total = 25000, int pagado = 10000, List<LineaCotizacion> items = const [sillas]}) =>
    Evento(
      id: id, clienteId: 'k1', clienteNombre: 'Ana Vera', fecha: Timestamp.now(), fechaClave: dia, estado: estado,
      totalCentavos: total, totalPagadoCentavos: pagado, items: items,
    );

DatosOperacion datosCon(List<Evento> eventos, {String whatsapp = '+593991234567'}) => DatosOperacion(
      negocio: Negocio(
        nombre: 'Sillas Manabí', correo: 'a@b.ec', telefono: '0990000000',
        ultimoAcceso: Timestamp.now(), consentimientos: const {}, creadoEn: Timestamp.now(), actualizadoEn: Timestamp.now(),
      ),
      eventos: eventos,
      clientes: [Cliente(id: 'k1', nombre: 'Ana Vera', whatsapp: whatsapp)],
      items: const [],
    );

void main() {
  group('Mensajes de WhatsApp (v2.17)', () {
    test('recordatorio de cobro con nombre, saldo y fecha', () {
      final t = MensajesWhatsapp.cobro(cliente: 'Ana Vera', negocio: 'Sillas Manabí', saldoCentavos: 25000, fechaClave: '2026-12-12');
      expect(t, startsWith('Hola Ana, te escribe Sillas Manabí.'));
      expect(t, contains(r'$250,00'));
      expect(t, contains('sábado 12 de diciembre'));
    });

    test('enlace wa.me con el texto codificado; sin número no hay enlace', () {
      final u = MensajesWhatsapp.enlace('+593 99 123 4567', 'Hola Ana & cía')!;
      expect(u.toString(), 'https://wa.me/593991234567?text=Hola%20Ana%20%26%20c%C3%ADa');
      expect(MensajesWhatsapp.enlace('', 'x'), isNull);
    });
  });

  group('Hoy y mañana: entregas y retiros', () {
    EventoOperativo op(String id, String dia, String estado, [List<LineaCotizacion> items = const [sillas]]) =>
        EventoOperativo(id: id, cliente: id, fechaClave: dia, estado: estado, items: items);

    test('entregas de reservas de hoy y mañana; borradores y canceladas no', () {
      final m = PlanEntregas.calcular([
        op('b', '2026-12-06', EstadosEvento.confirmado),
        op('a', '2026-12-05', EstadosEvento.reservaParcial),
        op('borrador', '2026-12-05', EstadosEvento.borrador),
        op('cancelado', '2026-12-05', EstadosEvento.cancelado),
        op('lejos', '2026-12-09', EstadosEvento.confirmado),
      ], '2026-12-05');
      expect([for (final x in m) '${x.eventoId}:${x.tipo.name}:${x.fechaClave}'],
          ['a:entrega:2026-12-05', 'b:entrega:2026-12-06']);
    });

    test('retiro al terminar un alquiler por días (también si ya se finalizó)', () {
      final m = PlanEntregas.calcular([
        op('carpa', '2026-12-04', EstadosEvento.confirmado, [carpa]), // 4, 5 y 6 → retiro el 6
        op('fin', '2026-12-03', EstadosEvento.finalizado, [carpa]), // 3, 4 y 5 → retiro hoy
        op('corto', '2026-12-04', EstadosEvento.confirmado), // un solo día: sin retiro
      ], '2026-12-05');
      expect([for (final x in m) '${x.eventoId}:${x.tipo.name}:${x.fechaClave}'],
          ['fin:retiro:2026-12-05', 'carpa:retiro:2026-12-06']);
    });
  });

  group('Combos rápidos', () {
    final combo = Combo(id: 'c1', nombre: 'Combo Básico', lineas: const [
      LineaCombo(inventarioId: 'sillas', cantidad: 50),
      LineaCombo(inventarioId: 'mesas', cantidad: 5),
      LineaCombo(inventarioId: 'retirado', cantidad: 2),
    ]);

    test('suma al carrito, acumula cantidades y omite lo inactivo', () {
      final r = ReglasCombos.aplicar(combo, {'sillas': sillas.con(cantidad: 10)}, {'sillas': sillas, 'mesas': mesas});
      expect(r.lineas['sillas']!.cantidad, 60);
      expect(r.lineas['mesas']!.cantidad, 5);
      expect(r.agregados, 2);
      expect(r.omitidos, 1);
      expect(r.lineas.containsKey('retirado'), isFalse);
    });

    test('nombre obligatorio, sin duplicados y con tope', () {
      expect(ReglasCombos.validarNombre('  ', const []), isNotNull);
      expect(ReglasCombos.validarNombre('combo básico', [combo]), 'Ya tienes un combo con ese nombre.');
      expect(ReglasCombos.validarNombre('Combo Gala', [combo]), isNull);
      final llenos = [for (var i = 0; i < ReglasCombos.maxCombos; i++) Combo(id: '$i', nombre: 'C$i', lineas: combo.lineas)];
      expect(ReglasCombos.validarNombre('Otro', llenos), contains('hasta'));
    });

    test('se guarda como JSON y tolera datos dañados', () {
      final seleccion = ReglasCombos.desdeSeleccion('c2', ' Gala ', [sillas.con(cantidad: 80), carpa]);
      expect(seleccion.nombre, 'Gala');
      expect(seleccion.lineas.last.duracion, 3);
      final ida = ReglasCombos.listaDesdeJson(ReglasCombos.listaAJson([combo, seleccion]));
      expect(ida.map((c) => c.nombre), ['Combo Básico', 'Gala']);
      expect(ida.first.lineas.first.cantidad, 50);
      expect(ReglasCombos.listaDesdeJson('{roto'), isEmpty);
      expect(ReglasCombos.listaDesdeJson('[{"id":"x","nombre":"","lineas":[]}]'), isEmpty);
    });

    testWidgets('un toque suma el combo y la selección se guarda como combo', (tester) async {
      final almacen = CombosFalsos([combo]);
      var lineas = <String, LineaCotizacion>{};
      await tester.pumpWidget(ProviderScope(
        overrides: [proveedorAlmacenCombos.overrideWithValue(almacen)],
        child: MaterialApp(
          theme: TemaEventa.claro,
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, actualizar) => BarraCombos(
                uid: 'u1',
                items: [item('sillas', 'Sillas Tiffany'), item('mesas', 'Mesa redonda'), item('retirado', 'Viejo', activo: false)],
                lineas: lineas,
                alAplicar: (n) => actualizar(() => lineas = n),
              ),
            ),
          ),
        ),
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('combo-c1')));
      await tester.pumpAndSettle();
      expect(lineas['sillas']!.cantidad, 50);
      expect(lineas['mesas']!.cantidad, 5);
      expect(find.textContaining('se omitieron'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('guardar-combo')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('nombre-combo')), 'Combo Gala');
      await tester.tap(find.byKey(const ValueKey('confirmar-combo')));
      await tester.pumpAndSettle();
      expect(almacen.guardados.map((c) => c.nombre), ['Combo Básico', 'Combo Gala']);
      expect(find.byKey(ValueKey('combo-${almacen.guardados.last.id}')), findsOneWidget);
    });
  });

  group('Acciones rápidas', () {
    for (final oscuro in [false, true]) {
      testWidgets('tarjeta con 3 acciones de 48 dp a 360 dp (${oscuro ? 'oscuro' : 'claro'})', (tester) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        var cobros = 0;
        await tester.pumpWidget(MaterialApp(
          theme: oscuro ? TemaEventa.oscuro : TemaEventa.claro,
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: TarjetaEvento(
                evento: evento('e1', '2026-12-12', EstadosEvento.reservaParcial),
                alAbrir: () {},
                conAcciones: true,
                alCobrar: () => cobros++,
                alHojaRuta: () {},
              ),
            ),
          ),
        ));
        expect(tester.takeException(), isNull);
        for (final k in ['cobrar-e1', 'whatsapp-e1', 'ruta-e1']) {
          expect(tester.getSize(find.byKey(ValueKey(k))).height, greaterThanOrEqualTo(48));
        }
        await tester.tap(find.byKey(const ValueKey('cobrar-e1')));
        expect(cobros, 1);
        // Sin callback la acción queda deshabilitada (p. ej. cliente sin WhatsApp).
        expect(tester.widget<TextButton>(find.byKey(const ValueKey('whatsapp-e1'))).onPressed, isNull);
      });
    }

    testWidgets('WhatsApp abre wa.me con el recordatorio del saldo', (tester) async {
      final abiertos = <Uri>[];
      final datos = datosCon([evento('e1', '2026-12-12', EstadosEvento.reservaParcial)]);
      await tester.pumpWidget(ProviderScope(
        overrides: [proveedorAbrirEnlace.overrideWithValue((u) async => (abiertos..add(u)).isNotEmpty)],
        child: MaterialApp(
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) => TextButton(
                onPressed: () => escribirWhatsapp(context, ref, datos, datos.eventos.first),
                child: const Text('enviar'),
              ),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('enviar'));
      await tester.pumpAndSettle();
      // Vista previa con el selector de idioma antes de abrir WhatsApp (DERCAS 19.8).
      expect(abiertos, isEmpty);
      await tester.tap(find.byKey(const ValueKey('mensaje-enviar')));
      await tester.pumpAndSettle();
      expect(abiertos.single.host, 'wa.me');
      expect(abiertos.single.path, '/593991234567');
      expect(abiertos.single.queryParameters['text'], contains(r'saldo pendiente de $150,00'));
    });

    testWidgets('"Hoy y mañana" lista entregas y retiros, o un estado vacío', (tester) async {
      Future<void> mostrar(List<Evento> eventos) => tester.pumpWidget(ProviderScope(
            child: MaterialApp(
              home: Scaffold(body: SingleChildScrollView(child: EntregasRetiros(datos: datosCon(eventos), hoy: '2026-12-05'))),
            ),
          ));
      await mostrar([
        evento('e1', '2026-12-05', EstadosEvento.confirmado),
        evento('e2', '2026-12-04', EstadosEvento.confirmado, items: [carpa]),
      ]);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('movimiento-entrega-e1')), findsOneWidget);
      expect(find.byKey(const ValueKey('movimiento-retiro-e2')), findsOneWidget);
      expect(find.textContaining('Hoy'), findsWidgets);
      await mostrar([evento('e3', '2026-12-05', EstadosEvento.borrador)]);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('sin-entregas')), findsOneWidget);
    });
  });
}
