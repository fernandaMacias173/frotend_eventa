// Finanzas por mes y anulación de gastos (DERCAS 11, v2.35) y "Proteger
// Finanzas" en el drill-down del Dashboard (DERCAS 24.1).
import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:eventaflex/core/tema/tema_app.dart';
import 'package:eventaflex/core/utilidades/fechas.dart';
import 'package:eventaflex/datos/modelos/cliente.dart';
import 'package:eventaflex/datos/modelos/evento.dart';
import 'package:eventaflex/datos/modelos/gasto.dart';
import 'package:eventaflex/datos/repositorios/autenticacion_repositorio.dart';
import 'package:eventaflex/datos/repositorios/catalogo_repositorio.dart';
import 'package:eventaflex/datos/repositorios/clientes_repositorio.dart';
import 'package:eventaflex/datos/repositorios/eventos_repositorio.dart';
import 'package:eventaflex/datos/repositorios/gastos_repositorio.dart';
import 'package:eventaflex/datos/repositorios/perfil_repositorio.dart';
import 'package:eventaflex/datos/repositorios/recordatorios_repositorio.dart';
import 'package:eventaflex/datos/servicios/notificaciones_servicio.dart';
import 'package:eventaflex/datos/servicios/operacion_local.dart';
import 'package:eventaflex/datos/servicios/seguridad_servicio.dart';
import 'package:eventaflex/funciones/clientes_finanzas/pantallas/pantalla_finanzas_mes.dart';
import 'package:eventaflex/funciones/clientes_finanzas/widgets/rentabilidad_evento.dart';
import 'package:eventaflex/funciones/cotizador/proforma_pdf.dart';
import 'package:eventaflex/funciones/dashboard/pantallas/pantalla_principal.dart';
import 'package:eventaflex/logica/cotizacion.dart';
import 'package:firebase_auth/firebase_auth.dart';
// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import 'apoyo/catalogo_falso.dart';
import 'apoyo/clientes_falso.dart';
import 'apoyo/eventos_falso.dart';
import 'apoyo/gastos_falso.dart';
import 'apoyo/perfil_falso.dart';
import 'apoyo/recordatorios_falso.dart';
import 'dashboard_drilldown_test.dart' show pulsar;
import 'operacion_seguridad_test.dart' show AlmacenFalso, BioFalso;

class _Usuario extends Fake implements User {
  @override
  String get uid => 'uid-a';
}

class _ConSesion extends AutenticacionRepositorioFalso {
  @override
  User? get usuarioActual => _Usuario();
}

/// Mediodía de Ecuador (UTC−5) del día dado.
Timestamp dia(int a, int m, int d) => Timestamp.fromDate(DateTime.utc(a, m, d, 17));

Gasto gasto(String id, int centavos, {bool anulado = false}) => Gasto(
      id: id, concepto: 'Harina y fondant', tipo: 'insumo', montoCentavos: centavos, fecha: dia(2026, 12, 5),
      anulado: anulado, motivoAnulacion: anulado ? 'Repetido' : '', anuladoEn: anulado ? dia(2026, 12, 6) : null,
    );

Evento evento(String id, String fecha, String estado, {int total = 10000, List<Pago> pagos = const []}) => Evento(
      id: id, clienteId: 'k1', clienteNombre: 'Ana Vera', fecha: Timestamp.now(), fechaClave: fecha,
      estado: estado, totalCentavos: total,
      totalPagadoCentavos: pagos.fold(0, (s, p) => s + p.montoCentavos), pagos: pagos,
    );

