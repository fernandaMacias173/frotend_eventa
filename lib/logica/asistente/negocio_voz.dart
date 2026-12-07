part of 'asistente.dart';

/// Consultas sobre lo guardado del negocio (v2.22): disponibilidad de días,
/// inventario, clientes, finanzas por periodo y pendientes. Solo leen.
extension _ConsultasNegocio on Asistente {
  /// "hoy (sábado 5 de diciembre)", "mañana (…)", "el lunes 7 de diciembre".
  String _cuando(String fecha, ContextoVoz ctx) {
    final dia = Fechas.conDiaSemana(fecha);
    final bajo = '${dia[0].toLowerCase()}${dia.substring(1)}';
    if (fecha == ctx.hoy) return 'hoy ($bajo)';
    if (fecha == Fechas.sumarDias(ctx.hoy, 1)) return 'mañana ($bajo)';
    if (fecha == Fechas.sumarDias(ctx.hoy, 2)) return 'pasado mañana ($bajo)';
    return 'el $bajo';
  }

  Map<String, OcupacionDia> _ocupacion(ContextoVoz ctx) => OcupacionDia.calcular(
        eventos: ctx.eventos.map((e) => e.ocupacion),
        stockTotales: ctx.stockTotales,
        limiteProduccionDiario: ctx.limiteProduccion,
      );

  Map<String, int> _libres(String fecha, ContextoVoz ctx) => Capacidad.libres(
        fechaClave: fecha,
        eventos: ctx.eventos.map((e) => e.ocupacion),
        stockTotales: ctx.stockTotales,
      );

  List<EventoVoz> _eventosDelDia(String fecha, ContextoVoz ctx) =>
      ctx.eventos.where((e) => e.fechaClave == fecha && e.estado != EstadosEvento.cancelado).toList()
        ..sort((a, b) => a.clienteNombre.compareTo(b.clienteNombre));

  /// Disponibilidad de un día: eventos, nivel (Verde/Amarillo/Rojo) y por qué.
  /// Los Borradores y Enviadas no ocupan capacidad (RN-02).
  RespuestaAsistente _dia(String fecha, ContextoVoz ctx) {
    final ocupacion = _ocupacion(ctx)[fecha];
    final delDia = _eventosDelDia(fecha, ctx);
    final cuando = _cuando(fecha, ctx);
    final alInicio = TextoVoz.capitalizar(cuando);
    final paso = fecha.compareTo(ctx.hoy) < 0 ? 'Ese día ya pasó. ' : '';
    final lineas = [
      for (final e in delDia)
        '${e.clienteNombre} · ${EstadosEvento.etiquetas[e.estado] ?? e.estado}'
            '${e.totalCentavos > 0 ? ' · ${Dinero.formatear(e.totalCentavos)}' : ''}',
    ];
    final noBloquean = delDia.where((e) => !EstadosEvento.bloqueaCapacidad(e.estado)).length;
    if (noBloquean > 0) lineas.add('Los Borradores y Enviadas no ocupan la agenda hasta recibir un anticipo.');
    if (ocupacion?.conflicto ?? false) lineas.add('Hay un conflicto de capacidad ese día: revísalo en la Agenda.');

    final nivel = ocupacion?.nivel ?? NivelDia.verde;
    if (delDia.isEmpty && nivel == NivelDia.verde && (ocupacion?.porcentaje ?? 0) == 0) {
      return RespuestaInfo('${paso}Sí, $cuando está libre: no tienes eventos. Puedes agendar sin problema.');
    }
    final n = delDia.length == 1 ? '1 evento' : '${delDia.length} eventos';
    if (nivel == NivelDia.rojo) {
      final libres = _libres(fecha, ctx);
      final agotados = [
        for (final a in ctx.inventario)
          if (a.control == 'stock' && (a.stockTotal ?? 0) > 0 && libres[a.id] == 0) a.nombre,
      ];
      final motivo = ocupacion!.produccionLlena
          ? 'llegaste al límite de producción (${ocupacion.pedidosProduccion} de ${ocupacion.limiteProduccion} pedidos)'
          : agotados.isEmpty
              ? 'ya no queda stock libre'
              : 'ya no queda stock libre de ${agotados.join(', ')}';
      return RespuestaInfo(
        '${paso}No, $cuando está lleno: $motivo. Tienes $n; no te conviene aceptar más pedidos con esos artículos.',
        lineas: lineas,
      );
    }
    if (nivel == NivelDia.amarillo) {
      return RespuestaInfo(
        '$paso$alInicio tienes $n y está casi lleno (${ocupacion!.porcentaje} % ocupado). Aún puedes agendar, pero revisa el stock.',
        lineas: lineas,
      );
    }
    return RespuestaInfo(
      delDia.isEmpty
          ? '$paso$alInicio no tienes eventos propios, pero hay artículos alquilados en uso. Aún hay espacio para agendar.'
          : '$paso$alInicio tienes $n y aún hay espacio para agendar.',
      lineas: lineas,
    );
  }

