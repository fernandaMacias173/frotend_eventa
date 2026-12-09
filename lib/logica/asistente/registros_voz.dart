part of 'asistente.dart';

/// Registros desde el asistente (v2.22): cliente nuevo (solo o dentro de un
/// pedido), ajuste de stock y pago de un evento. Siempre terminan en una
/// tarjeta de confirmación (RN-07); nada se guarda aquí.
extension _Registros on Asistente {
  /// Cliente ya guardado con el mismo WhatsApp o exactamente el mismo nombre.
  ClienteVoz? _yaExiste(String nombre, String? whatsapp, ContextoVoz ctx) {
    for (final c in ctx.clientes) {
      if (whatsapp != null && c.whatsapp.isNotEmpty) {
        final a = ReglasClientes.normalizarWhatsapp(c.whatsapp) ?? c.whatsapp;
        if (a == whatsapp) return c;
      }
    }
    for (final c in ctx.clientes) {
      if (BuscadorVoz.parecido(nombre, c.nombre, exacto: true) >= 1 && BuscadorVoz.parecido(c.nombre, nombre, exacto: true) >= 1) return c;
    }
    return null;
  }

  /// Nombre y WhatsApp del cliente nuevo; null si ya están completos y
  /// válidos (con el WhatsApp normalizado en [_Tramite.whatsappNuevo]).
  RespuestaAsistente? _datosClienteNuevo(_Tramite tr, ContextoVoz ctx, _Campo campoTelefono) {
    if (tr.nombreNuevo.isEmpty) return _preguntar(tr, _Campo.nombreCliente, '¿Cómo se llama el cliente?');
    final errorNombre = ReglasClientes.validarNombre(tr.nombreNuevo);
    if (errorNombre != null) {
      tr.nombreNuevo = '';
      return _preguntar(tr, _Campo.nombreCliente, '$errorNombre ¿Cómo se llama el cliente?');
    }
    if (tr.whatsappNuevo.isEmpty) {
      return _preguntar(tr, campoTelefono, '¿Cuál es el número de WhatsApp de ${tr.nombreNuevo}? Es obligatorio para enviarle proformas.');
    }
    final whatsapp = ReglasClientes.normalizarWhatsapp(tr.whatsappNuevo);
    if (whatsapp == null) {
      tr.whatsappNuevo = '';
      return _preguntar(tr, campoTelefono, 'Ese número no es válido. Díctamelo así: 0991234567.');
    }
    tr.whatsappNuevo = whatsapp;
    return null;
  }

  /// "Registra al cliente Carlos Pérez con teléfono 0991234567".
  RespuestaAsistente _avanzarClienteNuevo(_Tramite tr, ContextoVoz ctx) {
    final falta = _datosClienteNuevo(tr, ctx, _Campo.telefono);
    if (falta != null) return falta;
    final existe = _yaExiste(tr.nombreNuevo, tr.whatsappNuevo, ctx);
    if (existe != null) {
      _tramite = null;
      return RespuestaInfo(
        'Ya tienes registrado a ${existe.nombre}${existe.whatsapp.isEmpty ? '' : ' (WhatsApp ${existe.whatsapp})'}. '
        'No lo dupliqué. Si es otra persona, dime su nombre completo.',
      );
    }
    return _confirmacion(
      NuevoCliente(nombre: tr.nombreNuevo, whatsapp: tr.whatsappNuevo),
      'Revisa los datos del cliente. Al guardar aparecerá en Clientes y podrás usarlo en tus pedidos.',
    );
  }

