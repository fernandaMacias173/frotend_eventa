part of 'asistente.dart';

/// Consultas y cálculos: solo leen datos, nunca escriben (DERCAS 19.6).
extension _Consultas on Asistente {
  RespuestaAsistente _presupuesto(Intencion i, ContextoVoz ctx) {
    if (i.lineas.isEmpty) {
      _tramite = _Tramite(TipoIntencion.presupuesto)..esperando = _Campo.presupuesto;
      return const RespuestaPregunta(
        'Dime cantidades y precios, por ejemplo: "50 platos a 10 dólares y 5 mesas a 15 dólares".',
      );
    }
    _tramite = null;
    final filas = <String>[];
    var total = 0;
    for (final l in i.lineas) {
      var precio = l.precioCentavos;
      var origen = '';
      if (precio == null) {
        // Sin precio dictado: el del catálogo, si el producto es único.
        final p = BuscadorVoz.buscar(l.producto, ctx.productos, (p) => p.nombre);
        if (p.length == 1) {
          precio = p.first.precioCentavos;
          origen = ' (precio del catálogo)';
        }
      }
      final nombre = TextoVoz.capitalizar(l.producto);
      if (precio == null) {
        filas.add('${l.cantidad} × $nombre: sin precio. Dímelo, por ejemplo "a 10 dólares".');
        continue;
      }
      final sub = l.cantidad * precio;
      total += sub;
      filas.add('${l.cantidad} × $nombre a ${Dinero.formatear(precio)} = ${Dinero.formatear(sub)}$origen');
    }
    _ultimoPresupuesto = i.lineas;
    _clientePresupuesto = i.sujeto;
    _fechaPresupuesto = i.fecha.fechaClave;
    return RespuestaInfo('El total es ${Dinero.formatear(total)}.', lineas: filas, ofreceBorrador: true);
  }

  RespuestaAsistente _proximos(ContextoVoz ctx) {
    final hasta = Fechas.sumarDias(ctx.hoy, 7);
    final eventos = ctx.eventos
        .where((e) =>
            e.estado != EstadosEvento.borrador &&
            !EstadosEvento.cerrado(e.estado) &&
            e.fechaClave.compareTo(ctx.hoy) >= 0 &&
            e.fechaClave.compareTo(hasta) <= 0)
        .toList()
      ..sort((a, b) => a.fechaClave.compareTo(b.fechaClave));
    if (eventos.isEmpty) return const RespuestaInfo('No tienes eventos en los próximos 7 días.');
    return RespuestaInfo(
      eventos.length == 1 ? 'Tienes 1 evento en los próximos 7 días.' : 'Tienes ${eventos.length} eventos en los próximos 7 días.',
      lineas: [
        for (final e in eventos)
          '${Fechas.conDiaSemana(e.fechaClave)} · ${e.clienteNombre} · ${EstadosEvento.etiquetas[e.estado] ?? e.estado}',
      ],
    );
  }

  RespuestaAsistente _porCobrar(ContextoVoz ctx) {
    final reservas = ctx.eventos
        .where((e) => e.estado == EstadosEvento.reservaParcial && e.saldoCentavos > 0)
        .toList()
      ..sort((a, b) => a.fechaClave.compareTo(b.fechaClave));
    if (reservas.isEmpty) return const RespuestaInfo('No tienes saldos por cobrar.');
    final total = reservas.fold(0, (s, e) => s + e.saldoCentavos);
    return RespuestaInfo(
      'Tienes ${Dinero.formatear(total)} por cobrar.',
      lineas: [for (final e in reservas.take(6)) '${e.etiqueta}: ${Dinero.formatear(e.saldoCentavos)}'],
    );
  }

