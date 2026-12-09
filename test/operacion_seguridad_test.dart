import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:eventaflex/core/constantes/constantes.dart';
import 'package:eventaflex/core/tema/tema_app.dart';
import 'package:eventaflex/datos/modelos/evento.dart';
import 'package:eventaflex/datos/modelos/gasto.dart';
import 'package:eventaflex/datos/repositorios/autenticacion_repositorio.dart';
import 'package:eventaflex/datos/repositorios/gastos_repositorio.dart';
import 'package:eventaflex/datos/servicios/operacion_local.dart';
import 'package:eventaflex/datos/servicios/salida_texto.dart';
import 'package:eventaflex/datos/servicios/seguridad_servicio.dart';
import 'package:eventaflex/funciones/agenda/pantallas/pantalla_hoja_ruta.dart';
import 'package:eventaflex/funciones/autenticacion/widgets/marco_autenticacion.dart';
import 'package:eventaflex/funciones/clientes_finanzas/widgets/tarjeta_caja_mes.dart';
import 'package:eventaflex/funciones/perfil/pantallas/pantalla_acerca_de.dart';
import 'package:eventaflex/funciones/perfil/widgets/candado.dart';
import 'package:eventaflex/logica/asistente/asistente.dart';
import 'package:eventaflex/logica/asistente/intenciones.dart';
import 'package:eventaflex/logica/cotizacion.dart';
import 'package:eventaflex/logica/finanzas.dart';
import 'package:eventaflex/logica/hoja_ruta.dart';
import 'package:eventaflex/logica/presupuesto_mensual.dart';
import 'package:firebase_auth/firebase_auth.dart';
// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'apoyo/gastos_falso.dart';

const hoy = '2026-12-05';

ResumenEvento resumen(String fecha, String estado) =>
    ResumenEvento(fechaClave: fecha, estado: estado, totalCentavos: 0, pagadoCentavos: 0);

MovimientoGasto g(String tipo, int c) => MovimientoGasto(tipo: tipo, montoCentavos: c);

class _Usuario extends Fake implements User {
  @override
  String get uid => 'uid-a';
}

class _ConSesion extends AutenticacionRepositorioFalso {
  bool salio = false;
  @override
  User? get usuarioActual => salio ? null : _Usuario();
  @override
  Future<void> cerrarSesion() async => salio = true;
}

class AlmacenFalso implements AlmacenOperacionLocal {
  final topes = <String, int>{};
  final hojas = <String, HojaRuta>{};
  final seguridad = <String, PreferenciasSeguridad>{};

  @override
  Future<int> leerTope(String uid) async => topes[uid] ?? 0;
  @override
  Future<void> guardarTope(String uid, int c) async => topes[uid] = c;
  @override
  Future<HojaRuta> leerHoja(String uid, String id) async => hojas['$uid/$id'] ?? const HojaRuta();
  @override
  Future<void> guardarHoja(String uid, String id, HojaRuta h) async => hojas['$uid/$id'] = h;
  @override
  Future<PreferenciasSeguridad> leerSeguridad(String uid) async => seguridad[uid] ?? const PreferenciasSeguridad();
  @override
  Future<void> guardarSeguridad(String uid, PreferenciasSeguridad p) async => seguridad[uid] = p;
}

class BioFalso implements ServicioBiometrico {
  BioFalso(this.resultado);
  ResultadoBloqueo resultado;
  int pedidos = 0;
  @override
  Future<bool> disponible() async => resultado != ResultadoBloqueo.noDisponible;
  @override
  Future<ResultadoBloqueo> autenticar(String motivo) async {
    pedidos++;
    return resultado;
  }
}

class SalidaTextoFalsa extends SalidaTexto {
  String? enviado;
  @override
  Future<void> compartir(String texto, {String asunto = ''}) async => enviado = texto;
}

Evento evento({String id = 'e1', String estado = EstadosEvento.confirmado, String fecha = '2026-12-12', String notas = ''}) =>
    Evento(
      id: id,
      clienteId: 'ana',
      clienteNombre: 'Ana Vera',
      fecha: Timestamp.fromDate(DateTime.utc(2026, 12, 12, 17)),
      fechaClave: fecha,
      estado: estado,
      items: const [
        LineaCotizacion(inventarioId: 's', nombre: 'Sillas Tiffany', precioUnitarioCentavos: 350, cantidad: 50),
        LineaCotizacion(inventarioId: 'c', nombre: 'Carpas', precioUnitarioCentavos: 4575, cantidad: 2, duracion: 3, reglaCobro: 'dia'),
      ],
      totalCentavos: 44950,
      totalPagadoCentavos: 20000,
      lugar: 'Salón Los Álamos',
      notas: notas,
      direccionReferencia: 'Av. Amazonas y 10 de Agosto, Chone',
    );