  /// Cliente que no existía, dictado dentro de un pedido o evento: se
  /// registra al confirmar la misma tarjeta.
  RespuestaAsistente? _clienteNuevoEnPedido(_Tramite tr, ContextoVoz ctx) {
    final falta = _datosClienteNuevo(tr, ctx, _Campo.telefonoNuevo);
    if (falta != null) return falta;
    final existe = _yaExiste(tr.nombreNuevo, tr.whatsappNuevo, ctx);
    if (existe != null) {
      // Ese WhatsApp ya es de un cliente: se usa el guardado.
      tr
        ..clienteId = existe.id
        ..clienteNombre = existe.nombre
        ..nombreNuevo = ''
        ..whatsappNuevo = '';
      return null;
    }
    tr
      ..clienteId = ''
      ..clienteNombre = tr.nombreNuevo;
    return null;
  }

  /// "Suma 20 sillas al inventario", "deja el stock de mesas en 40".
  RespuestaAsistente _avanzarStock(_Tramite tr, ContextoVoz ctx) {
    if (tr.articuloId == null) {
      if (tr.producto.isEmpty) {
        _tramite = null;
        return const RespuestaInfo('Dime qué artículo y cuánto, por ejemplo "suma 20 sillas al inventario".');
      }
      final halladas = BuscadorVoz.buscar(tr.producto, ctx.inventario, (a) => a.nombre);
      if (halladas.isEmpty) {
        _tramite = null;
        return RespuestaInfo(
          'No encontré "${tr.producto}" en tu catálogo. Créalo en Catálogo (con precio y categoría) y luego te ayudo con su stock.',
        );
      }
      if (halladas.length > 1) {
        tr
          ..eligiendo = _Eleccion.articulo
          ..opciones = [for (final a in halladas.take(6)) OpcionVoz(a.id, a.nombre)];
        return RespuestaEleccion('¿A cuál "${tr.producto}" de tu catálogo?', tr.opciones);
      }
      tr
        ..articuloId = halladas.first.id
        ..producto = halladas.first.nombre;
    }
    final a = ctx.inventario.firstWhere((a) => a.id == tr.articuloId);
    if (a.control != 'stock') {
      _tramite = null;
      return RespuestaInfo(
        '${a.nombre} no lleva control de stock. Actívalo en Catálogo (editar artículo > Control: stock) y luego ajusto sus unidades.',
      );
    }
    if (tr.cantidad == null || tr.cantidad == 0) {
      return _preguntar(tr, _Campo.cantidad, tr.esTotal ? '¿Cuántas unidades de ${a.nombre} tienes en total?' : '¿Cuántas unidades de ${a.nombre}?');
    }
    final anterior = a.stockTotal ?? 0;
    final nuevo = tr.esTotal ? tr.cantidad! : anterior + tr.cantidad!;
    if (nuevo < 0) {
      tr.cantidad = null;
      return _preguntar(tr, _Campo.cantidad, 'Solo tienes $anterior de ${a.nombre}. ¿Cuántas quito?');
    }
    if (nuevo > 9999999) {
      tr.cantidad = null;
      return _preguntar(tr, _Campo.cantidad, 'Es demasiado. ¿Cuántas unidades?');
    }
    return _confirmacion(
      AjustarStock(articuloId: a.id, nombre: a.nombre, anterior: anterior, nuevo: nuevo),
      'Revisa el ajuste de stock. Cambia el total del artículo en tu catálogo.',
    );
  }

