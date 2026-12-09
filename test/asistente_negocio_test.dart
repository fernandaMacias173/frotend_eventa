import 'package:eventaflex/logica/asistente/asistente.dart';
import 'package:eventaflex/logica/asistente/intenciones.dart';
import 'package:eventaflex/logica/asistente/presupuesto_voz.dart';
import 'package:eventaflex/logica/asistente/texto_voz.dart';
import 'package:eventaflex/logica/cotizacion.dart';
import 'package:eventaflex/logica/finanzas.dart';
import 'package:flutter_test/flutter_test.dart';

import 'asistente_test.dart' show ahora, hoy, i;

/// Consultas y registros con los datos guardados del negocio (F13, DERCAS
/// 19.6, v2.22). Hoy es sábado 5 de diciembre de 2026.
const _silla = LineaCotizacion(inventarioId: 'silla', nombre: 'Silla Tiffany', precioUnitarioCentavos: 300, control: 'stock');
const _mesa = LineaCotizacion(inventarioId: 'mesa', nombre: 'Mesa redonda', precioUnitarioCentavos: 1500, control: 'stock');
const _pastel = LineaCotizacion(inventarioId: 'pastel', nombre: 'Pastel de boda', precioUnitarioCentavos: 8000, control: 'produccion');

ContextoVoz negocio({bool protegidas = false, List<EventoVoz>? eventos, List<ArticuloVoz>? inventario}) => ContextoVoz(
      hoy: hoy,
      ahora: ahora,
      clientes: const [
        ClienteVoz(id: 'ana', nombre: 'Ana Vera', whatsapp: '+593991111111', correo: 'ana@correo.ec', categoria: 'vip'),
        ClienteVoz(id: 'luis', nombre: 'Luis Mora', whatsapp: '+593992222222', categoria: 'recurrente'),
        ClienteVoz(id: 'rosa', nombre: 'Rosa Paz', whatsapp: '+593993333333'),
      ],
      eventos: eventos ??
          [
            // Mañana: Ana con 30 de 100 sillas (Reserva parcial).
            EventoVoz(
              id: 'e1', clienteId: 'ana', clienteNombre: 'Ana Vera', fechaClave: '2026-12-06',
              estado: EstadosEvento.reservaParcial, totalCentavos: 9000, pagadoCentavos: 3000,
              lineas: [_silla.con(cantidad: 30)],
              pagos: const [MovimientoVoz('2026-12-05', 3000)],
            ),
            // Martes 8: Luis con todas las mesas (día lleno).
            EventoVoz(
              id: 'e2', clienteId: 'luis', clienteNombre: 'Luis Mora', fechaClave: '2026-12-08',
              estado: EstadosEvento.confirmado, totalCentavos: 30000, pagadoCentavos: 30000,
              lineas: [_mesa.con(cantidad: 20)],
              pagos: const [MovimientoVoz('2026-12-01', 30000)],
            ),
            // Domingo 20: borrador de Rosa (no bloquea).
            EventoVoz(
              id: 'e3', clienteId: 'rosa', clienteNombre: 'Rosa Paz', fechaClave: '2026-12-20',
              estado: EstadosEvento.borrador, totalCentavos: 12000, lineas: [_silla.con(cantidad: 90)],
            ),
          ],
      productos: [ProductoVoz(_silla), ProductoVoz(_mesa), ProductoVoz(_pastel)],
      inventario: inventario ??
          const [
            ArticuloVoz(id: 'silla', nombre: 'Silla Tiffany', control: 'stock', stockTotal: 100, precioCentavos: 300),
            ArticuloVoz(id: 'silla2', nombre: 'Silla plegable', control: 'stock', stockTotal: 40, precioCentavos: 150),
            ArticuloVoz(id: 'mesa', nombre: 'Mesa redonda', control: 'stock', stockTotal: 20, precioCentavos: 1500),
            ArticuloVoz(id: 'pastel', nombre: 'Pastel de boda', control: 'produccion', precioCentavos: 8000),
            ArticuloVoz(id: 'mantel', nombre: 'Mantel blanco', precioCentavos: 500),
          ],
      limiteProduccion: 3,
      gastos: const [MovimientoVoz('2026-12-05', 1500), MovimientoVoz('2026-12-02', 1000)],
      resumenMes: const ResumenMes(cobradoCentavos: 33000, gastosCentavos: 2500, eventos: 2, porCobrarCentavos: 6000),
      finanzasProtegidas: protegidas,
    );

