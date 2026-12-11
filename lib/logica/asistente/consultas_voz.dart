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
      return const RespuestaInfo('Tus finanzas están protegidas. Desbloquéalas en el Inicio para consultarlas.');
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
      return const RespuestaInfo('Tus finanzas están protegidas. Desbloquéalas en el Inicio para consultarlas.');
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

  /// Cliente más fiel: el que tiene más eventos Confirmados o Finalizados,
  /// la misma cuenta que usa la categoría CRM (DERCAS 10).
  RespuestaAsistente _clienteFiel(ContextoVoz ctx) {
    const cuentan = {EstadosEvento.confirmado, EstadosEvento.finalizado};
    final eventos = <String, int>{}, montos = <String, int>{}, nombres = <String, String>{};
    for (final e in ctx.eventos.where((e) => cuentan.contains(e.estado))) {
      eventos[e.clienteId] = (eventos[e.clienteId] ?? 0) + 1;
      montos[e.clienteId] = (montos[e.clienteId] ?? 0) + e.totalCentavos;
      nombres[e.clienteId] = e.clienteNombre;
    }
    if (eventos.isEmpty) {
      return const RespuestaInfo(
        'Aún no tienes eventos Confirmados o Finalizados. Cuando cierres tus primeros pedidos te diré quién es tu cliente más fiel.',
      );
    }
    // Más eventos primero; a igualdad, el de mayor monto y luego por nombre.
    final orden = eventos.keys.toList()
      ..sort((a, b) {
        final c = eventos[b]!.compareTo(eventos[a]!);
        if (c != 0) return c;
        final m = montos[b]!.compareTo(montos[a]!);
        return m != 0 ? m : nombres[a]!.compareTo(nombres[b]!);
      });
    String detalle(String id) {
      final n = eventos[id]!;
      final veces = n == 1 ? '1 evento' : '$n eventos';
      return ctx.finanzasProtegidas ? veces : '$veces · ${Dinero.formatear(montos[id]!)}';
    }

    final primero = orden.first;
    return RespuestaInfo(
      'Tu cliente más fiel es ${nombres[primero]}, con ${detalle(primero)}. ¡Cuídalo mucho!',
      lineas: [for (final (i, id) in orden.take(3).indexed) '${i + 1}. ${nombres[id]}: ${detalle(id)}'],
    );
  }

  /// Resumen rápido del negocio con lo que ya se muestra en Inicio. Las
  /// ganancias se ocultan si "Proteger Finanzas" está activo (v2.16).
  RespuestaAsistente _resumen(ContextoVoz ctx) {
    final hasta = Fechas.sumarDias(ctx.hoy, 7);
    final futuros = ctx.eventos.where((e) => e.fechaClave.compareTo(ctx.hoy) >= 0).toList()
      ..sort((a, b) => a.fechaClave.compareTo(b.fechaClave));
    final activos = futuros.where((e) => e.estado != EstadosEvento.borrador && !EstadosEvento.cerrado(e.estado)).toList();
    final semana = activos.where((e) => e.fechaClave.compareTo(hasta) <= 0).length;
    final borradores = futuros.where((e) => e.estado == EstadosEvento.borrador || e.estado == EstadosEvento.enviado).length;
    final porCobrar = ctx.eventos
        .where((e) => e.estado == EstadosEvento.reservaParcial)
        .fold(0, (s, e) => s + e.saldoCentavos);
    final mes = Fechas.nombreMes(int.parse(ctx.hoy.substring(5, 7))).toLowerCase();
    final proximo = activos.firstOrNull;
    return RespuestaInfo(
      proximo == null
          ? 'Así va tu negocio. No tienes eventos próximos reservados.'
          : 'Así va tu negocio. Tu próximo evento es el ${Fechas.conDiaSemana(proximo.fechaClave)} con ${proximo.clienteNombre}.',
      lineas: [
        'Eventos en los próximos 7 días: $semana',
        'Cotizaciones en Borrador o Enviadas por cerrar: $borradores',
        'Por cobrar: ${Dinero.formatear(porCobrar)}',
        if (ctx.finanzasProtegidas)
          'Ganancia del mes: protegida (desbloquéala en el Inicio)'
        else if (ctx.resumenMes case final r?)
          'Ganancia neta de $mes: ${Dinero.formatear(r.gananciaCentavos)}',
        'Clientes: ${ctx.clientes.length}',
        'Productos activos en el catálogo: ${ctx.productos.length}',
      ],
    );
  }

  static const _pedidosGuia = <String, String>{
    'Inicio': 'Pídeme: "Dame un resumen del negocio", "¿Qué pedidos tengo pendientes?" o "¿Cuánto me deben?"',
    'Agenda': 'Pídeme: "¿Tengo el día libre mañana?", "¿Qué días tengo libres esta semana?" o "Agenda un evento para Ana el sábado"',
    'Cotizador': 'Pídeme: "Crea un pedido para Ana de 20 sillas y 2 mesas para el sábado"',
    'Catálogo y Portafolio': 'Pídeme: "¿Hay sillas disponibles?", "¿Me alcanza para 30 mesas?" o "Suma 20 sillas al inventario"',
    'Clientes y Finanzas': 'Pídeme: "Registra al cliente Carlos Pérez con teléfono 0991234567", "Historial de Ana" o "¿Cuánto cobré esta semana?"',
    'Perfil del negocio': 'Pídeme: "Pon modo oscuro" o "Activa las figuras de fondo"',
  };

  RespuestaAsistente _guia(String seccion) => RespuestaInfo(
        '$seccion: ${GuiasSecciones.textos[seccion] ?? ''}',
        lineas: [?_pedidosGuia[seccion]],
      );

  static const _ejemplos = [
    '"¿Qué se alquila más?", "¿Qué me conviene promocionar?"',
    '"Mensaje de seguimiento para Ana", "Recuérdale el saldo a Luis", "Confirma la entrega a Carla"',
    '"Crea un pedido para Ana de 20 sillas y 2 mesas para el sábado"',
    '"¿Tengo el día disponible mañana?", "¿Qué días tengo libres esta semana?"',
    '"¿Hay sillas disponibles?", "¿Me alcanza para 30 mesas?", "¿Qué materiales tengo?"',
    '"Suma 20 sillas al inventario", "Deja el stock de mesas en 40"',
    '"Registra al cliente Carlos Pérez con teléfono 0991234567"',
    '"¿Qué clientes tengo?", "Historial de Ana", "¿Quién tiene el número 0991234567?"',
    '"Ana me pagó 50 dólares", "¿Cuánto cobré esta semana?", "¿Qué pedidos tengo pendientes?"',
    '"Agenda un evento para Ana Vera el sábado a las 5 de la tarde"',
    '"Recuérdame comprar hielo mañana a las 9 de la mañana"',
    '"50 platos a 10 dólares y 5 mesas a 15 dólares"',
    '"Gasté 20 dólares en hielo para el evento de Ana"',
    '"¿Qué eventos tengo?", "¿Cuánto me deben?", "¿Cuánto debe Ana?"',
    '"¿Quién es mi cliente más fiel?", "Dame un resumen del negocio"',
    '"¿Cuánto gané este mes?", "Teléfono de Ana"',
    '"¿Cómo va la caja del mes?", "Fija el presupuesto del mes en 500 dólares"',
    '"Pon modo oscuro", "Activa las figuras de fondo", "Activa los detalles festivos"',
    '"¿Cómo uso la Agenda?", "¿Para qué sirve el Cotizador?"',
  ];

  /// Ayuda general y respuesta amable cuando no se reconoce la frase.
  RespuestaAsistente _ayuda(String? noEntendido) => noEntendido == null
      ? const RespuestaInfo('Puedo ayudarte con esto:', lineas: _ejemplos)
      : RespuestaInfo(
          'Todavía no sé cómo ayudarte con "$noEntendido", pero puedo hacer muchas cosas por ti: '
          'crear pedidos, revisar tu agenda y tu inventario, registrar clientes y pagos, contarte cómo va tu negocio, '
          'explicarte cada pestaña o cambiar la apariencia de la app. Prueba con alguna de estas:',
          lineas: const [
            '"Crea un pedido para Ana de 20 sillas y 2 mesas para el sábado"',
            '"¿Tengo el día libre mañana?", "¿Hay sillas disponibles?"',
            '"¿Qué se alquila más?", "Mensaje de seguimiento para Ana"',
            '"Registra al cliente Carlos Pérez con teléfono 0991234567"',
            '"¿Quién es mi cliente más fiel?", "Dame un resumen del negocio"',
            '"¿Cómo uso la Agenda?", "Pon modo oscuro"',
            'O di "ayuda" para ver todo lo que sé hacer.',
          ],
        );
}