  /// Próximos 7 días, uno por línea.
  RespuestaAsistente _semana(ContextoVoz ctx) {
    final ocupacion = _ocupacion(ctx);
    var libres = 0;
    final lineas = <String>[];
    for (var i = 0; i < 7; i++) {
      final fecha = Fechas.sumarDias(ctx.hoy, i);
      final n = _eventosDelDia(fecha, ctx).length;
      final o = ocupacion[fecha];
      if (n == 0 && (o == null || o.porcentaje == 0)) {
        libres++;
        lineas.add('${Fechas.conDiaSemana(fecha)}: libre');
      } else {
        lineas.add('${Fechas.conDiaSemana(fecha)}: ${n == 1 ? '1 evento' : '$n eventos'} · ${o?.etiqueta ?? 'Disponible'}');
      }
    }
    return RespuestaInfo(
      libres == 7 ? 'Tienes libres los próximos 7 días.' : 'En los próximos 7 días tienes $libres ${libres == 1 ? 'día libre' : 'días libres'}.',
      lineas: lineas,
    );
  }

  /// Sábado y domingo más cercanos (hoy incluido).
  RespuestaAsistente _finDeSemana(ContextoVoz ctx) {
    final p = ctx.hoy.split('-').map(int.parse).toList();
    final dia = DateTime.utc(p[0], p[1], p[2]).weekday;
    final dias = dia == DateTime.sunday ? [ctx.hoy] : [Fechas.sumarDias(ctx.hoy, DateTime.saturday - dia), Fechas.sumarDias(ctx.hoy, DateTime.sunday - dia)];
    return RespuestaInfo('Así está tu fin de semana:', lineas: [for (final d in dias) _dia(d, ctx).texto]);
  }

