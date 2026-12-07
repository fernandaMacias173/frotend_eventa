import 'package:eventaflex/core/utilidades/fechas.dart';
import 'package:eventaflex/logica/asistente/asistente.dart';
import 'package:eventaflex/logica/asistente/fechas_voz.dart';
import 'package:eventaflex/logica/asistente/intenciones.dart';
import 'package:eventaflex/logica/asistente/presupuesto_voz.dart';
import 'package:eventaflex/logica/asistente/texto_voz.dart';
import 'package:eventaflex/logica/cotizacion.dart';
import 'package:eventaflex/logica/finanzas.dart';
import 'package:flutter_test/flutter_test.dart';

/// Sábado 5 de diciembre de 2026, 10:00 en Ecuador.
const hoy = '2026-12-05';
final ahora = DateTime.utc(2026, 12, 5, 15);

FechaHoraVoz f(String frase) => FechasVoz.extraer(TextoVoz.normalizar(frase), hoy);
Intencion i(String frase) => AnalizadorIntenciones.analizar(frase, hoy);

ProductoVoz producto(String id, String nombre, int precio, {List<Map<String, dynamic>> descuentos = const []}) =>
    ProductoVoz(LineaCotizacion(
      inventarioId: id, nombre: nombre, precioUnitarioCentavos: precio, descuentosVolumen: descuentos,
    ));

ContextoVoz contexto({ResumenMes? resumen}) => ContextoVoz(
      hoy: hoy,
      ahora: ahora,
      clientes: const [
        ClienteVoz(id: 'ana', nombre: 'Ana Vera', whatsapp: '+593991111111', correo: 'ana@correo.ec'),
        ClienteVoz(id: 'luis', nombre: 'Luis Mora', whatsapp: '0992222222'),
        ClienteVoz(id: 'luisa', nombre: 'Luisa Mora'),
      ],
      eventos: const [
        EventoVoz(id: 'e1', clienteId: 'ana', clienteNombre: 'Ana Vera', fechaClave: '2026-12-12',
            estado: EstadosEvento.reservaParcial, totalCentavos: 50000, pagadoCentavos: 20000),
        EventoVoz(id: 'e2', clienteId: 'luis', clienteNombre: 'Luis Mora', fechaClave: '2026-12-08',
            estado: EstadosEvento.confirmado, totalCentavos: 30000, pagadoCentavos: 30000),
        EventoVoz(id: 'e3', clienteId: 'ana', clienteNombre: 'Ana Vera', fechaClave: '2026-12-20',
            estado: EstadosEvento.borrador, totalCentavos: 10000),
      ],
      productos: [
        producto('platos', 'Platos de porcelana', 100),
        producto('mesa', 'Mesa redonda', 1500),
        producto('silla', 'Silla Tiffany', 300, descuentos: [{'desdeCantidad': 50, 'porcentaje': 10}]),
        producto('silla2', 'Silla plegable', 150),
      ],
      resumenMes: resumen,
    );