Gasto gasto(String id, String tipo, int c) =>
    Gasto(id: id, concepto: 'x', tipo: tipo, montoCentavos: c, fecha: Timestamp.fromDate(DateTime.utc(2026, 12, 5)));

void main() {
  group('Caja del mes (presupuesto operativo)', () {
    test('suma por categoría solo los eventos del mes que admiten gastos', () {
      final c = EstadoCaja.calcular(
        topeCentavos: 50000,
        eventos: {
          'a': resumen('2026-12-12', EstadosEvento.confirmado),
          'b': resumen('2026-12-02', EstadosEvento.cancelado), // el dinero ya salió: cuenta
          'c': resumen('2026-11-30', EstadosEvento.confirmado), // otro mes
          'd': resumen('2026-12-20', EstadosEvento.borrador), // no admite gastos
        },
        gastosPorEvento: {
          'a': [g(TiposGasto.dano, 12050), g(TiposGasto.ayudante, 8000)],
          'b': [g(TiposGasto.transporte, 1500)],
          'c': [g(TiposGasto.insumo, 99999)],
          'd': [g(TiposGasto.otro, 99999)],
        },
        hoy: hoy,
      );
      expect(c.gastadoCentavos, 21550);
      expect(c.porCategoria, {TiposGasto.dano: 12050, TiposGasto.ayudante: 8000, TiposGasto.transporte: 1500});
      expect(c.disponibleCentavos, 28450);
      expect(c.porcentaje, 43);
      expect(c.enAlerta, isFalse);
      expect(CategoriasCaja.etiquetas[TiposGasto.dano], 'Reposición de mobiliario');
    });

    test('alerta solo al superar el 80 % (comparado en centavos)', () {
      EstadoCaja con(int gastado) => EstadoCaja(topeCentavos: 50000, gastadoCentavos: gastado, porCategoria: const {});
      expect(con(40000).enAlerta, isFalse, reason: 'exactamente 80 % no supera');
      expect(con(40001).enAlerta, isTrue);
      expect(con(50000).excedido, isFalse);
      expect(con(50001).excedido, isTrue);
      expect(con(60000).disponibleCentavos, -10000);
      expect(con(60000).fraccionBarra, 1);
      const sinTope = EstadoCaja(topeCentavos: 0, gastadoCentavos: 900, porCategoria: {});
      expect(sinTope.tieneTope, isFalse);
      expect(sinTope.enAlerta, isFalse);
      expect(sinTope.porcentaje, 0);
    });

    test('valida el tope', () {
      expect(ValidacionPresupuesto.tope(null), isNotNull);
      expect(ValidacionPresupuesto.tope(0), isNotNull);
      expect(ValidacionPresupuesto.tope(50000), isNull);
      expect(ValidacionPresupuesto.tope(ValidacionGasto.maxMontoCentavos + 1), isNotNull);
    });
  });

  group('Hoja de ruta', () {
    test('progreso, guardado JSON y datos dañados', () {
      const h = HojaRuta(tareas: [TareaRuta('Cargar sillas', hecha: true), TareaRuta('Montaje'), TareaRuta('Retiro')], horaLlegada: '15:30');
      expect(h.hechas, 1);
      expect(h.porcentaje, 33);
      final leida = HojaRuta.desdeJson(h.aJson());
      expect(leida.tareas.map((t) => (t.texto, t.hecha)), h.tareas.map((t) => (t.texto, t.hecha)));
      expect(leida.horaLlegada, '15:30');
      expect(HojaRuta.desdeJson('{no es json').tareas, isEmpty);
      expect(HojaRuta.desdeJson('{"tareas":[{"texto":""},{"texto":"Ok","hecha":true}],"horaLlegada":"99:99"}').tareas.single.texto, 'Ok');
      expect(HojaRuta.desdeJson('{"tareas":[],"horaLlegada":"99:99"}').horaLlegada, '');
      expect(const HojaRuta().porcentaje, 0);
    });

    test('valida tareas y hora; toma la hora dictada al asistente', () {
      expect(ValidacionHojaRuta.tarea('  '), isNotNull);
      expect(ValidacionHojaRuta.tarea('a' * 81), isNotNull);
      expect(ValidacionHojaRuta.hora(''), isNull);
      expect(ValidacionHojaRuta.hora('7:05'), isNull);
      expect(ValidacionHojaRuta.hora('24:00'), isNotNull);
      expect(ValidacionHojaRuta.horaDeNotas('Boda · Hora: 17:00'), '17:00');
      expect(ValidacionHojaRuta.horaDeNotas('Sin hora'), '');
      expect(HojaRuta.sugeridas(['50 Sillas']).map((t) => t.texto), contains('Alistar y cargar 50 Sillas'));
    });

    test('las indicaciones llevan solo datos operativos y un enlace OSM gratuito', () {
      const ind = IndicacionesAyudante(
        nombreNegocio: 'Fiestas Chone',
        clienteNombre: 'Ana Vera',
        telefonoCliente: '+593991111111',
        fechaTexto: 'Sábado 12 de diciembre',
        horaLlegada: '15:30',
        lugar: 'Salón Los Álamos',
        direccion: 'Av. Amazonas y 10 de Agosto',
        articulos: ['50 Sillas Tiffany', '2 Carpas × 3 días'],
        notas: 'Llevar extensiones · Hora: 17:00',
        pendientes: ['Montaje'],
      );
      final m = ind.mensaje();
      expect(m, contains('Cliente: Ana Vera'));
      expect(m, contains('Teléfono: +593991111111'));
      expect(m, contains('Hora de llegada: 15:30'));
      expect(m, contains('https://www.google.com/maps/search/?api=1&query=Av.+Amazonas+y+10+de+Agosto%2C+Sal%C3%B3n+Los+%C3%81lamos'));
      expect(m, contains('• 2 Carpas × 3 días'));
      expect(m, contains('Llevar extensiones'));
      expect(m, isNot(contains('Hora: 17:00')), reason: 'la hora del asistente no se duplica en las notas');
      expect(m, contains('☐ Montaje'));
      expect(m, isNot(contains(r'$')));
      expect(
        IndicacionesAyudante.enlaceMapa(latitud: -0.69, longitud: -80.09),
        'https://www.google.com/maps/search/?api=1&query=-0.69%2C-80.09',
      );
      expect(IndicacionesAyudante.enlaceMapa(direccion: '  '), isNull);
    });
  });

  group('Asistente: Caja del mes (RN-07)', () {
    ContextoVoz ctx({bool protegidas = false, EstadoCaja? caja}) => ContextoVoz(
          hoy: hoy,
          ahora: DateTime.utc(2026, 12, 5, 15),
          caja: caja ?? const EstadoCaja(topeCentavos: 50000, gastadoCentavos: 42000, porCategoria: {TiposGasto.ayudante: 42000}),
          finanzasProtegidas: protegidas,
        );

    test('clasifica sin romper el presupuesto rápido ni los gastos', () {
      TipoIntencion tipo(String f) => AnalizadorIntenciones.analizar(f, hoy).tipo;
      expect(tipo('Fija el presupuesto del mes en 500 dólares'), TipoIntencion.ajustarCaja);
      expect(tipo('sube el tope a 600'), TipoIntencion.ajustarCaja);
      expect(tipo('¿Cómo va la caja del mes?'), TipoIntencion.consultarCaja);
      expect(tipo('¿Cuánto me queda del presupuesto?'), TipoIntencion.consultarCaja);
      expect(tipo('presupuesto de 50 platos a 10 dólares'), TipoIntencion.presupuesto);
      expect(tipo('Gasté 20 dólares en hielo'), TipoIntencion.registrarGasto);
      expect(AnalizadorIntenciones.analizar('Fija el presupuesto del mes en 500 dólares', hoy).montoCentavos, 50000);
    });

    test('ajustar muestra la tarjeta y solo entrega la acción al confirmar', () {
      final a = Asistente(() => ctx());
      final r = a.procesar('Fija el presupuesto del mes en 600 dólares');
      expect(r, isA<RespuestaConfirmacion>());
      final accion = (r as RespuestaConfirmacion).accion as AjustarTope;
      expect(accion.topeCentavos, 60000);
      expect(accion.filas, contains(('Antes', r'$500,00')));
      final c = a.procesar('sí, confirmar');
      expect(c, isA<RespuestaEjecutar>());
      expect(((c as RespuestaEjecutar).confirmada.accion as AjustarTope).topeCentavos, 60000);
    });

    test('sin monto lo pregunta; cancelar no guarda', () {
      final a = Asistente(() => ctx());
      expect(a.procesar('cambia el presupuesto mensual'), isA<RespuestaPregunta>());
      expect(a.procesar('450 dólares'), isA<RespuestaConfirmacion>());
      expect(a.procesar('cancelar'), isA<RespuestaInfo>());
      expect(a.pendiente, isNull);
    });

    test('consulta con desglose y alerta; respeta finanzas protegidas', () {
      final r = Asistente(() => ctx()).procesar('¿cómo va la caja del mes?') as RespuestaInfo;
      expect(r.texto, contains(r'Te quedan $80,00'));
      expect(r.texto, contains('80 %'));
      expect(r.lineas, [r'Pago de ayudantes: $420,00']);
      final p = Asistente(() => ctx(protegidas: true));
      expect(p.procesar('¿cómo va la caja del mes?').texto, contains('protegidas'));
      expect(p.procesar('fija el tope en 500'), isA<RespuestaInfo>());
      expect(p.procesar('¿cuánto gané este mes?').texto, contains('protegidas'));
    });
  });

  group('Bloqueo con huella o PIN', () {
    late AlmacenFalso almacen;
    late BioFalso bio;
    ProviderContainer contenedor() => ProviderContainer(overrides: [
          proveedorAlmacenOperacion.overrideWithValue(almacen),
          proveedorServicioBiometrico.overrideWithValue(bio),
        ]);

    setUp(() {
      almacen = AlmacenFalso();
      bio = BioFalso(ResultadoBloqueo.aprobado);
    });

    test('activar exige confirmar la identidad; si se cancela no se guarda', () async {
      final c = contenedor();
      addTearDown(c.dispose);
      c.read(proveedorSeguridad('uid-a'));
      await Future<void>.delayed(Duration.zero);
      bio.resultado = ResultadoBloqueo.cancelado;
      expect(await c.read(proveedorSeguridad('uid-a').notifier).cambiar(bloqueoApp: true), isNotNull);
      expect(almacen.seguridad['uid-a'], isNull);
      bio.resultado = ResultadoBloqueo.aprobado;
      expect(await c.read(proveedorSeguridad('uid-a').notifier).cambiar(bloqueoFinanzas: true), isNull);
      expect(almacen.seguridad['uid-a']!.bloqueoFinanzas, isTrue);
      expect(almacen.seguridad['uid-b'], isNull, reason: 'la preferencia es por usuario');
    });

    test('se cierra al volver de segundo plano y se abre con huella', () async {
      almacen.seguridad['uid-a'] = const PreferenciasSeguridad(bloqueoApp: true, bloqueoFinanzas: true);
      final c = contenedor();
      addTearDown(c.dispose);
      expect(c.read(proveedorSeguridad('uid-a')).appBloqueada, isTrue, reason: 'mientras carga no muestra datos');
      await Future<void>.delayed(Duration.zero);
      expect(c.read(proveedorSeguridad('uid-a')).appBloqueada, isTrue);
      expect(await c.read(proveedorSeguridad('uid-a').notifier).desbloquear(finanzas: false), isNull);
      expect(c.read(proveedorSeguridad('uid-a')).finanzasBloqueadas, isFalse);
      c.read(proveedorSeguridad('uid-a').notifier).cerrar();
      expect(c.read(proveedorSeguridad('uid-a')).appBloqueada, isTrue);
      expect(c.read(proveedorSeguridad('')).appBloqueada, isFalse, reason: 'sin sesión no hay candado');
    });
  });

  group('Pantallas', () {
    late AlmacenFalso almacen;
    late BioFalso bio;
    late _ConSesion auth;

    setUp(() {
      almacen = AlmacenFalso();
      bio = BioFalso(ResultadoBloqueo.cancelado);
      auth = _ConSesion();
    });

    Widget marco(Widget hijo, {GastosFalso? gastos, SalidaTextoFalsa? salida}) => ProviderScope(
          overrides: [
            proveedorAlmacenOperacion.overrideWithValue(almacen),
            proveedorServicioBiometrico.overrideWithValue(bio),
            proveedorAutenticacionRepositorio.overrideWithValue(auth),
            proveedorGastosRepositorio.overrideWithValue(gastos ?? GastosFalso()),
            proveedorSalidaTexto.overrideWithValue(salida ?? SalidaTextoFalsa()),
          ],
          child: MaterialApp(theme: TemaEventa.claro, home: hijo),
        );

    testWidgets('Caja compacta de Inicio: una fila con el disponible y el detalle en hoja inferior', (tester) async {
      almacen.topes['uid-a'] = 50000;
      final gastos = GastosFalso({'e1': [gasto('g1', TiposGasto.transporte, 12000)]});
      await tester.pumpWidget(marco(
        Scaffold(body: TarjetaCajaMes(eventos: [evento()], hoy: hoy, compacta: true)),
        gastos: gastos,
      ));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('caja-mes')), findsNothing);
      expect(tester.widget<Text>(find.byKey(const ValueKey('caja-resumen'))).data, r'Disponible $380,00');
      expect(find.text('Ver detalle'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('caja-fila')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('caja-hoja')), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(const ValueKey('caja-disponible'))).data, r'$380,00');
      expect(find.byKey(const ValueKey('caja-ajustar')), findsOneWidget);
      expect(find.text('Pasajes y fletes'), findsOneWidget);
    });

    testWidgets('Hoja de ruta: la hora se elige en el reloj de 24 h o se escribe con ":" automático', (tester) async {
      await tester.pumpWidget(marco(
        PantallaHojaRuta(evento: evento(notas: 'Hora: 17:00'), telefonoCliente: '', nombreNegocio: 'Fiestas Chone'),
      ));
      await tester.pumpAndSettle();
      final campo = find.byKey(const ValueKey('ruta-hora'));
      // Tocar el campo abre el reloj nativo con la hora actual de la hoja.
      await tester.tap(campo);
      await tester.pumpAndSettle();
      expect(find.byType(TimePickerDialog), findsOneWidget);
      await tester.tap(find.text('Listo'));
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(campo).controller!.text, '17:00');

      // "Escribir": cierra el reloj y deja escribir; "0930" → "09:30".
      await tester.tap(campo);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Escribir'));
      await tester.pumpAndSettle();
      expect(find.byType(TimePickerDialog), findsNothing);
      expect(tester.widget<TextField>(campo).keyboardType, TextInputType.datetime);
      await tester.enterText(campo, '0930');
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(campo).controller!.text, '09:30');
      expect(almacen.hojas['uid-a/e1']!.horaLlegada, '09:30');
    });

    testWidgets('Caja del mes: fija el tope y alerta en Coral al pasar el 80 %', (tester) async {
      final gastos = GastosFalso({
        'e1': [gasto('g1', TiposGasto.dano, 30000), gasto('g2', TiposGasto.transporte, 12000)],
      });
      await tester.pumpWidget(marco(
        Scaffold(body: SingleChildScrollView(child: TarjetaCajaMes(eventos: [evento()], hoy: hoy))),
        gastos: gastos,
      ));
      await tester.pumpAndSettle();
      expect(find.text('Fijar tope del mes'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('caja-fijar')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('caja-campo-tope')), '500');
      await tester.tap(find.byKey(const ValueKey('caja-guardar-tope')));
      await tester.pumpAndSettle();
      expect(almacen.topes['uid-a'], 50000);
      expect(tester.widget<Text>(find.byKey(const ValueKey('caja-gastado'))).data, r'$420,00');
      expect(tester.widget<Text>(find.byKey(const ValueKey('caja-disponible'))).data, r'$80,00');
      expect(find.byKey(const ValueKey('caja-alerta')), findsOneWidget);
      expect(find.text('Reposición de mobiliario'), findsOneWidget);
      expect(find.text('Pasajes y fletes'), findsOneWidget);
    });

    testWidgets('Hoja de ruta: checklist con progreso e indicaciones sin precios', (tester) async {
      final salida = SalidaTextoFalsa();
      await tester.pumpWidget(marco(
        PantallaHojaRuta(evento: evento(notas: 'Hora: 17:00'), telefonoCliente: '+593991111111', nombreNegocio: 'Fiestas Chone'),
        salida: salida,
      ));
      await tester.pumpAndSettle();
      expect(find.text('Sin tareas todavía'), findsOneWidget);
      expect(tester.widget<TextField>(find.byKey(const ValueKey('ruta-hora'))).controller!.text, '17:00');
      await tester.tap(find.byKey(const ValueKey('ruta-sugeridas')));
      await tester.pumpAndSettle();
      final total = almacen.hojas['uid-a/e1']!.tareas.length;
      expect(total, 5);
      await tester.tap(find.byKey(const ValueKey('ruta-tarea-0')));
      await tester.pumpAndSettle();
      expect(tester.widget<Text>(find.byKey(const ValueKey('ruta-progreso'))).data, '1 de 5 listas (20 %)');
      expect(almacen.hojas['uid-a/e1']!.hechas, 1);
      await tester.tap(find.byKey(const ValueKey('ruta-enviar')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('ruta-compartir')));
      await tester.pumpAndSettle();
      final texto = salida.enviado!;
      expect(texto, contains('Ana Vera'));
      expect(texto, contains('+593991111111'));
      expect(texto, contains('https://www.google.com/maps/search/?api=1&query='));
      expect(texto, contains('50 Sillas Tiffany'));
      for (final prohibido in [r'$', '3,50', '449,50', '200,00', 'Total', 'Pagado', 'Saldo', 'Ganancia']) {
        expect(texto, isNot(contains(prohibido)), reason: 'no debe incluir "$prohibido"');
      }
    });

    testWidgets('Candado: sin huella no muestra la app; al aprobar sí', (tester) async {
      almacen.seguridad['uid-a'] = const PreferenciasSeguridad(bloqueoApp: true);
      await tester.pumpWidget(marco(const CandadoApp(child: Text('contenido privado'))));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('candado-app')), findsOneWidget);
      expect(find.text('contenido privado'), findsNothing);
      expect(bio.pedidos, 1, reason: 'pide la huella al abrir');
      bio.resultado = ResultadoBloqueo.aprobado;
      await tester.tap(find.byKey(const ValueKey('candado-desbloquear')));
      await tester.pumpAndSettle();
      expect(find.text('contenido privado'), findsOneWidget);
    });

    testWidgets('Candado de finanzas oculta las cifras hasta confirmar', (tester) async {
      almacen.seguridad['uid-a'] = const PreferenciasSeguridad(bloqueoFinanzas: true);
      await tester.pumpWidget(marco(const Scaffold(body: CandadoFinanzas(child: Text(r'$1.000,00')))));
      await tester.pumpAndSettle();
      expect(find.text(r'$1.000,00'), findsNothing);
      bio.resultado = ResultadoBloqueo.aprobado;
      await tester.tap(find.byKey(const ValueKey('candado-finanzas-abrir')));
      await tester.pumpAndSettle();
      expect(find.text(r'$1.000,00'), findsOneWidget);
    });

    testWidgets('Acerca de y pie del login muestran la autoría', (tester) async {
      await tester.pumpWidget(marco(const PantallaAcercaDe()));
      await tester.pumpAndSettle();
      expect(tester.widget<Text>(find.byKey(const ValueKey('acerca-version'))).data, 'v1.0');
      expect(tester.widget<Text>(find.byKey(const ValueKey('acerca-autora'))).data, 'Fernanda Macias');
      expect(find.text('© 2026 EventaFlex. Todos los derechos reservados.'), findsOneWidget);
      await tester.pumpWidget(marco(const MarcoAutenticacion(titulo: 'Inicia sesión', descripcion: 'd', child: SizedBox())));
      await tester.pumpAndSettle();
      expect(find.text(InfoApp.pieAcceso), findsOneWidget);
      expect(InfoApp.pieAcceso, 'EventaFlex © 2026');
    });
  });

  test('el tope y la hoja de ruta quedan separados por usuario', () async {
    final a = AlmacenFalso();
    await a.guardarTope('uid-a', 50000);
    await a.guardarHoja('uid-a', 'e1', const HojaRuta(tareas: [TareaRuta('Montaje')]));
    expect(await a.leerTope('uid-b'), 0);
    expect((await a.leerHoja('uid-b', 'e1')).tareas, isEmpty);
  });
}