  /// Existencias reales del catálogo. Los artículos con control `stock`
  /// muestran lo libre ese día (stock total menos lo reservado, DERCAS 14).
  RespuestaAsistente _inventario(Intencion i, ContextoVoz ctx) {
    if (ctx.inventario.isEmpty) {
      return const RespuestaInfo('Tu catálogo está vacío. Agrega tus artículos en Catálogo con su stock y te diré cuánto te queda.');
    }
    final fecha = i.fecha.fechaClave ?? ctx.hoy;
    final cuando = _cuando(fecha, ctx);
    final libres = _libres(fecha, ctx);
    final ocupacion = _ocupacion(ctx)[fecha];

    String detalle(ArticuloVoz a) {
      final inactivo = a.activo ? '' : ' (desactivado)';
      return switch (a.control) {
        'stock' => '${a.nombre}: ${libres[a.id] ?? 0} de ${a.stockTotal ?? 0} libres$inactivo',
        'produccion' => '${a.nombre}: por producción, ${ocupacion?.pedidosProduccion ?? 0} de ${ctx.limiteProduccion} pedidos ese día$inactivo',
        _ => '${a.nombre}: sin control de stock$inactivo',
      };
    }

    if (i.producto.isEmpty) {
      final conStock = ctx.inventario.where((a) => a.control == 'stock').toList()
        ..sort((a, b) => a.activo == b.activo ? a.nombre.compareTo(b.nombre) : (a.activo ? -1 : 1));
      final otros = ctx.inventario.length - conStock.length;
      final ingredientes = RegExp(r'ingrediente|insumo').hasMatch(i.texto)
          ? 'Tu catálogo guarda los productos que vendes, no los ingredientes por separado. '
          : '';
      if (conStock.isEmpty) {
        return RespuestaInfo(
          '${ingredientes}Ninguno de tus ${ctx.inventario.length} artículos lleva control de stock. Actívalo en Catálogo y te diré cuánto queda.',
          lineas: [for (final a in ctx.inventario.take(8)) detalle(a)],
        );
      }
      return RespuestaInfo(
        '${ingredientes}Tienes ${conStock.length} ${conStock.length == 1 ? 'artículo' : 'artículos'} con stock. Esto queda libre $cuando:',
        lineas: [
          for (final a in conStock.take(12)) detalle(a),
          if (conStock.length > 12) 'Y ${conStock.length - 12} más en Catálogo.',
          if (otros > 0) '$otros ${otros == 1 ? 'artículo' : 'artículos'} sin control de stock.',
        ],
      );
    }

    final halladas = BuscadorVoz.buscar(i.producto, ctx.inventario, (a) => a.nombre);
    if (halladas.isEmpty) {
      return RespuestaInfo(
        'No encontré "${i.producto}" en tu catálogo. Si lo tienes, agrégalo en Catálogo con su stock.',
        lineas: ['Tienes: ${ctx.inventario.take(8).map((a) => a.nombre).join(', ')}${ctx.inventario.length > 8 ? '…' : ''}'],
      );
    }
    final pedida = i.cantidad;
    final conStock = halladas.where((a) => a.control == 'stock').toList();
    if (pedida != null && conStock.isNotEmpty) {
      final libre = conStock.fold(0, (s, a) => s + (libres[a.id] ?? 0));
      final nombre = conStock.length == 1 ? conStock.first.nombre : i.producto;
      final varios = conStock.length > 1 ? ' (sumando tus ${conStock.length} tipos)' : '';
      return RespuestaInfo(
        libre >= pedida
            ? 'Sí te alcanza: necesitas $pedida y tienes $libre de $nombre libres $cuando$varios.'
            : 'No te alcanza: necesitas $pedida y solo quedan $libre de $nombre libres $cuando$varios. Te faltan ${pedida - libre}.',
        lineas: [for (final a in halladas) detalle(a)],
      );
    }
    if (halladas.length == 1) {
      final a = halladas.first;
      final texto = switch (a.control) {
        'stock' => () {
            final libre = libres[a.id] ?? 0, total = a.stockTotal ?? 0;
            final reservadas = total - libre;
            return '${libre > 0 ? 'Sí' : 'No'}, de ${a.nombre} tienes $libre de $total libres $cuando'
                '${reservadas > 0 ? ' ($reservadas reservadas)' : ''}.';
          }(),
        'produccion' => '${a.nombre} se controla por producción: llevas ${ocupacion?.pedidosProduccion ?? 0} de ${ctx.limiteProduccion} pedidos $cuando.',
        _ => '${a.nombre} no lleva control de stock: puedes ofrecerlo sin límite. Si quieres contar unidades, actívalo en Catálogo.',
      };
      return RespuestaInfo('$texto${a.activo ? '' : ' Está desactivado en tu catálogo.'}');
    }
    return RespuestaInfo(
      'Encontré ${halladas.length} artículos de "${i.producto}". Esto queda $cuando:',
      lineas: [for (final a in halladas.take(8)) detalle(a)],
    );
  }

  static const _categorias = {'nuevo': 'Nuevo', 'recurrente': 'Recurrente', 'vip': 'VIP'};

  RespuestaAsistente _listarClientes(ContextoVoz ctx) {
    if (ctx.clientes.isEmpty) {
      return const RespuestaInfo('Aún no tienes clientes. Dime, por ejemplo: "Registra al cliente Ana López con teléfono 0991234567".');
    }
    final orden = [...ctx.clientes]..sort((a, b) => a.nombre.toLowerCase().compareTo(b.nombre.toLowerCase()));
    final vip = orden.where((c) => c.categoria == 'vip').length, recurrentes = orden.where((c) => c.categoria == 'recurrente').length;
    return RespuestaInfo(
      'Tienes ${orden.length} ${orden.length == 1 ? 'cliente' : 'clientes'} ($vip VIP y $recurrentes recurrentes).',
      lineas: [
        for (final c in orden.take(15)) '${c.nombre} · ${c.whatsapp.isEmpty ? 'sin WhatsApp' : c.whatsapp} · ${_categorias[c.categoria] ?? 'Nuevo'}',
        if (orden.length > 15) 'Y ${orden.length - 15} más: búscalos en Clientes o pregúntame por su nombre.',
      ],
    );
  }