void main() {
  group('Anular y corregir en la ficha del evento', () {
    late GastosFalso gastos;

    Future<void> abrir(WidgetTester tester, String estado) async {
      await tester.pumpWidget(ProviderScope(
        overrides: [proveedorGastosRepositorio.overrideWithValue(gastos)],
        child: MaterialApp(
          theme: TemaEventa.claro,
          home: Scaffold(
            body: SingleChildScrollView(
              child: RentabilidadEvento(evento: evento('e1', '2026-12-05', estado,
                  pagos: [Pago(id: 'p1', montoCentavos: 10000, fecha: dia(2026, 12, 5))])),
            ),
          ),
        ),
      ));
      await tester.pumpAndSettle();
    }

    String texto(WidgetTester t, String clave) => t.widget<Text>(find.byKey(ValueKey(clave))).data!;

    setUp(() => gastos = GastosFalso({'e1': [gasto('h', 2550), gasto('x', 900, anulado: true)]}));

    testWidgets('el anulado se ve tachado con su motivo y no suma', (tester) async {
      await abrir(tester, EstadosEvento.confirmado);
      expect(texto(tester, 'rent-ganancia'), r'$74,50');
      expect(find.textContaining('Anulado · Repetido · '), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(const ValueKey('monto-gasto-x'))).style?.decoration, TextDecoration.lineThrough);
      expect(find.byKey(const ValueKey('anular-gasto-x')), findsNothing);
      // Ya no existe el borrado en la UI nueva.
      expect(find.byKey(const ValueKey('eliminar-gasto-h')), findsNothing);
    });

    testWidgets('Finalizado: anula con motivo y registra la corrección enlazada', (tester) async {
      await abrir(tester, EstadosEvento.finalizado);
      expect(find.byKey(const ValueKey('registrar-gasto')), findsNothing);
      expect(find.text('El evento ya terminó: no se agregan gastos nuevos, pero puedes anular uno y registrar su corrección.'),
          findsOneWidget);

      await pulsar(tester, find.byKey(const ValueKey('anular-gasto-h')));
      await pulsar(tester, find.byKey(const ValueKey('confirmar-anular-gasto')));
      expect(find.text('Explica el motivo (al menos 3 caracteres).'), findsOneWidget);
      await tester.enterText(find.byKey(const ValueKey('motivo-anulacion')), '  Monto mal escrito ');
      await pulsar(tester, find.byKey(const ValueKey('confirmar-anular-gasto')));

      // Formulario del gasto corregido.
      await tester.enterText(find.byKey(const ValueKey('gasto-concepto')), 'Harina');
      await tester.enterText(find.byKey(const ValueKey('gasto-monto')), '25,05');
      await pulsar(tester, find.byKey(const ValueKey('gasto-guardar')));

      final lista = gastos.gastos['e1']!;
      final original = lista.firstWhere((g) => g.id == 'h');
      final nuevo = lista.last;
      expect((original.anulado, original.motivoAnulacion, original.reemplazadoPor), (true, 'Monto mal escrito', nuevo.id));
      expect((nuevo.corrigeA, nuevo.montoCentavos, nuevo.anulado), ('h', 2505, false));
      expect(texto(tester, 'rent-ganancia'), r'$74,95');
      expect(find.text('Corrige un gasto anulado', findRichText: true), findsNothing);
      expect(find.textContaining('Corrige un gasto anulado'), findsOneWidget);
      expect(find.byKey(const ValueKey('anular-gasto-h')), findsNothing);
      expect(find.byKey(ValueKey('anular-gasto-${nuevo.id}')), findsOneWidget);
    });

    testWidgets('anular sin corrección; cancelar el formulario no escribe nada', (tester) async {
      await abrir(tester, EstadosEvento.confirmado);
      await pulsar(tester, find.byKey(const ValueKey('anular-gasto-h')));
      await tester.enterText(find.byKey(const ValueKey('motivo-anulacion')), 'No se compró');
      await pulsar(tester, find.byKey(const ValueKey('confirmar-anular-gasto')));
      // Cierra el formulario de corrección sin guardar: el original sigue vigente.
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(gastos.gastos['e1']!.firstWhere((g) => g.id == 'h').anulado, isFalse);

      await pulsar(tester, find.byKey(const ValueKey('anular-gasto-h')));
      await tester.enterText(find.byKey(const ValueKey('motivo-anulacion')), 'No se compró');
      await pulsar(tester, find.byKey(const ValueKey('anular-con-correccion')));
      await pulsar(tester, find.byKey(const ValueKey('confirmar-anular-gasto')));
      expect(gastos.gastos['e1']!.length, 2);
      expect(gastos.gastos['e1']!.firstWhere((g) => g.id == 'h').reemplazadoPor, '');
      expect(texto(tester, 'rent-ganancia'), r'$100,00');
    });

    testWidgets('Cancelado: no se anula ni se agrega', (tester) async {
      await abrir(tester, EstadosEvento.cancelado);
      expect(find.byKey(const ValueKey('anular-gasto-h')), findsNothing);
      expect(find.byKey(const ValueKey('registrar-gasto')), findsNothing);
      expect(find.text('Los gastos de un evento cerrado ya no se modifican.'), findsOneWidget);
    });
  });

  group('Finanzas por mes', () {
    late GastosFalso gastos;

    Widget marco(Widget home, {List<Override> extra = const []}) {
      final clientes = ClientesFalso([const Cliente(id: 'k1', nombre: 'Ana Vera', whatsapp: '+593991111111')]);
      return ProviderScope(
        overrides: [
          proveedorPerfilRepositorio.overrideWithValue(PerfilFalso(negocio: negocioPrueba())),
          proveedorCatalogoRepositorio.overrideWithValue(CatalogoFalso(const [])),
          proveedorClientesRepositorio.overrideWithValue(clientes),
          proveedorEventosRepositorio.overrideWithValue(EventosFalso([
            evento('d1', '2026-12-05', EstadosEvento.confirmado, pagos: [Pago(id: 'p1', montoCentavos: 10000, fecha: dia(2026, 12, 5))]),
            // Anticipo de diciembre para un evento de febrero.
            evento('f1', '2027-02-10', EstadosEvento.reservaParcial, pagos: [Pago(id: 'p2', montoCentavos: 3000, fecha: dia(2026, 12, 20))]),
            evento('b1', '2026-12-07', EstadosEvento.borrador),
            evento('r1', '2026-12-09', EstadosEvento.reservaParcial, pagos: [Pago(id: 'p3', montoCentavos: 4000, fecha: dia(2026, 11, 30))]),
          ], clientes)),
          proveedorGastosRepositorio.overrideWithValue(gastos),
          proveedorRecordatoriosRepositorio.overrideWithValue(RecordatoriosFalso()),
          proveedorServicioNotificaciones.overrideWithValue(NotificacionesFalsas()),
          proveedorSalidaPdf.overrideWithValue(SalidaPdfFalsa()),
          ...extra,
        ],
        child: MaterialApp(theme: TemaEventa.claro, home: home),
      );
    }

    String texto(WidgetTester t, String clave) => t.widget<Text>(find.byKey(ValueKey(clave))).data!;

    setUp(() => gastos = GastosFalso({'d1': [gasto('h', 2550), gasto('x', 900, anulado: true)]}));

    testWidgets('diciembre visto en enero: tres pestañas con sus cifras', (tester) async {
      await tester.pumpWidget(marco(const PantallaFinanzasMes(hoy: '2027-01-15')));
      await tester.pumpAndSettle();
      expect(find.text('Enero 2027'), findsOneWidget);
      // Sin meses futuros.
      expect(tester.widget<IconButton>(find.byKey(const ValueKey('mes-siguiente'))).onPressed, isNull);
      expect(find.text('No hay eventos Confirmados ni Finalizados en Enero 2027.'), findsOneWidget);

      await pulsar(tester, find.byKey(const ValueKey('mes-anterior')));
      expect(find.text('Diciembre 2026'), findsOneWidget);
      expect(texto(tester, 'mes-cobrado-eventos'), r'$100,00');
      expect(texto(tester, 'mes-gastos'), r'− $25,50');
      expect(texto(tester, 'mes-ganancia'), r'$74,50');
      expect(find.byKey(const ValueKey('mes-evento-d1')), findsOneWidget);

      await pulsar(tester, find.byKey(const ValueKey('pestana-cobrado')));
      // Por fecha del pago: d1 y el anticipo de febrero; no el de noviembre.
      expect(texto(tester, 'mes-cobrado-pagos'), r'$130,00');
      expect(find.byKey(const ValueKey('mes-pago-1')), findsOneWidget);
      expect(find.byKey(const ValueKey('mes-pago-2')), findsNothing);

      await pulsar(tester, find.byKey(const ValueKey('pestana-conciliar')));
      expect(texto(tester, 'mes-saldo'), r'Reservas con saldo: $60,00');
      expect(find.byKey(const ValueKey('conciliar-r1')), findsOneWidget);
      expect(find.byKey(const ValueKey('conciliar-b1')), findsOneWidget);
      // Reserva con fecha pasada: se marca para conciliar.
      expect(find.textContaining('La fecha ya pasó'), findsNWidgets(2));
      expect(find.byKey(const ValueKey('conciliar-f1')), findsNothing);
    });

    testWidgets('elige el año desde el título', (tester) async {
      await tester.pumpWidget(marco(const PantallaFinanzasMes(hoy: '2027-01-15')));
      await tester.pumpAndSettle();
      await pulsar(tester, find.byKey(const ValueKey('mes-elegido')));
      await pulsar(tester, find.byKey(const ValueKey('anio-2026')));
      expect(find.text('Enero 2026'), findsOneWidget);
      expect(tester.widget<IconButton>(find.byKey(const ValueKey('mes-siguiente'))).onPressed, isNotNull);
    });

    testWidgets('Proteger Finanzas: oculta Por cobrar y pide la huella antes de abrir las hojas', (tester) async {
      final almacen = AlmacenFalso()
        ..seguridad['uid-a'] = const PreferenciasSeguridad(bloqueoFinanzas: true);
      final bio = BioFalso(ResultadoBloqueo.cancelado);
      await tester.pumpWidget(marco(const PantallaPrincipal(), extra: [
        proveedorAlmacenOperacion.overrideWithValue(almacen),
        proveedorServicioBiometrico.overrideWithValue(bio),
        proveedorAutenticacionRepositorio.overrideWithValue(_ConSesion()),
      ]));
      await tester.pumpAndSettle();
      final tarjeta = find.byKey(const ValueKey('ir-metrica-por-cobrar'));
      await tester.dragUntilVisible(tarjeta, find.byType(ListView).first, const Offset(0, -200));
      await tester.pumpAndSettle();
      expect(texto(tester, 'metrica-por-cobrar'), 'Oculto');

      await pulsar(tester, tarjeta);
      expect(bio.pedidos, 1);
      expect(find.byKey(const ValueKey('hoja-por-cobrar')), findsNothing);
      await pulsar(tester, find.byKey(const ValueKey('ir-metrica-pendientes')));
      expect(find.byKey(const ValueKey('hoja-pendientes')), findsNothing);

      bio.resultado = ResultadoBloqueo.aprobado;
      await pulsar(tester, tarjeta);
      expect(find.byKey(const ValueKey('hoja-por-cobrar')), findsOneWidget);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(texto(tester, 'metrica-por-cobrar'), isNot('Oculto'));
    });

    testWidgets('Clientes y Finanzas: Finanzas por mes pide la huella si están protegidas', (tester) async {
      final almacen = AlmacenFalso()
        ..seguridad['uid-a'] = const PreferenciasSeguridad(bloqueoFinanzas: true);
      final bio = BioFalso(ResultadoBloqueo.cancelado);
      await tester.pumpWidget(marco(const PantallaPrincipal(), extra: [
        proveedorAlmacenOperacion.overrideWithValue(almacen),
        proveedorServicioBiometrico.overrideWithValue(bio),
        proveedorAutenticacionRepositorio.overrideWithValue(_ConSesion()),
      ]));
      await tester.pumpAndSettle();
      await pulsar(tester, find.byKey(const ValueKey('destino-4')));
      await pulsar(tester, find.byKey(const ValueKey('finanzas-por-mes')));
      expect((bio.pedidos, find.byType(PantallaFinanzasMes).evaluate().length), (1, 0));
      bio.resultado = ResultadoBloqueo.aprobado;
      await pulsar(tester, find.byKey(const ValueKey('finanzas-por-mes')));
      expect(find.byType(PantallaFinanzasMes), findsOneWidget);
      expect(find.byKey(const ValueKey('candado-finanzas')), findsNothing);
    });
  });

  test('la fecha del pago se toma en hora de Ecuador', () {
    // 23:30 del 30 de noviembre en Ecuador = 04:30 UTC del 1 de diciembre.
    expect(Fechas.fechaClave(DateTime.utc(2026, 12, 1, 4, 30)), '2026-11-30');
  });
}