  RespuestaAsistente _caja(ContextoVoz ctx) {
    if (ctx.finanzasProtegidas) {
      return const RespuestaInfo('Tus finanzas están protegidas. Desbloquéalas en el Dashboard para consultarlas.');
    }
    final c = ctx.caja;
    if (c == null) return const RespuestaInfo('Aún estoy cargando tus gastos. Pregúntamelo de nuevo en un momento.');
    final gastado = 'Llevas ${Dinero.formatear(c.gastadoCentavos)} en gastos operativos este mes.';
    if (!c.tieneTope) {
      return RespuestaInfo('$gastado Aún no fijaste un tope. Dime, por ejemplo, "fija el presupuesto del mes en 500 dólares".');
    }
    final estado = c.excedido
        ? 'Te pasaste del tope por ${Dinero.formatear(-c.disponibleCentavos)}.'
        : 'Te quedan ${Dinero.formatear(c.disponibleCentavos)} de ${Dinero.formatear(c.topeCentavos)} (${c.porcentaje} % usado).';
    return RespuestaInfo(
      '$gastado $estado${c.enAlerta && !c.excedido ? ' Ya pasaste el 80 %.' : ''}',
      lineas: [
        for (final tipo in CategoriasCaja.orden)
          if (c.porCategoria[tipo] case final monto?) '${CategoriasCaja.etiquetas[tipo]}: ${Dinero.formatear(monto)}',
      ],
    );
  }

  RespuestaAsistente _ganancia(ContextoVoz ctx) {
    if (ctx.finanzasProtegidas) {
      return const RespuestaInfo('Tus finanzas están protegidas. Desbloquéalas en el Dashboard para consultarlas.');
    }
    final r = ctx.resumenMes;
    if (r == null) return const RespuestaInfo('Aún estoy cargando tus gastos. Pregúntamelo de nuevo en un momento.');
    final mes = Fechas.nombreMes(int.parse(ctx.hoy.substring(5, 7))).toLowerCase();
    return RespuestaInfo(
      'Tu ganancia neta de $mes es ${Dinero.formatear(r.gananciaCentavos)}.',
      lineas: [
        'Cobrado: ${Dinero.formatear(r.cobradoCentavos)}',
        'Gastos y ayudantes: ${Dinero.formatear(r.gastosCentavos)}',
        'Eventos del mes: ${r.eventos}',
      ],
    );
  }

  RespuestaAsistente _avanzarConsultaCliente(_Tramite tr, ContextoVoz ctx) {
    final contacto = tr.tipo == TipoIntencion.buscarContacto;
    final r = _cliente(tr, ctx, contacto ? '¿De qué cliente buscas el contacto?' : '¿De qué cliente quieres saber el saldo?');
    if (r != null) return r;
    _tramite = null;
    final c = ctx.clientes.firstWhere((c) => c.id == tr.clienteId);
    if (contacto) {
      return RespuestaInfo('Contacto de ${c.nombre}.', lineas: [
        'WhatsApp: ${c.whatsapp.isEmpty ? 'sin registrar' : c.whatsapp}',
        if (c.correo.isNotEmpty) 'Correo: ${c.correo}',
      ]);
    }
    const conDeuda = {EstadosEvento.reservaParcial, EstadosEvento.confirmado, EstadosEvento.finalizado};
    final eventos = ctx.eventos.where((e) => e.clienteId == c.id && conDeuda.contains(e.estado) && e.saldoCentavos > 0).toList()
      ..sort((a, b) => a.fechaClave.compareTo(b.fechaClave));
    if (eventos.isEmpty) return RespuestaInfo('${c.nombre} no tiene saldos pendientes.');
    final total = eventos.fold(0, (s, e) => s + e.saldoCentavos);
    return RespuestaInfo(
      '${c.nombre} te debe ${Dinero.formatear(total)}.',
      lineas: [for (final e in eventos) 'Evento del ${Fechas.legible(e.fechaClave)}: ${Dinero.formatear(e.saldoCentavos)}'],
    );
  }

  RespuestaAsistente _ayuda(String? noEntendido) => RespuestaInfo(
        noEntendido == null ? 'Puedo ayudarte con esto:' : 'No entendí "$noEntendido". Prueba con algo así:',
        lineas: const [
          '"Agenda un evento para Ana Vera el sábado a las 5 de la tarde"',
          '"Recuérdame comprar hielo mañana a las 9 de la mañana"',
          '"50 platos a 10 dólares y 5 mesas a 15 dólares"',
          '"Gasté 20 dólares en hielo para el evento de Ana"',
          '"¿Qué eventos tengo?", "¿Cuánto me deben?", "¿Cuánto debe Ana?"',
          '"¿Cuánto gané este mes?", "Teléfono de Ana"',
          '"¿Cómo va la caja del mes?", "Fija el presupuesto del mes en 500 dólares"',
        ],
      );
}