  /// Ficha breve de un cliente: contacto, categoría, pedidos y saldo.
  List<String> _ficha(ClienteVoz c, ContextoVoz ctx) {
    final eventos = ctx.eventos.where((e) => e.clienteId == c.id && e.estado != EstadosEvento.cancelado).toList();
    final saldo = eventos.where((e) => EstadosEvento.bloqueaCapacidad(e.estado) || e.estado == EstadosEvento.finalizado).fold(0, (s, e) => s + e.saldoCentavos);
    return [
      'WhatsApp: ${c.whatsapp.isEmpty ? 'sin registrar' : c.whatsapp}',
      if (c.correo.isNotEmpty) 'Correo: ${c.correo}',
      'Categoría: ${_categorias[c.categoria] ?? 'Nuevo'}',
      'Pedidos y eventos: ${eventos.length}',
      if (!ctx.finanzasProtegidas) 'Saldo pendiente: ${Dinero.formatear(saldo)}',
    ];
  }

  RespuestaAsistente _buscarCliente(Intencion i, ContextoVoz ctx) {
    List<ClienteVoz> halladas;
    if (i.telefono.isNotEmpty) {
      final digitos = i.telefono.replaceAll(RegExp(r'\D'), '');
      final cola = digitos.length > 9 ? digitos.substring(digitos.length - 9) : digitos;
      halladas = [for (final c in ctx.clientes) if (c.whatsapp.replaceAll(RegExp(r'\D'), '').endsWith(cola)) c];
      if (halladas.isEmpty) return RespuestaInfo('Ningún cliente tiene el número ${i.telefono}. Si es nuevo, dime "registra al cliente … con teléfono ${i.telefono}".');
    } else if (i.sujeto.isNotEmpty) {
      halladas = BuscadorVoz.buscar(i.sujeto, ctx.clientes, (c) => c.nombre);
      if (halladas.isEmpty) return RespuestaInfo('No encontré a "${i.sujeto}" en tus clientes. Si es nuevo, dime "registra al cliente ${i.sujeto}".');
    } else {
      return const RespuestaInfo('Dime el nombre o el teléfono del cliente, por ejemplo "busca al cliente Ana" o "¿quién tiene el número 0991234567?".');
    }
    if (halladas.length == 1) return RespuestaInfo('Encontré a ${halladas.first.nombre}.', lineas: _ficha(halladas.first, ctx));
    return RespuestaInfo(
      'Encontré ${halladas.length} clientes:',
      lineas: [for (final c in halladas.take(8)) '${c.nombre} · ${c.whatsapp.isEmpty ? 'sin WhatsApp' : c.whatsapp}'],
    );
  }

  /// Historial de pedidos y eventos de un cliente, del más reciente.
  RespuestaAsistente _avanzarHistorial(_Tramite tr, ContextoVoz ctx) {
    final r = _cliente(tr, ctx, '¿De qué cliente quieres ver el historial?');
    if (r != null) return r;
    _tramite = null;
    final c = ctx.clientes.firstWhere((c) => c.id == tr.clienteId);
    final eventos = ctx.eventos.where((e) => e.clienteId == c.id).toList()..sort((a, b) => b.fechaClave.compareTo(a.fechaClave));
    if (eventos.isEmpty) {
      return RespuestaInfo('${c.nombre} aún no tiene pedidos. Dime, por ejemplo, "crea un pedido para ${c.nombre} de 20 sillas para el sábado".');
    }
    String monto(EventoVoz e) {
      if (ctx.finanzasProtegidas || e.totalCentavos == 0) return '';
      return ' · ${Dinero.formatear(e.totalCentavos)}${e.saldoCentavos > 0 && e.pagadoCentavos > 0 ? ' (debe ${Dinero.formatear(e.saldoCentavos)})' : ''}';
    }

    return RespuestaInfo(
      '${c.nombre} tiene ${eventos.length == 1 ? '1 pedido' : '${eventos.length} pedidos'} (cliente ${_categorias[c.categoria] ?? 'Nuevo'}).',
      lineas: [
        for (final e in eventos.take(10)) '${Fechas.legible(e.fechaClave)} · ${EstadosEvento.etiquetas[e.estado] ?? e.estado}${monto(e)}',
        if (eventos.length > 10) 'Y ${eventos.length - 10} más en la Agenda.',
      ],
    );
  }

