part of 'asistente.dart';

/// Flexi vende contigo (v2.26): análisis de lo que más sale y mensajes de
/// WhatsApp listos para cerrar ventas. Solo lee: no guarda nada.
extension _VentasVoz on Asistente {
  List<VentaEvento> _ventas(ContextoVoz ctx) => [
        for (final e in ctx.eventos)
          VentaEvento(estado: e.estado, fechaClave: e.fechaClave, lineas: e.lineas, totalCentavos: e.totalCentavos),
      ];

  RespuestaAsistente _recomendar(ContextoVoz ctx) {
    final r = AnalisisVentas.recomendar(
      eventos: _ventas(ctx),
      catalogo: [
        for (final a in ctx.inventario) ArticuloVenta(id: a.id, nombre: a.nombre, categoria: a.categoria, activo: a.activo),
      ],
      hoy: ctx.hoy,
    );
    final lineas = <String>[];
    final pedido = r.masPedido;
    if (pedido != null) {
      lineas.add('Lo que más sale: ${pedido.nombre} (${pedido.unidades} en ${pedido.eventos} '
          '${pedido.eventos == 1 ? 'evento' : 'eventos'}).');
      final ingresos = r.masIngresos!;
      lineas.add(ctx.finanzasProtegidas
          ? 'Para decirte cuál te deja más ingresos, desbloquea Proteger Finanzas.'
          : 'El que más ingresos te deja: ${ingresos.nombre} (${Dinero.formatear(ingresos.ingresosCentavos)}). '
              'Hablo de ingresos porque el catálogo no guarda tus costos.');
    }
    if (!ctx.finanzasProtegidas && r.ticketPromedioCentavos != null) {
      lineas.add('Cada cliente te deja en promedio ${Dinero.formatear(r.ticketPromedioCentavos!)} por evento.');
    }
    if (r.cotizadas >= 3) {
      lineas.add('Cierras ${r.cerradas} de cada ${r.cotizadas} cotizaciones. '
          'Un mensaje de seguimiento a tiempo ayuda a cerrar más (pídeme "seguimiento para Ana").');
    }
    if (r.combos.isNotEmpty) {
      lineas.add('Promociona tus combos: ${r.combos.join(', ')}. Suben lo que gasta cada cliente.');
    } else if (pedido != null) {
      lineas.add('Arma un Combo con ${pedido.nombre} y lo que suele ir con él: es más fácil de vender que todo suelto.');
    }
    if (r.sinMovimiento.isNotEmpty) {
      lineas.add('Todavía sin salida: ${r.sinMovimiento.join(', ')}. Dales un empujón con una foto en tu Estado de WhatsApp.');
    }
    if (r.temporada != null) {
      lineas.add('Estamos en ${r.temporada}: buen momento para un combo temático.');
    }
    if (r.sinDatos) {
      return RespuestaInfo(
        'Todavía no tienes ventas con anticipo para analizar. Apenas registres reservas te digo qué se alquila más.',
        lineas: lineas.isEmpty ? const ['Mientras tanto, arma un Combo en Catálogo: es lo que más ayuda a cerrar ventas.'] : lineas,
      );
    }
    return RespuestaInfo('Esto es lo que veo en tus ventas:', lineas: lineas);
  }

  RespuestaAsistente _mensajeCliente(Intencion i, ContextoVoz ctx) {
    if (i.sujeto.isEmpty) {
      return const RespuestaPregunta('¿Para qué cliente es el mensaje? Por ejemplo: "mensaje de seguimiento para Ana".');
    }
    final halladas = BuscadorVoz.buscar(i.sujeto, ctx.clientes, (c) => c.nombre);
    if (halladas.isEmpty) return RespuestaInfo('No encontré a "${i.sujeto}" en tus clientes.');
    if (halladas.length > 1) {
      return RespuestaPregunta('Tengo varios clientes con ese nombre: ${halladas.take(4).map((c) => c.nombre).join(', ')}. '
          '¿A cuál le escribo? Dime su nombre completo.');
    }
    final c = halladas.single;
    if (c.whatsapp.isEmpty) return RespuestaInfo('${c.nombre} no tiene WhatsApp guardado. Agrégalo en Clientes.');

    final tipo = i.concepto;
    final suyos = ctx.eventos.where((e) => e.clienteId == c.id && e.estado != EstadosEvento.cancelado).toList();
    // El más cercano desde hoy; si no hay, el más reciente.
    EventoVoz? elegir(bool Function(EventoVoz) filtro) {
      final lista = suyos.where(filtro).toList()..sort((a, b) => a.fechaClave.compareTo(b.fechaClave));
      return lista.where((e) => e.fechaClave.compareTo(ctx.hoy) >= 0).firstOrNull ?? lista.lastOrNull;
    }

    bool esCotizacion(EventoVoz e) => e.estado == EstadosEvento.borrador || e.estado == EstadosEvento.enviado;
    bool esVendido(EventoVoz e) => AnalisisVentas.estadosVendidos.contains(e.estado);
    final e = switch (tipo) {
      'saldo' => elegir((e) => esVendido(e) && e.saldoCentavos > 0),
      'entrega' => elegir((e) => e.estado == EstadosEvento.reservaParcial || e.estado == EstadosEvento.confirmado),
      _ => elegir(esCotizacion) ?? (tipo == 'cotizacion' ? elegir((_) => true) : null),
    };
    if (e == null) {
      final motivo = switch (tipo) {
        'saldo' => 'no tiene saldos pendientes',
        'entrega' => 'no tiene entregas reservadas',
        _ => 'no tiene cotizaciones por cerrar',
      };
      return RespuestaInfo('${c.nombre} $motivo.');
    }
    final negocio = ctx.nombreNegocio;
    final mensaje = switch (tipo) {
      'saldo' => MensajesWhatsapp.cobro(cliente: c.nombre, negocio: negocio, saldoCentavos: e.saldoCentavos, fechaClave: e.fechaClave),
      'anticipo' => MensajesWhatsapp.anticipo(cliente: c.nombre, negocio: negocio, fechaClave: e.fechaClave, totalCentavos: e.totalCentavos),
      'entrega' => MensajesWhatsapp.confirmacionEntrega(cliente: c.nombre, negocio: negocio, fechaClave: e.fechaClave, lineas: e.lineas),
      'cotizacion' => MensajesWhatsapp.cotizacionDetallada(
          cliente: c.nombre, negocio: negocio, fechaClave: e.fechaClave, lineas: e.lineas, totalCentavos: e.totalCentavos),
      _ => MensajesWhatsapp.seguimiento(cliente: c.nombre, negocio: negocio, fechaClave: e.fechaClave),
    };
    return RespuestaWhatsapp(
      'Listo, este es el mensaje para ${c.nombre}. Revísalo y envíalo desde WhatsApp.',
      mensaje: mensaje,
      whatsapp: c.whatsapp,
      cliente: c.nombre,
    );
  }
}