void main() {
  group('Texto y números dictados', () {
    test('normaliza tildes, signos y números en palabras', () {
      expect(TextoVoz.normalizar('¡Agéndame una boda el Sábado!'), 'agendame una boda el sabado');
      expect(TextoVoz.normalizar('cincuenta platos a diez dólares'), '50 platos a 10 dolares');
      expect(TextoVoz.normalizar('treinta y cinco sillas'), '35 sillas');
      expect(TextoVoz.normalizar('ciento veinte vasos y dos mil quinientos'), '120 vasos y 2500');
      expect(TextoVoz.normalizar('un evento para una clienta'), 'un evento para una clienta');
      expect(TextoVoz.normalizar('cuesta 10,50.'), 'cuesta 10,50');
    });
  });

  group('Fechas y horas relativas (Ecuador)', () {
    test('hoy, mañana, pasado mañana y "en N días"', () {
      expect(f('hoy').fechaClave, '2026-12-05');
      expect(f('mañana').fechaClave, '2026-12-06');
      expect(f('pasado mañana').fechaClave, '2026-12-07');
      expect(f('en 3 días').fechaClave, '2026-12-08');
      expect(f('dentro de una semana').fechaClave, '2026-12-12');
    });

    test('días de la semana: "este", "el" y "próximo"', () {
      expect(f('el martes').fechaClave, '2026-12-08');
      expect(f('este viernes').fechaClave, '2026-12-11');
      expect(f('el sábado').fechaClave, '2026-12-05');
      expect(f('el próximo sábado').fechaClave, '2026-12-12');
      expect(f('el sábado que viene').fechaClave, '2026-12-12');
      expect(f('el miércoles').fechaClave, '2026-12-09');
    });

    test('fechas con número: "el 15", "20 de enero", "24/12"', () {
      expect(f('el 15').fechaClave, '2026-12-15');
      expect(f('el 3').fechaClave, '2027-01-03');
      expect(f('el 20 de enero').fechaClave, '2027-01-20');
      expect(f('24/12').fechaClave, '2026-12-24');
      expect(f('el 31 de febrero').fechaClave, isNull);
    });

    test('horas: tarde, mañana, minutos, mediodía y ambigüedad', () {
      final a = f('mañana a las 5 de la tarde');
      expect((a.fechaClave, a.hora, a.minuto, a.horaAmbigua), ('2026-12-06', 17, 0, false));
      final b = f('el lunes a las 9 de la mañana');
      expect((b.fechaClave, b.hora), ('2026-12-07', 9));
      expect((f('a las 3 y media de la tarde').hora, f('a las 3 y media de la tarde').minuto), (15, 30));
      expect((f('a las 15:45').hora, f('a las 15:45').minuto), (15, 45));
      expect(f('al mediodía').hora, 12);
      expect(f('a las 8').horaAmbigua, isFalse);
      expect(f('a las 3').horaAmbigua, isTrue);
      expect(FechasVoz.aclararHora(3, 'de la tarde'), 15);
      expect(FechasVoz.aclararHora(3, 'de la manana'), 3);
    });

    test('"de la mañana" no se confunde con el día de mañana', () {
      final r = f('el martes a las 10 de la mañana');
      expect((r.fechaClave, r.hora), ('2026-12-08', 10));
    });

    test('un evento a las 23:30 del 15 queda en el 15 (fechaClave de Ecuador)', () {
      final r = f('el 15 a las 23:30');
      final instante = Fechas.instanteEcuador(r.fechaClave!, r.hora!, r.minuto);
      expect(Fechas.fechaClave(instante), '2026-12-15');
    });
  });

  group('Presupuesto por lenguaje natural', () {
    test('"50 platos a 10 dólares y 5 mesas a 15 dólares"', () {
      final l = PresupuestoVoz.extraer(TextoVoz.normalizar('Calcula 50 platos a 10 dólares y 5 mesas a 15 dólares'));
      expect([for (final x in l) (x.cantidad, x.producto, x.precioCentavos, x.subtotalCentavos)], [
        (50, 'platos', 1000, 50000),
        (5, 'mesas', 1500, 7500),
      ]);
      expect(PresupuestoVoz.total(l), 57500);
    });

    test('decimales, "con centavos", "cada uno", números en palabras y comas', () {
      final l = PresupuestoVoz.extraer(TextoVoz.normalizar(
        'veinte sillas a 2,50 cada una, 3 manteles a 4 dólares con 25 centavos y 10 vasos de vidrio a 0.80',
      ));
      expect([for (final x in l) (x.cantidad, x.producto, x.precioCentavos)], [
        (20, 'sillas', 250),
        (3, 'manteles', 425),
        (10, 'vasos de vidrio', 80),
      ]);
      expect(PresupuestoVoz.total(l), 5000 + 1275 + 800);
    });

    test('líneas sin precio se conservan para buscar en el catálogo', () {
      final l = PresupuestoVoz.extraer(TextoVoz.normalizar('cotiza 20 sillas tiffany y 2 mesas redondas'));
      expect([for (final x in l) (x.cantidad, x.producto, x.precioCentavos)], [(20, 'sillas tiffany', null), (2, 'mesas redondas', null)]);
    });

    test('búsqueda en el catálogo por singular y palabras sueltas', () {
      final productos = contexto().productos;
      expect(BuscadorVoz.buscar('mesas redondas', productos, (p) => p.nombre).map((p) => p.id), ['mesa']);
      expect(BuscadorVoz.buscar('sillas', productos, (p) => p.nombre).map((p) => p.id), ['silla', 'silla2']);
      expect(BuscadorVoz.buscar('globos', productos, (p) => p.nombre), isEmpty);
    });
  });

  group('Analizador de intenciones', () {
    test('clasifica cada flujo', () {
      final casos = {
        'Agenda un evento para Ana Vera el sábado': TipoIntencion.agendarEvento,
        'Recuérdame comprar hielo mañana a las 9': TipoIntencion.crearRecordatorio,
        'Gasté 20 dólares en hielo': TipoIntencion.registrarGasto,
        '50 platos a 10 dólares y 5 mesas a 15 dólares': TipoIntencion.presupuesto,
        'Cotiza 20 sillas para Ana': TipoIntencion.presupuesto,
        '¿Qué eventos tengo esta semana?': TipoIntencion.consultarProximos,
        '¿Cuánto me deben?': TipoIntencion.consultarPorCobrar,
        '¿Cuánto debe Ana Vera?': TipoIntencion.consultarDeudaCliente,
        '¿Cuánto gané este mes?': TipoIntencion.consultarGanancia,
        'Busca el teléfono de Luis': TipoIntencion.buscarContacto,
        'Sí, confirmar': TipoIntencion.confirmar,
        'Confirmar y guardar': TipoIntencion.confirmar,
        'Cancelar': TipoIntencion.cancelar,
        'qué tal el clima': TipoIntencion.desconocido,
      };
      for (final MapEntry(key: frase, value: tipo) in casos.entries) {
        expect(i(frase).tipo, tipo, reason: frase);
      }
    });

    test('extrae título, cliente, fecha y hora de un evento', () {
      final a = i('Agenda la boda para Ana Vera el próximo sábado a las 5 de la tarde');
      expect((a.concepto, a.sujeto, a.fecha.fechaClave, a.fecha.hora), ('Boda', 'ana vera', '2026-12-12', 17));
      final b = i('Guarda en la agenda el cumpleaños de Luis el 15');
      expect((b.concepto, b.sujeto, b.fecha.fechaClave), ('Cumpleanos', 'luis', '2026-12-15'));
    });

    test('extrae el recordatorio completo', () {
      final r = i('Recuérdame comprar flores para Ana mañana a las 9 de la mañana');
      expect((r.concepto, r.fecha.fechaClave, r.fecha.hora), ('Comprar flores para ana', '2026-12-06', 9));
    });

    test('extrae monto, concepto, evento y tipo de un gasto', () {
      final g = i('Gasté 20 dólares con 50 en hielo para el evento de Ana');
      expect((g.montoCentavos, g.concepto, g.sujeto), (2050, 'Hielo', 'ana'));
      expect(AnalizadorIntenciones.tipoGasto(g.texto), 'insumo');
      final c = i('Compré 3 bolsas de hielo por 12 dólares');
      expect(c.montoCentavos, 1200);
      final t = i('Pagué 15 dólares de taxi');
      expect(AnalizadorIntenciones.tipoGasto(t.texto), 'transporte');
      final a = i('Le pagué a Pedro 30 dólares');
      expect((a.nombreAyudante, a.montoCentavos), ('Pedro', 3000));
      expect(AnalizadorIntenciones.tipoGasto(a.texto, hayAyudante: true), 'ayudante');
    });
  });

  group('Asistente: preguntas, elecciones y confirmación', () {
    late Asistente asistente;
    var resumen = const ResumenMes(cobradoCentavos: 80000, gastosCentavos: 12550, eventos: 2, porCobrarCentavos: 30000);
    setUp(() => asistente = Asistente(() => contexto(resumen: resumen)));

    test('agendar sin fecha pregunta la fecha antes de la tarjeta', () {
      final r1 = asistente.procesar('Agenda un evento para Ana Vera');
      expect(r1, isA<RespuestaPregunta>());
      expect(r1.texto, '¿Para qué fecha es el evento de Ana Vera?');
      expect(asistente.pendiente, isNull);
      final r2 = asistente.procesar('el próximo sábado a las 5 de la tarde');
      expect(r2, isA<RespuestaConfirmacion>());
      final e = asistente.pendiente! as NuevoEvento;
      expect((e.clienteId, e.fechaClave, e.horaTexto, e.notas), ('ana', '2026-12-12', '17:00', 'Hora: 17:00'));
      expect(e.lineas, isEmpty);
      expect(e.filas.map((f) => f.$1), ['Acción', 'Cliente', 'Concepto', 'Fecha/Hora', 'Monto']);
    });

    test('cliente ambiguo: pide elegir; se puede decir el nombre', () {
      final r = asistente.procesar('Agenda un evento para Mora mañana');
      expect(r, isA<RespuestaEleccion>());
      expect((r as RespuestaEleccion).opciones.map((o) => o.etiqueta), ['Luis Mora', 'Luisa Mora']);
      final r2 = asistente.procesar('Luisa');
      expect(r2, isA<RespuestaConfirmacion>());
      expect((asistente.pendiente! as NuevoEvento).clienteNombre, 'Luisa Mora');
    });

    test('cliente inexistente: ofrece registrarlo o acepta otro nombre (v2.22)', () {
      final r = asistente.procesar('Agenda un evento para Pedro Páramo el lunes');
      expect(r.texto, startsWith('Pedro Páramo no está en tus clientes. ¿Lo registro como cliente nuevo?'));
      expect(asistente.procesar('Ana').runtimeType, RespuestaConfirmacion);
      expect((asistente.pendiente! as NuevoEvento).fechaClave, '2026-12-07');
    });

    test('hora ambigua se aclara; fecha pasada se vuelve a pedir', () {
      expect(asistente.procesar('Recuérdame llamar al proveedor hoy a las 3').texto, '¿A las 3 de la mañana o de la tarde?');
      expect(asistente.procesar('de la tarde'), isA<RespuestaConfirmacion>());
      expect((asistente.pendiente! as NuevoRecordatorio).fechaHora, DateTime.utc(2026, 12, 5, 20));
      asistente.cancelar();
      expect(asistente.procesar('Recuérdame cobrar a Ana hoy a las 8 de la mañana').texto, contains('ya pasaron'));
    });

    test('recordatorio sin hora la pregunta', () {
      expect(asistente.procesar('Recuérdame comprar insumos el lunes').texto, '¿A qué hora te lo recuerdo?');
      expect(asistente.procesar('9 de la mañana'), isA<RespuestaConfirmacion>());
      final r = asistente.pendiente! as NuevoRecordatorio;
      expect((r.titulo, r.fechaHora), ('Comprar insumos', DateTime.utc(2026, 12, 7, 14)));
    });

    test('gasto: solo eventos en Reserva parcial o Confirmado; pide monto si falta', () {
      final r = asistente.procesar('Anota un gasto de hielo');
      expect(r, isA<RespuestaEleccion>());
      // e3 es Borrador: no admite gastos.
      expect((r as RespuestaEleccion).opciones.map((o) => o.id), ['e2', 'e1']);
      expect(asistente.elegir('e1').texto, '¿De cuánto fue el gasto?');
      expect(asistente.procesar('12 dólares con 50'), isA<RespuestaConfirmacion>());
      final g = asistente.pendiente! as NuevoGasto;
      expect((g.eventoId, g.concepto, g.tipo, g.montoCentavos), ('e1', 'Hielo', 'insumo', 1250));
      expect(g.filas.last, ('Monto', r'$12,50'));
    });

    test('gasto con cliente del evento va directo a la tarjeta', () {
      final r = asistente.procesar('Gasté 20 dólares en taxi para el evento de Luis');
      expect(r, isA<RespuestaConfirmacion>());
      expect(((asistente.pendiente! as NuevoGasto).eventoId, (asistente.pendiente! as NuevoGasto).tipo), ('e2', 'transporte'));
    });

    test('presupuesto rápido: subtotales y total exactos; no guarda nada', () {
      final r = asistente.procesar('50 platos a 10 dólares y 5 mesas a 15 dólares') as RespuestaInfo;
      expect(r.texto, r'El total es $575,00.');
      expect(r.lineas, [r'50 × Platos a $10,00 = $500,00', r'5 × Mesas a $15,00 = $75,00']);
      expect(r.ofreceBorrador, isTrue);
      expect(asistente.pendiente, isNull);
    });

    test('presupuesto sin precio toma el del catálogo', () {
      final r = asistente.procesar('cuánto sale 2 mesas redondas') as RespuestaInfo;
      expect(r.lineas.single, r'2 × Mesas redondas a $15,00 = $30,00 (precio del catálogo)');
    });

    test('borrador desde presupuesto: catálogo, elección de producto, cliente y fecha', () {
      asistente.procesar('cotiza 60 sillas a 2 dólares y 5 platos a 1 dólar para Ana Vera');
      final r1 = asistente.crearBorrador();
      expect(r1, isA<RespuestaEleccion>());
      expect((r1 as RespuestaEleccion).opciones.map((o) => o.id), ['silla', 'silla2']);
      expect(asistente.elegir('silla').texto, '¿Para qué fecha es el evento de Ana Vera?');
      expect(asistente.procesar('el 20 de diciembre'), isA<RespuestaConfirmacion>());
      final e = asistente.pendiente! as NuevoEvento;
      expect([for (final l in e.lineas) (l.inventarioId, l.cantidad, l.precioUnitarioCentavos)], [('silla', 60, 300), ('platos', 5, 100)]);
      // Precio del catálogo con descuento por volumen (10 % desde 50): 60 × 3,00 − 10 % + 5,00.
      expect(e.totalCentavos, 16200 + 500);
      expect(e.accion, 'Crear borrador de cotización');
    });

    test('borrador con producto fuera del catálogo no avanza', () {
      asistente.procesar('20 globos a 1 dólar');
      expect(asistente.crearBorrador().texto, startsWith('No están en tu catálogo: globos.'));
      expect(asistente.pendiente, isNull);
    });

    test('consultas: próximos eventos, por cobrar, deuda, ganancia y contacto', () {
      final p = asistente.procesar('¿Qué eventos tengo?') as RespuestaInfo;
      expect(p.texto, 'Tienes 2 eventos en los próximos 7 días.');
      expect(p.lineas.first, 'Martes 8 de diciembre · Luis Mora · Confirmada');
      expect(asistente.procesar('¿Cuánto me deben?').texto, r'Tienes $300,00 por cobrar.');
      expect(asistente.procesar('¿Cuánto debe Ana Vera?').texto, r'Ana Vera te debe $300,00.');
      expect(asistente.procesar('¿Cuánto debe Luis Mora?').texto, 'Luis Mora no tiene saldos pendientes.');
      expect(asistente.procesar('¿Cuánto gané este mes?').texto, r'Tu ganancia neta de diciembre es $674,50.');
      final c = asistente.procesar('teléfono de Ana') as RespuestaInfo;
      expect(c.lineas, ['WhatsApp: +593991111111', 'Correo: ana@correo.ec']);
      resumen = const ResumenMes(cobradoCentavos: 0, gastosCentavos: 0, eventos: 0, porCobrarCentavos: 0);
      expect(asistente.procesar('frase sin sentido').texto, startsWith('Todavía no sé cómo ayudarte con "frase sin sentido"'));
    });
  });

  group('Bloqueo de escritura sin confirmación (RN-07)', () {
    late Asistente asistente;
    setUp(() => asistente = Asistente(contexto));

    test('sin tarjeta pendiente no hay permiso de escritura', () {
      expect(asistente.confirmar(), isNull);
      expect(asistente.procesar('sí, confirmar').texto, 'No hay nada pendiente por confirmar.');
    });

    test('procesar nunca entrega permiso hasta la confirmación explícita', () {
      final respuestas = [
        asistente.procesar('Agenda un evento para Ana Vera'),
        asistente.procesar('mañana'),
      ];
      expect(respuestas.whereType<RespuestaEjecutar>(), isEmpty);
      expect(asistente.pendiente, isA<NuevoEvento>());
      final r = asistente.procesar('Sí, confirmar');
      expect(r, isA<RespuestaEjecutar>());
      expect((r as RespuestaEjecutar).confirmada.accion, isA<NuevoEvento>());
      // El permiso se usa una sola vez.
      expect(asistente.pendiente, isNull);
      expect(asistente.confirmar(), isNull);
    });

    test('"Cancelar" o una corrección descartan la tarjeta', () {
      asistente.procesar('Recuérdame comprar hielo mañana a las 9 de la mañana');
      expect(asistente.pendiente, isNotNull);
      expect(asistente.procesar('cancelar').texto, startsWith('Listo, no guardé nada'));
      expect(asistente.confirmar(), isNull);

      asistente.procesar('Recuérdame comprar hielo mañana a las 9 de la mañana');
      asistente.procesar('Recuérdame comprar flores mañana a las 10 de la mañana');
      expect((asistente.pendiente! as NuevoRecordatorio).titulo, 'Comprar flores');
    });

    test('mientras falta un dato, "sí" no confirma nada', () {
      asistente.procesar('Agenda un evento para Ana Vera');
      final r = asistente.procesar('sí');
      expect(r, isA<RespuestaPregunta>());
      expect(asistente.confirmar(), isNull);
    });
  });
}