  /// Ingresos (pagos), gastos y balance de hoy, la semana o el mes.
  RespuestaAsistente _finanzas(String periodo, ContextoVoz ctx) {
    if (ctx.finanzasProtegidas) {
      return const RespuestaInfo('Tus finanzas están protegidas. Desbloquéalas en el Inicio para consultarlas.');
    }
    final porCobrar = ctx.eventos.where((e) => e.estado == EstadosEvento.reservaParcial).fold(0, (s, e) => s + e.saldoCentavos);
    if (periodo == 'mes') {
      final r = ctx.resumenMes;
      if (r == null) return const RespuestaInfo('Aún estoy cargando tus gastos. Pregúntamelo de nuevo en un momento.');
      final mes = Fechas.nombreMes(int.parse(ctx.hoy.substring(5, 7))).toLowerCase();
      return RespuestaInfo(
        'En $mes cobraste ${Dinero.formatear(r.cobradoCentavos)} y gastaste ${Dinero.formatear(r.gastosCentavos)}. Tu balance es ${Dinero.formatear(r.gananciaCentavos)}.',
        lineas: [
          'Ingresos (cobrado): ${Dinero.formatear(r.cobradoCentavos)}',
          'Gastos y ayudantes: ${Dinero.formatear(r.gastosCentavos)}',
          'Balance (ganancia neta): ${Dinero.formatear(r.gananciaCentavos)}',
          'Por cobrar: ${Dinero.formatear(porCobrar)}',
        ],
      );
    }
    final p = ctx.hoy.split('-').map(int.parse).toList();
    final desde = periodo == 'hoy' ? ctx.hoy : Fechas.sumarDias(ctx.hoy, 1 - DateTime.utc(p[0], p[1], p[2]).weekday);
    bool enRango(String f) => f.compareTo(desde) >= 0 && f.compareTo(ctx.hoy) <= 0;
    final pagos = [for (final e in ctx.eventos) for (final m in e.pagos) if (enRango(m.fechaClave)) m];
    final ingresos = pagos.fold(0, (s, m) => s + m.montoCentavos);
    final gastos = ctx.gastos.where((g) => enRango(g.fechaClave)).fold(0, (s, g) => s + g.montoCentavos);
    final cuando = periodo == 'hoy' ? 'Hoy' : 'Esta semana';
    return RespuestaInfo(
      '$cuando cobraste ${Dinero.formatear(ingresos)} y gastaste ${Dinero.formatear(gastos)}. Balance: ${Dinero.formatear(ingresos - gastos)}.',
      lineas: [
        'Ingresos: ${Dinero.formatear(ingresos)} en ${pagos.length == 1 ? '1 pago' : '${pagos.length} pagos'}',
        'Gastos: ${Dinero.formatear(gastos)}',
        'Por cobrar: ${Dinero.formatear(porCobrar)}',
      ],
    );
  }

  /// Cotizaciones por cerrar y reservas con saldo.
  RespuestaAsistente _pendientes(ContextoVoz ctx) {
    final cotizaciones = ctx.eventos
        .where((e) => (e.estado == EstadosEvento.borrador || e.estado == EstadosEvento.enviado) && e.fechaClave.compareTo(ctx.hoy) >= 0)
        .toList()
      ..sort((a, b) => a.fechaClave.compareTo(b.fechaClave));
    final reservas = ctx.eventos.where((e) => e.estado == EstadosEvento.reservaParcial && e.saldoCentavos > 0).toList()
      ..sort((a, b) => a.fechaClave.compareTo(b.fechaClave));
    if (cotizaciones.isEmpty && reservas.isEmpty) return const RespuestaInfo('No tienes pedidos pendientes. ¡Todo al día!');
    final dinero = !ctx.finanzasProtegidas;
    return RespuestaInfo(
      'Tienes ${cotizaciones.length} ${cotizaciones.length == 1 ? 'cotización' : 'cotizaciones'} por cerrar y '
      '${reservas.length} ${reservas.length == 1 ? 'reserva' : 'reservas'} con saldo.',
      lineas: [
        for (final e in cotizaciones.take(8))
          '${Fechas.legible(e.fechaClave)} · ${e.clienteNombre} · ${EstadosEvento.etiquetas[e.estado]}${dinero && e.totalCentavos > 0 ? ' · ${Dinero.formatear(e.totalCentavos)}' : ''}',
        for (final e in reservas.take(8))
          '${Fechas.legible(e.fechaClave)} · ${e.clienteNombre} · Reserva parcial${dinero ? ' · debe ${Dinero.formatear(e.saldoCentavos)}' : ''}',
      ],
    );
  }
}