  /// "Ana me pagó 50 dólares": elige el evento con saldo, valida el monto y
  /// calcula el estado nuevo como el Cotizador (DERCAS 15). Si el pago hace
  /// que el evento empiece a ocupar agenda, revalida la capacidad (RN-02).
  RespuestaAsistente _avanzarPago(_Tramite tr, ContextoVoz ctx) {
    if (ctx.finanzasProtegidas) {
      _tramite = null;
      return const RespuestaInfo('Tus finanzas están protegidas. Desbloquéalas en el Inicio y vuelve a pedírmelo.');
    }
    if (tr.eventoId == null) {
      var candidatos = ctx.eventos
          .where((e) => !EstadosEvento.cerrado(e.estado) && e.totalCentavos > 0 && e.saldoCentavos > 0)
          .toList();
      var aviso = '';
      if (tr.sujeto.isNotEmpty) {
        final filtrados = candidatos.where((e) => BuscadorVoz.parecido(tr.sujeto, e.clienteNombre) >= 0.5).toList();
        if (filtrados.isEmpty) {
          aviso = 'No encontré pedidos con saldo de "${tr.sujeto}". ';
        } else {
          candidatos = filtrados;
        }
        tr.sujeto = '';
      }
      if (candidatos.isEmpty) {
        _tramite = null;
        return const RespuestaInfo('No tienes pedidos con saldo pendiente para registrar un pago.');
      }
      if (candidatos.length == 1 && aviso.isEmpty) {
        tr
          ..eventoId = candidatos.first.id
          ..eventoEtiqueta = candidatos.first.etiqueta;
      } else {
        candidatos.sort((a, b) => a.fechaClave.compareTo(b.fechaClave));
        tr
          ..eligiendo = _Eleccion.evento
          ..opciones = [
            for (final e in candidatos.take(6)) OpcionVoz(e.id, '${e.etiqueta} · debe ${Dinero.formatear(e.saldoCentavos)}'),
          ];
        return RespuestaEleccion('$aviso¿A qué pedido corresponde el pago?', tr.opciones);
      }
    }
    final e = ctx.eventos.firstWhere((e) => e.id == tr.eventoId);
    if (tr.monto == null || tr.monto! <= 0) return _preguntar(tr, _Campo.monto, '¿De cuánto fue el pago? Debe ${Dinero.formatear(e.saldoCentavos)}.');
    if (tr.monto! > e.saldoCentavos) {
      tr.monto = null;
      return _preguntar(tr, _Campo.monto, 'El saldo de ese pedido es ${Dinero.formatear(e.saldoCentavos)}. ¿De cuánto fue el pago?');
    }
    final pagado = e.pagadoCentavos + tr.monto!;
    final nuevo = EstadosEvento.porPagos(actual: e.estado, totalCentavos: e.totalCentavos, pagadoCentavos: pagado);
    if (EstadosEvento.bloqueaCapacidad(nuevo) && !EstadosEvento.bloqueaCapacidad(e.estado)) {
      final r = Capacidad.validar(
        fechaClave: e.fechaClave,
        lineas: e.lineas,
        eventos: ctx.eventos.map((x) => x.ocupacion),
        stockTotales: ctx.stockTotales,
        limiteProduccionDiario: ctx.limiteProduccion,
        excluirId: e.id,
      );
      if (r.superaProduccion || r.faltantesStock.isNotEmpty) {
        _tramite = null;
        return RespuestaInfo(
          'No registré el pago: al reservar, ese día superaría tu capacidad. Revisa la fecha en la Agenda.',
          lineas: [
            if (r.superaProduccion) 'Límite de producción: ya hay ${r.pedidosProduccion} de ${r.limiteProduccion} pedidos.',
            for (final f in r.faltantesStock.entries) 'Stock insuficiente de ${f.key}: quedan ${f.value} libres.',
          ],
        );
      }
    }
    // Efectivo o transferencia (v2.23): si no lo dijo, se pregunta
    // (después de validar capacidad: si no se puede, no se pregunta).
    if (tr.metodoPago.isEmpty) {
      tr
        ..eligiendo = _Eleccion.metodoPago
        ..opciones = [for (final m in MetodosPago.todos) OpcionVoz(m, MetodosPago.etiqueta(m))];
      return RespuestaEleccion('¿Te pagó en efectivo o por transferencia?', tr.opciones);
    }
    return _confirmacion(
      RegistrarPago(
        eventoId: e.id,
        eventoEtiqueta: e.etiqueta,
        montoCentavos: tr.monto!,
        estadoNuevo: nuevo,
        saldoTrasPagoCentavos: e.totalCentavos - pagado,
        metodoPago: tr.metodoPago,
      ),
      'Revisa el pago antes de guardarlo.',
    );
  }
}