void main() {
  late Asistente a;
  setUp(() => a = Asistente(negocio));

  T tipo<T>(RespuestaAsistente r) {
    expect(r, isA<T>(), reason: r.texto);
    return r as T;
  }

  group('Disponibilidad de la agenda en lenguaje natural', () {
    test('las frases reales del teléfono se entienden como consulta del día, no como cliente', () {
      final casos = <String, String>{
        '¿Para el día de hoy no tengo eventos disponibles o sí?': hoy,
        '¿Tengo el día disponible mañana para agendar una cita?': '2026-12-06',
        '¿Estoy libre pasado mañana?': '2026-12-07',
        '¿Qué tengo este martes?': '2026-12-08',
        '¿Hay espacio el 15 de diciembre?': '2026-12-15',
        '¿Tengo eventos el sábado 12?': '2026-12-12',
        '¿Puedo agendar algo para el domingo?': '2026-12-06',
        '¿Cómo está mi agenda mañana?': '2026-12-06',
      };
      for (final MapEntry(key: frase, value: fecha) in casos.entries) {
        final intencion = i(frase);
        expect(intencion.tipo, TipoIntencion.consultarDia, reason: frase);
        expect(intencion.fecha.fechaClave, fecha, reason: frase);
        expect(intencion.sujeto, isEmpty, reason: frase);
      }
    });

    test('no confunde "para el día…" o "para agendar…" con un cliente', () {
      for (final frase in [
        '¿Tengo el día disponible mañana para agendar una cita?',
        '¿Para el día de hoy no tengo eventos disponibles o sí?',
      ]) {
        final r = a.procesar(frase);
        expect(r.texto, isNot(contains('No encontré')), reason: frase);
        expect(r.texto, isNot(contains('clientes')), reason: frase);
      }
      // Agendar sigue funcionando, y "para el día" no se toma como cliente.
      expect(a.procesar('Agenda un evento para el día sábado').texto, '¿Para qué cliente es el evento?');
    });

    test('día libre, con eventos y lleno', () {
      expect(a.procesar('¿Para el día de hoy no tengo eventos disponibles o sí?').texto,
          'Sí, hoy (sábado 5 de diciembre) está libre: no tienes eventos. Puedes agendar sin problema.');

      final manana = tipo<RespuestaInfo>(a.procesar('¿Tengo el día disponible mañana para agendar una cita?'));
      expect(manana.texto, 'Mañana (domingo 6 de diciembre) tienes 1 evento y aún hay espacio para agendar.');
      expect(manana.lineas.first, r'Ana Vera · Reserva parcial · $90,00');

      final lleno = a.procesar('¿Hay espacio el martes?');
      expect(lleno.texto, startsWith('No, el martes 8 de diciembre está lleno: ya no queda stock libre de Mesa redonda.'));

      // Un Borrador no ocupa la agenda (RN-02).
      final borrador = tipo<RespuestaInfo>(a.procesar('¿Qué tengo el 20 de diciembre?'));
      expect(borrador.texto, contains('tienes 1 evento y aún hay espacio'));
      expect(borrador.lineas, contains('Los Borradores y Enviadas no ocupan la agenda hasta recibir un anticipo.'));
    });

    test('sin fecha pregunta cuál; también semana y fin de semana', () {
      expect(a.procesar('¿Tengo el día disponible?').texto, startsWith('¿Qué día quieres revisar?'));
      expect(a.procesar('mañana').texto, startsWith('Mañana (domingo 6 de diciembre) tienes 1 evento'));

      final semana = tipo<RespuestaInfo>(a.procesar('¿Qué días tengo libres esta semana?'));
      expect(semana.texto, 'En los próximos 7 días tienes 5 días libres.');
      expect(semana.lineas[3], 'Martes 8 de diciembre: 1 evento · Lleno');

      final finde = tipo<RespuestaInfo>(a.procesar('¿Estoy libre el fin de semana?'));
      expect(finde.lineas, hasLength(2));
    });
  });

  group('Inventario, materiales e ingredientes', () {
    test('clasifica consultas de existencias sin confundirlas con días ni gastos', () {
      for (final frase in [
        '¿Hay sillas disponibles?',
        '¿Qué materiales tengo?',
        '¿Quedan ingredientes?',
        '¿Me alcanza para 30 mesas?',
        '¿Cuántas sillas tiffany me quedan?',
        'Muéstrame el inventario',
        '¿Tengo mesas suficientes para el sábado?',
        '¿Cuánto stock tengo?',
      ]) {
        expect(i(frase).tipo, TipoIntencion.consultarInventario, reason: frase);
      }
      expect(i('Gasté 20 dólares en materiales').tipo, TipoIntencion.registrarGasto);
      expect(i('¿Tengo eventos disponibles mañana?').tipo, TipoIntencion.consultarDia);
    });

    test('singular, plural y cantidad pedida', () {
      expect((i('¿hay sillas disponibles?').producto, i('¿me alcanza para 30 mesas?').cantidad), ('sillas', 30));
      expect(i('¿me alcanza para 30 mesas?').producto, 'mesas');
      expect(i('¿qué materiales tengo?').producto, isEmpty);
    });

    test('existencias reales: lo libre del día, descontando las reservas', () {
      final sillas = tipo<RespuestaInfo>(a.procesar('¿Hay sillas disponibles mañana?'));
      expect(sillas.texto, startsWith('Encontré 2 artículos de "sillas"'));
      expect(sillas.lineas, ['Silla Tiffany: 70 de 100 libres', 'Silla plegable: 40 de 40 libres']);

      expect(a.procesar('¿Cuántas sillas tiffany me quedan mañana?').texto,
          'Sí, de Silla Tiffany tienes 70 de 100 libres mañana (domingo 6 de diciembre) (30 reservadas).');
      expect(a.procesar('¿Hay mesas disponibles el martes?').texto, startsWith('No, de Mesa redonda tienes 0 de 20 libres'));
      expect(a.procesar('¿Hay manteles?').texto, startsWith('Mantel blanco no lleva control de stock'));
      expect(a.procesar('¿Quedan pasteles?').texto, startsWith('Pastel de boda se controla por producción'));
    });

    test('¿me alcanza? responde sí o no con lo que falta', () {
      expect(a.procesar('¿Me alcanza para 15 mesas?').texto,
          'Sí te alcanza: necesitas 15 y tienes 20 de Mesa redonda libres hoy (sábado 5 de diciembre).');
      expect(a.procesar('¿Me alcanza para 15 mesas el martes?').texto,
          'No te alcanza: necesitas 15 y solo quedan 0 de Mesa redonda libres el martes 8 de diciembre. Te faltan 15.');
      expect(a.procesar('¿Me alcanza para 120 sillas tiffany mañana?').texto, contains('Te faltan 50.'));
    });

    test('listado de materiales e ingredientes, y artículo inexistente', () {
      final todo = tipo<RespuestaInfo>(a.procesar('¿Qué materiales tengo?'));
      expect(todo.texto, 'Tienes 3 artículos con stock. Esto queda libre hoy (sábado 5 de diciembre):');
      expect(todo.lineas, contains('2 artículos sin control de stock.'));
      expect(a.procesar('¿Quedan ingredientes?').texto, startsWith('Tu catálogo guarda los productos que vendes'));
      expect(a.procesar('¿Hay globos disponibles?').texto, startsWith('No encontré "globos" en tu catálogo.'));
      expect(Asistente(() => negocio(inventario: const [])).procesar('¿qué materiales tengo?').texto, startsWith('Tu catálogo está vacío.'));
    });
  });

  group('Registrar stock desde el asistente (RN-07)', () {
    test('suma, resta o fija el total con tarjeta de confirmación', () {
      final suma = tipo<RespuestaConfirmacion>(a.procesar('Suma 20 sillas tiffany al inventario')).accion as AjustarStock;
      expect((suma.articuloId, suma.anterior, suma.nuevo), ('silla', 100, 120));
      expect(a.procesar('sí, confirmar'), isA<RespuestaEjecutar>());

      final resta = tipo<RespuestaConfirmacion>(a.procesar('Quita 5 mesas del inventario')).accion as AjustarStock;
      expect((resta.nuevo, resta.filas[3].$2), (15, '-5 u.'));
      a.cancelar();

      final fijo = tipo<RespuestaConfirmacion>(a.procesar('Deja el stock de mesas en 25')).accion as AjustarStock;
      expect(fijo.nuevo, 25);
    });

    test('pregunta el artículo exacto y la cantidad; no toca artículos sin stock', () {
      final eleccion = tipo<RespuestaEleccion>(a.procesar('Agrega sillas al inventario'));
      expect(eleccion.opciones.map((o) => o.id), ['silla', 'silla2']);
      expect(a.elegir('silla2').texto, '¿Cuántas unidades de Silla plegable?');
      final ajuste = tipo<RespuestaConfirmacion>(a.procesar('10')).accion as AjustarStock;
      expect(ajuste.nuevo, 50);

      expect(a.procesar('Suma 5 manteles al stock').texto, startsWith('Mantel blanco no lleva control de stock.'));
      expect(a.procesar('Suma 5 globos al inventario').texto, startsWith('No encontré "globos" en tu catálogo.'));
      expect(a.procesar('Quita 500 mesas del inventario').texto, 'Solo tienes 20 de Mesa redonda. ¿Cuántas quito?');
    });
  });

  group('Clientes: lista, búsqueda, historial y registro', () {
    test('lista, busca por nombre o teléfono y muestra el historial', () {
      final lista = tipo<RespuestaInfo>(a.procesar('¿Qué clientes tengo?'));
      expect(lista.texto, 'Tienes 3 clientes (1 VIP y 1 recurrentes).');
      expect(lista.lineas.first, 'Ana Vera · +593991111111 · VIP');

      final porTelefono = tipo<RespuestaInfo>(a.procesar('¿Quién tiene el número 0992222222?'));
      expect(porTelefono.texto, 'Encontré a Luis Mora.');
      expect(a.procesar('Busca al cliente Rosa').texto, 'Encontré a Rosa Paz.');

      final historial = tipo<RespuestaInfo>(a.procesar('Historial de Ana Vera'));
      expect(historial.texto, 'Ana Vera tiene 1 pedido (cliente VIP).');
      expect(historial.lineas.single, r'06/12/2026 · Reserva parcial · $90,00 (debe $60,00)');
      expect(i('¿Qué me ha pedido Luis?').tipo, TipoIntencion.historialCliente);
      expect(i('Pedidos de hoy').tipo, isNot(TipoIntencion.historialCliente));
    });

    test('registra un cliente nuevo con sus datos y tarjeta de confirmación', () {
      for (final frase in [
        'Registra al cliente Carlos Pérez con teléfono 0991234567',
        'Agrega cliente María Gómez',
        'Nuevo cliente Juan Ruiz teléfono 0981234567',
        'Guarda a Pedro como cliente',
        'Registra a la clienta Ana López',
      ]) {
        expect(i(frase).tipo, TipoIntencion.registrarCliente, reason: frase);
      }
      final carlos = tipo<RespuestaConfirmacion>(a.procesar('Registra al cliente Carlos Pérez con teléfono 0991234567')).accion as NuevoCliente;
      expect((carlos.nombre, carlos.whatsapp), ('Carlos Pérez', '+593991234567'));
      expect(a.procesar('confirmar'), isA<RespuestaEjecutar>());
    });

    test('pide el WhatsApp que falta y lo valida; no duplica clientes', () {
      expect(a.procesar('Agrega cliente María Gómez').texto, startsWith('¿Cuál es el número de WhatsApp de María Gómez?'));
      expect(a.procesar('123').texto, 'Ese número no es válido. Díctamelo así: 0991234567.');
      final maria = tipo<RespuestaConfirmacion>(a.procesar('098 765 4321')).accion as NuevoCliente;
      expect((maria.nombre, maria.whatsapp), ('María Gómez', '+593987654321'));
      a.cancelar();

      expect(a.procesar('Registra a la clienta').texto, '¿Cómo se llama el cliente?');
      expect(a.procesar('Lucía Andrade').texto, startsWith('¿Cuál es el número de WhatsApp de Lucía Andrade?'));
      a.cancelar();

      expect(a.procesar('Registra al cliente Ana Vera con teléfono 0995555555').texto, startsWith('Ya tienes registrado a Ana Vera'));
      expect(a.procesar('Nuevo cliente Rosita con teléfono 0993333333').texto, startsWith('Ya tienes registrado a Rosa Paz'));
    });

    test('pedido para un cliente que no existe: ofrece registrarlo en el mismo flujo', () {
      final r = a.procesar('Crea un pedido para Carlos Pérez de 10 sillas tiffany para el sábado 12');
      expect(r.texto, startsWith('Carlos Pérez no está en tus clientes. ¿Lo registro como cliente nuevo?'));
      expect(a.procesar('sí').texto, startsWith('Perfecto. ¿Cuál es su número de WhatsApp?'));
      final pedido = tipo<RespuestaConfirmacion>(a.procesar('0991234567')).accion as NuevoEvento;
      expect((pedido.clienteId, pedido.clienteNombre, pedido.whatsappClienteNuevo), ('', 'Carlos Pérez', '+593991234567'));
      expect((pedido.fechaClave, pedido.totalCentavos), ('2026-12-12', 3000));
      expect(pedido.filas.first.$2, 'Crear borrador de cotización y registrar cliente');
      expect(pedido.filas[1].$2, 'Carlos Pérez (nuevo · +593991234567)');
    });

    test('si en vez del WhatsApp dice otro nombre, busca de nuevo', () {
      a.procesar('Agenda un evento para Lucho el sábado 12');
      final e = tipo<RespuestaConfirmacion>(a.procesar('Luis Mora')).accion as NuevoEvento;
      expect((e.clienteId, e.whatsappClienteNuevo), ('luis', null));
    });
  });

  group('Finanzas, pendientes y pagos', () {
    test('ingresos, gastos y balance por periodo', () {
      for (final frase in ['¿Cuánto he cobrado este mes?', '¿Cuáles son mis ingresos de hoy?', '¿Cuánto gasté esta semana?', 'Dame el balance']) {
        expect(i(frase).tipo, TipoIntencion.consultarFinanzas, reason: frase);
      }
      expect(a.procesar('¿Cuánto he cobrado este mes?').texto,
          r'En diciembre cobraste $330,00 y gastaste $25,00. Tu balance es $305,00.');
      expect(a.procesar('¿Cuáles son mis ingresos de hoy?').texto, r'Hoy cobraste $30,00 y gastaste $15,00. Balance: $15,00.');
      expect(a.procesar('¿Cuánto gasté esta semana?').texto, r'Esta semana cobraste $330,00 y gastaste $25,00. Balance: $305,00.');
      expect(Asistente(() => negocio(protegidas: true)).procesar('dame el balance').texto, startsWith('Tus finanzas están protegidas.'));
    });

    test('pedidos pendientes', () {
      final r = tipo<RespuestaInfo>(a.procesar('¿Qué pedidos tengo pendientes?'));
      expect(r.texto, 'Tienes 1 cotización por cerrar y 1 reserva con saldo.');
      expect(r.lineas, [r'20/12/2026 · Rosa Paz · Borrador · $120,00', r'06/12/2026 · Ana Vera · Reserva parcial · debe $60,00']);
    });

    test('registra un pago (ingreso) con el estado que corresponde', () {
      expect(i('Ana me pagó 60 dólares').tipo, TipoIntencion.registrarPago);
      expect(i('Registra un abono de 20 dólares de Rosa').tipo, TipoIntencion.registrarPago);
      // Sin decir cómo pagó, pregunta Efectivo o Transferencia (v2.23).
      final metodo = tipo<RespuestaEleccion>(a.procesar('Ana me pagó 60 dólares'));
      expect(metodo.texto, '¿Te pagó en efectivo o por transferencia?');
      expect([for (final o in metodo.opciones) o.etiqueta], ['Efectivo', 'Transferencia']);
      final pago = tipo<RespuestaConfirmacion>(a.procesar('por transferencia')).accion as RegistrarPago;
      expect((pago.eventoId, pago.montoCentavos, pago.estadoNuevo, pago.saldoTrasPagoCentavos, pago.metodoPago),
          ('e1', 6000, EstadosEvento.confirmado, 0, MetodosPago.transferencia));
      expect(pago.filas, contains(('Método', 'Transferencia')));
      a.cancelar();

      // Dicho en la frase: no pregunta. Anticipo de un Borrador: pasa a
      // Reserva parcial si hay capacidad.
      final anticipo =
          tipo<RespuestaConfirmacion>(a.procesar('Registra un abono de 20 dólares de Rosa en efectivo')).accion as RegistrarPago;
      expect((anticipo.estadoNuevo, anticipo.metodoPago), (EstadosEvento.reservaParcial, MetodosPago.efectivo));
      a.cancelar();

      expect(a.procesar('Ana me pagó 100 dólares').texto, r'El saldo de ese pedido es $60,00. ¿De cuánto fue el pago?');
      a.cancelar();
      final sinMonto = a.procesar('Registra un pago de Ana');
      expect(sinMonto.texto, r'¿De cuánto fue el pago? Debe $60,00.');
    });

    test('un anticipo que sobrevende la fecha no se registra', () {
      final r = Asistente(() => negocio(eventos: [
            EventoVoz(id: 'x1', clienteId: 'ana', clienteNombre: 'Ana Vera', fechaClave: '2026-12-08',
                estado: EstadosEvento.confirmado, totalCentavos: 100, pagadoCentavos: 100, lineas: [_mesa.con(cantidad: 20)]),
            EventoVoz(id: 'x2', clienteId: 'rosa', clienteNombre: 'Rosa Paz', fechaClave: '2026-12-08',
                estado: EstadosEvento.borrador, totalCentavos: 1500, lineas: [_mesa.con(cantidad: 1)]),
          ])).procesar('Rosa me pagó 5 dólares');
      expect(r.texto, startsWith('No registré el pago'));
      expect((r as RespuestaInfo).lineas.single, 'Stock insuficiente de Mesa redonda: quedan 0 libres.');
    });
  });

  test('nombres con tildes se conservan', () {
    expect(TextoVoz.restaurar('Registra a la clienta maría josé de la torre', 'maria jose de la torre'), 'María José de la Torre');
    expect(TextoVoz.restaurar('otro texto', 'carlos perez'), 'Carlos Perez');
  });

  test('las consultas no dejan nada pendiente de guardar', () {
    for (final frase in ['¿Hay sillas disponibles?', '¿Tengo el día libre mañana?', '¿Qué clientes tengo?', 'Dame el balance']) {
      a.procesar(frase);
      expect(a.pendiente, isNull, reason: frase);
    }
    expect(PresupuestoVoz.extraer('30 mesas').single.cantidad, 30);
  });
}
