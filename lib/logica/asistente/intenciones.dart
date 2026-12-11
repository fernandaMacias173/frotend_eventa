import 'apariencia_voz.dart';
import 'fechas_voz.dart';
import 'intenciones_negocio.dart';
import 'presupuesto_voz.dart';
import 'texto_voz.dart';

enum TipoIntencion {
  confirmar,
  cancelar,
  ayuda,
  saludo,
  agradecer,
  guiaSeccion,
  cambiarApariencia,
  crearPedido,
  consultarClienteFiel,
  resumenNegocio,
  agendarEvento,
  crearRecordatorio,
  registrarGasto,
  presupuesto,
  consultarProximos,
  consultarPorCobrar,
  consultarDeudaCliente,
  consultarGanancia,
  consultarCaja,
  ajustarCaja,
  buscarContacto,
  // v2.22: consultas y registros con los datos guardados del negocio.
  registrarCliente,
  listarClientes,
  buscarCliente,
  historialCliente,
  consultarInventario,
  ajustarStock,
  consultarDia,
  consultarFinanzas,
  consultarPendientes,
  registrarPago,
  // v2.26: Flexi analiza ventas y prepara mensajes de WhatsApp.
  recomendarVentas,
  mensajeCliente,
  desconocido,
}

/// Lo que se entendió de una frase, sin tocar datos del negocio.
class Intencion {
  const Intencion({
    required this.tipo,
    required this.texto,
    required this.fecha,
    this.sujeto = '',
    this.concepto = '',
    this.montoCentavos,
    this.lineas = const [],
    this.nombreAyudante = '',
    this.apariencia,
    this.seccion = '',
    this.cantidad,
    this.producto = '',
    this.telefono = '',
    this.periodo = 'mes',
    this.esTotal = false,
  });

  final TipoIntencion tipo;

  /// Frase normalizada completa.
  final String texto;
  final FechaHoraVoz fecha;

  /// Cliente o contacto mencionado ("para Ana Vera").
  final String sujeto;

  /// Título del evento o recordatorio, o concepto del gasto.
  final String concepto;
  final int? montoCentavos;
  final List<LineaDictada> lineas;
  final String nombreAyudante;

  /// Cambio de apariencia pedido ("pon modo oscuro").
  final CambioApariencia? apariencia;

  /// Pestaña de la que se pide la guía ("Agenda").
  final String seccion;

  /// Cantidad preguntada o a sumar ("¿me alcanza para 30 mesas?"). En un
  /// ajuste de stock es negativa al restar.
  final int? cantidad;

  /// Artículo del inventario mencionado ("sillas"); vacío: todo.
  final String producto;

  /// Teléfono dictado al registrar un cliente.
  final String telefono;

  /// `hoy`, `semana` o `mes` en las consultas de finanzas.
  final String periodo;

  /// Ajuste de stock con el total nuevo ("deja el stock de sillas en 120").
  final bool esTotal;
}

/// Analizador de intenciones por reglas (F13, DERCAS 19.6). Sin servicios
/// externos ni APIs de pago: funciona sin conexión.
class AnalizadorIntenciones {
  AnalizadorIntenciones._();

  static final _confirmar = RegExp(
    r'^(?:si|claro|confirmar?|confirmo|confirma|guardar?|guardalo|guarda|dale|correcto|ok|okay|de acuerdo|hazlo|adelante|perfecto)'
    r'(?: (?:si|confirmar?|confirmo|confirma|guardar?|guardalo|guarda|por favor|dale|hazlo|y guardar?))*$',
  );
  static final _cancelar = RegExp(
    r'^(?:no|cancelar?|cancela|corregir|corrige|olvidalo|olvida(?: eso)?|detente|nada|mejor no)(?: (?:no|cancelar?|cancela|gracias|por favor|eso))*$',
  );

  /// Pestaña nombrada en "¿cómo uso la Agenda?" → clave de la guía.
  static final _seccion = RegExp(
    r'(?:como (?:uso|usar|se usa|funciona|manejo|trabajo con)|para que sirve|que (?:hago|puedo hacer|veo|significa) en'
    r'|ayuda(?:me)? (?:con|en|de|para)|explicame|guia (?:de|del|para)|que es) (?:la |el |mi |las |los )?'
    r'(?:pestana |seccion |pantalla )?(?:de |del )?(inicio|agenda|cotizador|catalogo|portafolio|clientes|finanzas|perfil)\b',
  );
  static const _guias = {
    'inicio': 'Inicio',
    'agenda': 'Agenda',
    'cotizador': 'Cotizador',
    'catalogo': 'Catálogo y Portafolio',
    'portafolio': 'Catálogo y Portafolio',
    'clientes': 'Clientes y Finanzas',
    'finanzas': 'Clientes y Finanzas',
    'perfil': 'Perfil del negocio',
  };

  /// "Crea un pedido", "agrega una cotización", "nueva proforma para Ana".
  static final _pedido = RegExp(
    r'\b(?:crea(?:r|me)?|agrega(?:r|me)?|anade|haz(?:me)?|registra(?:r|me)?|arma(?:r|me)?|genera(?:r|me)?|toma(?:r|me)?'
    r'|anota(?:r|me)?|ingresa(?:r)?|quiero|necesito|nuevo|nueva) (?:(?:un|una|el|la|otro|otra|nuevo|nueva|mi) )*'
    r'(?:pedido|cotizacion|proforma|orden)(?: nuevo| nueva)?\b|^(?:pedido|cotizacion|proforma) (?:para|de|a nombre)',
  );

  /// v2.26: "mensaje de seguimiento para Ana", "recuérdale el saldo a
  /// Luis", "confirma la entrega a Carla", "pídele el anticipo a Ana".
  static final _mensajeCliente = RegExp(
    r'\b(?:mensaje|whatsapp|wasap|escribele|escribirle|redacta(?:me)?)\b.*\b(?:seguimiento|recordatorio|saldo|anticipo|abono|pago|entrega|confirm\w*|cotizacion|proforma)\b'
    r'|\b(?:recuerdale|recordarle|cobrale|hazle|dale|confirmale|pidele)\b.*\b(?:seguimiento|saldo|pago|anticipo|abono|entrega|cotizacion)\b'
    r'|\bhaz (?:un )?seguimiento\b|\bseguimiento (?:a|al|para)\b|\bconfirma(?:le)? (?:la )?entrega\b',
  );

  /// Clase de mensaje pedido (v2.26).
  static String tipoMensaje(String t) {
    if (RegExp(r'anticipo|reserv|separ').hasMatch(t)) return 'anticipo';
    if (RegExp(r'saldo|cobr|pago|abono|debe').hasMatch(t)) return 'saldo';
    if (RegExp(r'entrega|confirm').hasMatch(t)) return 'entrega';
    if (RegExp(r'cotizacion|proforma|detalle').hasMatch(t)) return 'cotizacion';
    return 'seguimiento';
  }

  /// Cliente del mensaje: lo que va tras "para"/"a" al final, o lo que queda
  /// sin las palabras de orden.
  static String clienteMensaje(String t) {
    final m = RegExp(r'\b(?:para|a|al)(?: la| el)?(?: cliente| clienta)? ([a-z][a-z ]*)$').firstMatch(t);
    final candidato = m == null ? '' : TextoVoz.recortar(m.group(1)!);
    final quitar = RegExp(
      r'\b(?:mensaje|whatsapp|wasap|escribele|escribirle|redacta|redactame|prepara|preparame|envia|enviale|manda|mandale|un|una|el|la|los|de|del|para|a|al|por|con|su|sus|mi|cliente|clienta'
      r'|seguimiento|recordatorio|saldo|anticipo|abono|pago|entrega|confirmacion|confirma|confirmale|cotizacion|proforma|detalle|detallada'
      r'|recuerdale|recordarle|cobrale|hazle|haz|dale|pidele|que|pendiente|evento|pedido)\b',
    );
    String limpio(String x) => TextoVoz.recortar(x.replaceAll(quitar, ' ').replaceAll(RegExp(r'\s+'), ' ').trim());
    final c = limpio(candidato);
    return c.isNotEmpty ? c : limpio(t);
  }

  static final _reglasTexto = <(TipoIntencion, RegExp)>[
    (TipoIntencion.saludo, RegExp(r'^(?:hola|holi|buenas|buenos dias|buenas tardes|buenas noches|hey|que tal|saludos)(?: (?:asistente|eventaflex|que tal|como estas))*$')),
    (TipoIntencion.agradecer, RegExp(r'^(?:muchas |mil )?gracias(?: (?:asistente|por todo|por la ayuda|eventaflex))*$')),
    (TipoIntencion.guiaSeccion, _seccion),
    (TipoIntencion.ayuda, RegExp(r'^(?:ayuda|que puedes hacer|que sabes hacer|como funciona|como te uso|como uso la app|guia rapida|tutorial|que haces)')),
    (TipoIntencion.cambiarApariencia, AparienciaVoz.pide),
    (TipoIntencion.crearPedido, _pedido),
    (TipoIntencion.mensajeCliente, _mensajeCliente),
    // v2.26: "¿qué se alquila más?", "¿qué me conviene promocionar?".
    (TipoIntencion.recomendarVentas, RegExp(
      r'\bque (?:es lo que )?(?:se )?(?:alquila|alquilo|vende|vendo|renta|rento|piden|pide|sale)(?:n)? mas\b'
      r'|\b(?:lo )?mas (?:alquilado|vendido|pedido|rentado)\b|\bproductos? (?:estrella|top)\b'
      r'|\b(?:que|cual) (?:producto |combo |articulo )?(?:me )?(?:deja|da|genera|produce) mas\b'
      r'|\bque (?:me )?(?:conviene|deberia|debo|puedo) promocionar\b|\bque promociono\b|\brecomienda(?:me|s|ciones?)?\b|\brecomendacion(?:es)?\b'
      r'|\banaliza (?:mi |el )?negocio\b|\b(?:ideas|consejos?) para vender\b',
    )),
    (TipoIntencion.consultarClienteFiel, RegExp(
      r'clientes? (?:mas )?(?:fiel(?:es)?|frecuentes?|leal(?:es)?|importantes?|recurrentes?|top)|mejor(?:es)? clientes?'
      r'|quien (?:me )?(?:compra|contrata|pide|alquila) mas|(?:principal|primer) cliente',
    )),
    // Caja del mes (v2.16): antes que "presupuesto" (cálculo rápido) y "gastos".
    (TipoIntencion.ajustarCaja, RegExp(
      r'(?:ajusta|cambia|fija|pon|sube|baja|establece|define|modifica)(?:r|me)? (?:el |mi |la )?(?:presupuesto|tope|caja)(?: mensual| del mes| operativo| de gastos)?\b'
      r'|(?:presupuesto|tope) (?:mensual|del mes|operativo|de gastos) (?:a|en|de) \$? ?\d',
    )),
    (TipoIntencion.consultarCaja, RegExp(
      r'presupuesto (?:mensual|del mes|operativo|de gastos)|caja del mes|tope (?:mensual|del mes|de gastos)'
      r'|cuanto (?:me )?queda (?:del|de mi|en la|en mi) (?:presupuesto|caja|tope)|(?:como va|como esta) (?:mi |la )?caja',
    )),
    (TipoIntencion.resumenNegocio, RegExp(
      r'resumen|como (?:va|esta|anda) (?:mi |el )?negocio|como (?:voy|vamos|estoy)\b|estado (?:de mi|del) negocio|panorama|balance general',
    )),
    (TipoIntencion.consultarDeudaCliente, RegExp(r'cuanto (?:me )?debe |saldo (?:pendiente )?de (?!mis|los)|cuanto le falta (?:pagar )?a ')),
    (TipoIntencion.consultarPorCobrar, RegExp(r'por cobrar|cuanto me deben|que me deben|saldos? pendientes?|cuanto tengo pendiente')),
    (TipoIntencion.consultarGanancia, RegExp(r'ganancia|\bgane\b|utilidad|cuanto (?:he )?ganado|como van (?:mis )?finanzas')),
    (TipoIntencion.buscarContacto, RegExp(r'\b(?:contacto|telefono|numero|whatsapp|correo) (?:de |del )')),
    (TipoIntencion.crearRecordatorio, RegExp(r'recuerdame|recordarme|recordatorio|avisame|recuerda ')),
    (TipoIntencion.registrarGasto, RegExp(r'\bgaste\b|\bgasto\b|\bgastos\b|\bpague\b|\bcompre\b|anota(?:r)? (?:un )?gasto')),
    (TipoIntencion.consultarProximos, RegExp(r'(?:que|cuales|cuantos) (?:eventos )?tengo|proximos eventos|eventos (?:de |para )?(?:esta semana|hoy|manana|proximos)|mi agenda|que hay en (?:la|mi) agenda|que eventos')),
    (TipoIntencion.presupuesto, RegExp(r'calcula|cotiza|presupuesto|cotizacion|cuanto (?:sale|cuesta|seria|costaria)')),
    (TipoIntencion.agendarEvento, RegExp(r'\bagenda\b|agendar|agendame|\bevento\b|reserva(?:r)? |apunta')),
  ];

  static bool Function(String) _re(TipoIntencion tipo) =>
      _reglasTexto.firstWhere((r) => r.$1 == tipo).$2.hasMatch;

  /// Orden de evaluación: la primera regla que coincide gana. Las consultas
  /// de disponibilidad e inventario van antes que agendar o cotizar para
  /// que "¿tengo el día libre mañana para agendar?" no se lea como orden.
  static final _reglas = <(TipoIntencion, bool Function(String))>[
    for (final t in [
      TipoIntencion.saludo,
      TipoIntencion.agradecer,
      TipoIntencion.guiaSeccion,
      TipoIntencion.ayuda,
      TipoIntencion.cambiarApariencia,
      TipoIntencion.mensajeCliente,
    ])
      (t, _re(t)),
    (TipoIntencion.registrarCliente, ReglasNegocioVoz.esRegistroCliente),
    (TipoIntencion.crearPedido, _re(TipoIntencion.crearPedido)),
    (TipoIntencion.ajustarStock, ReglasNegocioVoz.esAjusteStock),
    for (final t in [
      TipoIntencion.consultarClienteFiel,
      TipoIntencion.recomendarVentas,
      TipoIntencion.ajustarCaja,
      TipoIntencion.consultarCaja,
      TipoIntencion.resumenNegocio,
      TipoIntencion.consultarDeudaCliente,
      TipoIntencion.consultarPorCobrar,
    ])
      (t, _re(t)),
    (TipoIntencion.consultarPendientes, ReglasNegocioVoz.pendientes.hasMatch),
    (TipoIntencion.consultarGanancia, _re(TipoIntencion.consultarGanancia)),
    (TipoIntencion.consultarFinanzas, ReglasNegocioVoz.esConsultaFinanzas),
    (TipoIntencion.registrarPago, ReglasNegocioVoz.registrarPago.hasMatch),
    (TipoIntencion.buscarContacto, _re(TipoIntencion.buscarContacto)),
    (TipoIntencion.buscarCliente, ReglasNegocioVoz.buscarCliente.hasMatch),
    (TipoIntencion.listarClientes, ReglasNegocioVoz.listarClientes.hasMatch),
    (TipoIntencion.historialCliente, ReglasNegocioVoz.historialCliente.hasMatch),
    (TipoIntencion.crearRecordatorio, _re(TipoIntencion.crearRecordatorio)),
    (TipoIntencion.registrarGasto, _re(TipoIntencion.registrarGasto)),
    (TipoIntencion.consultarInventario, ReglasNegocioVoz.esConsultaInventario),
    (TipoIntencion.consultarDia, ReglasNegocioVoz.esConsultaDia),
    for (final t in [TipoIntencion.consultarProximos, TipoIntencion.presupuesto, TipoIntencion.agendarEvento]) (t, _re(t)),
  ];

  static TipoIntencion clasificar(String t) {
    if (_confirmar.hasMatch(t)) return TipoIntencion.confirmar;
    if (_cancelar.hasMatch(t)) return TipoIntencion.cancelar;
    for (final (tipo, coincide) in _reglas) {
      if (coincide(t)) return tipo;
    }
    // "50 platos a 10 dólares" sin palabra de orden también es presupuesto.
    final sinCliente = t.replaceFirst(RegExp(r' para [a-z ]+$'), '');
    if (PresupuestoVoz.extraer(sinCliente).any((l) => l.precioCentavos != null)) return TipoIntencion.presupuesto;
    return TipoIntencion.desconocido;
  }

  /// [texto] tal como se dictó o escribió. [hoy]: `AAAA-MM-DD`.
  static Intencion analizar(String texto, String hoy) {
    final t = TextoVoz.normalizar(texto);
    final tipo = clasificar(t);
    final fecha = FechasVoz.extraer(t, hoy);
    return switch (tipo) {
      TipoIntencion.agendarEvento => _evento(tipo, t, fecha),
      TipoIntencion.crearRecordatorio => _recordatorio(tipo, t, fecha),
      TipoIntencion.registrarGasto => _gasto(tipo, t, fecha),
      TipoIntencion.presupuesto => _presupuesto(tipo, t, fecha),
      TipoIntencion.crearPedido => _pedidoDictado(tipo, t, fecha),
      TipoIntencion.cambiarApariencia => Intencion(tipo: tipo, texto: t, fecha: fecha, apariencia: AparienciaVoz.extraer(t)),
      TipoIntencion.guiaSeccion => Intencion(tipo: tipo, texto: t, fecha: fecha, seccion: _guias[_seccion.firstMatch(t)!.group(1)]!),
      TipoIntencion.ajustarCaja => Intencion(tipo: tipo, texto: t, fecha: fecha, montoCentavos: monto(t)?.$1),
      TipoIntencion.consultarDeudaCliente => Intencion(
          tipo: tipo, texto: t, fecha: fecha,
          sujeto: _tras(t, RegExp(r'(?:cuanto (?:me )?debe|saldo (?:pendiente )?de|cuanto le falta (?:pagar )?a) (?:el |la )?(?:cliente )?(.+)$')),
        ),
      TipoIntencion.buscarContacto => Intencion(
          tipo: tipo, texto: t, fecha: fecha,
          sujeto: _tras(t, RegExp(r'(?:contacto|telefono|numero|whatsapp|correo) (?:de |del )(?:la |el )?(?:cliente )?(.+)$')),
        ),
      TipoIntencion.registrarCliente => Intencion(
          tipo: tipo, texto: t, fecha: fecha,
          sujeto: TextoVoz.restaurar(texto, ReglasNegocioVoz.nombreClienteNuevo(t)),
          telefono: ReglasNegocioVoz.telefonoEn(t) ?? '',
        ),
      TipoIntencion.buscarCliente => Intencion(
          tipo: tipo, texto: t, fecha: fecha,
          telefono: ReglasNegocioVoz.telefonoEn(t) ?? '',
          sujeto: TextoVoz.recortar(t
              .replaceAll(ReglasNegocioVoz.telefono, ' ')
              .replaceAll(RegExp(r'\b(?:busca(?:r|me)?|quien|que|de|tiene|es|el|la|al|a|cliente|clienta|clientes|con|numero|telefono|celular|whatsapp|este|ese|mis|entre)\b'), ' ')
              .replaceAll(RegExp(r'\s+'), ' ')
              .trim()),
        ),
      TipoIntencion.historialCliente => Intencion(
          tipo: tipo, texto: t, fecha: fecha,
          sujeto: TextoVoz.recortar(() {
            final m = ReglasNegocioVoz.historialCliente.firstMatch(t)!;
            return m.group(1) ?? m.group(2) ?? '';
          }()),
        ),
      TipoIntencion.consultarInventario => () {
          final (cantidad, producto) = ReglasNegocioVoz.articuloConsultado(fecha.resto);
          return Intencion(tipo: tipo, texto: t, fecha: fecha, cantidad: cantidad, producto: producto);
        }(),
      TipoIntencion.ajustarStock => () {
          final (producto, cantidad, total) = ReglasNegocioVoz.ajusteStock(t);
          return Intencion(tipo: tipo, texto: t, fecha: fecha, producto: producto, cantidad: cantidad, esTotal: total);
        }(),
      TipoIntencion.consultarFinanzas => Intencion(tipo: tipo, texto: t, fecha: fecha, periodo: ReglasNegocioVoz.periodo(t)),
      TipoIntencion.registrarPago => () {
          var r = fecha.resto;
          final hallado = monto(r);
          if (hallado != null) r = r.replaceRange(hallado.$2.start, hallado.$2.end, ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
          return Intencion(
            tipo: tipo, texto: t, fecha: fecha, montoCentavos: hallado?.$1,
            sujeto: ReglasNegocioVoz.clientePago(r),
          );
        }(),
      TipoIntencion.mensajeCliente => Intencion(
          tipo: tipo, texto: t, fecha: fecha, sujeto: clienteMensaje(fecha.resto), concepto: tipoMensaje(t)),
      _ => Intencion(tipo: tipo, texto: t, fecha: fecha),
    };
  }

  /// Respuesta a "Dime cantidades y precios": siempre se lee como presupuesto.
  static Intencion comoPresupuesto(String texto, String hoy) {
    final t = TextoVoz.normalizar(texto);
    return _presupuesto(TipoIntencion.presupuesto, t, FechasVoz.extraer(t, hoy));
  }

  static String _tras(String t, RegExp re) => TextoVoz.recortar(re.firstMatch(t)?.group(1) ?? '');

  /// Quita las palabras de orden y separa "para cliente".
  static (String, String) _conceptoYCliente(String resto, RegExp ordenes) {
    var r = resto.replaceAll(ordenes, ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
    var sujeto = '';
    final para = RegExp(r'(?:^| )(?:para|con|del cliente|de la clienta|cliente) (?:el |la |don |dona )?(?:cliente |clienta )?([a-z][a-z ]*)$').firstMatch(r);
    // "para el día de hoy", "para agendar una cita": no son clientes.
    if (para != null && !ReglasNegocioVoz.noEsNombre(TextoVoz.recortar(para.group(1)!))) {
      sujeto = TextoVoz.recortar(para.group(1)!);
      r = r.substring(0, para.start);
    }
    return (TextoVoz.capitalizar(TextoVoz.recortar(r)), sujeto);
  }

  static Intencion _evento(TipoIntencion tipo, String t, FechaHoraVoz f) {
    var (concepto, sujeto) = _conceptoYCliente(
      f.resto,
      RegExp(r'\b(?:guarda(?:me)?|anota(?:me)?|apunta(?:me)?|agenda(?:me|r)?|crea(?:r)?|registra(?:r)?|reserva(?:r)?|en|la|mi|un|una|nuevo|nueva|evento|por favor)\b'),
    );
    // "la boda de Ana": si no se dijo "para", el cliente puede ir tras "de".
    if (sujeto.isEmpty) {
      final de = RegExp(r'^(.+?) de ([a-z][a-z ]+)$').firstMatch(concepto.toLowerCase());
      if (de != null) {
        concepto = TextoVoz.capitalizar(de.group(1)!);
        sujeto = de.group(2)!.trim();
      }
    }
    return Intencion(tipo: tipo, texto: t, fecha: f, concepto: concepto, sujeto: sujeto);
  }

  static Intencion _recordatorio(TipoIntencion tipo, String t, FechaHoraVoz f) {
    // El título se conserva completo ("comprar flores para Ana").
    final concepto = TextoVoz.capitalizar(TextoVoz.recortar(f.resto.replaceFirst(
      RegExp(r'^(?:(?:crea(?:me)?|pon(?:me)?|agrega|un|una|nuevo|recordatorio|recuerdame|recordarme|recuerda|avisame|que|de|para|por favor) )+'),
      '',
    ).replaceAll(RegExp(r' por favor$'), '')));
    return Intencion(tipo: tipo, texto: t, fecha: f, concepto: concepto);
  }

  static final _montoConMoneda = RegExp(
    r'\$ ?(\d+(?:[.,]\d{1,2})?)(?: con (\d{1,2})(?: centavos?)?)?|(\d+(?:[.,]\d{1,2})?) ?(?:dolar(?:es)?|usd|\$)(?: con (\d{1,2})(?: centavos?)?)?',
  );
  static final _montoSolo = RegExp(r'(\d+(?:[.,]\d{1,2})?)');

  /// Monto del gasto: primero el que lleva "dólares" o "$" ("compré 3 bolsas
  /// por 20 dólares" → 20), si no, el primer número.
  static (int, Match)? monto(String r) {
    final c = _montoConMoneda.firstMatch(r);
    if (c != null) {
      final v = PresupuestoVoz.centavos(c.group(1) ?? c.group(3)!, c.group(2) ?? c.group(4));
      return v == null ? null : (v, c);
    }
    final s = _montoSolo.firstMatch(r);
    if (s == null) return null;
    final v = PresupuestoVoz.centavos(s.group(1)!);
    return v == null ? null : (v, s);
  }

  static Intencion _gasto(TipoIntencion tipo, String t, FechaHoraVoz f) {
    var r = f.resto;
    final hallado = AnalizadorIntenciones.monto(r);
    final monto = hallado?.$1;
    if (hallado != null) r = r.replaceRange(hallado.$2.start, hallado.$2.end, ' ');
    // Evento: "para/del evento de Ana" → cliente del evento.
    var sujeto = '';
    final ev = RegExp(r'(?:para|del|en|de) (?:el |la )?(?:evento|pedido|boda|cumpleanos|fiesta) (?:de |del )?(?:la |el )?([a-z][a-z ]*)$').firstMatch(r);
    if (ev != null) {
      sujeto = TextoVoz.recortar(ev.group(1)!);
      r = r.substring(0, ev.start);
    }
    final ayudante = RegExp(r'(?:al ayudante|a la ayudante|al mesero|a la mesera|ayudante|le pague a|pague a) ([a-z]+(?: [a-z]+)?)').firstMatch(r);
    final nombreAyudante = ayudante == null ? '' : TextoVoz.capitalizar(ayudante.group(1)!.replaceAll(RegExp(r' (?:por|de|en|para)$'), ''));
    final concepto = TextoVoz.capitalizar(TextoVoz.recortar(r
        .replaceAll(RegExp(r'\b(?:registra(?:r)?|anota(?:r)?|un|una|gaste|gasto|gastos|pague|compre|de|en|por|dolar(?:es)?|monto|el|la|nuevo)\b'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim()));
    return Intencion(
      tipo: tipo, texto: t, fecha: f, montoCentavos: monto, sujeto: sujeto,
      concepto: concepto, nombreAyudante: nombreAyudante,
    );
  }

  static Intencion _presupuesto(TipoIntencion tipo, String t, FechaHoraVoz f) {
    var r = f.resto;
    var sujeto = '';
    final para = RegExp(r' para (?:el |la )?(?:cliente )?([a-z][a-z ]*)$').firstMatch(r);
    if (para != null) {
      sujeto = TextoVoz.recortar(para.group(1)!);
      r = r.substring(0, para.start);
    }
    return Intencion(tipo: tipo, texto: t, fecha: f, sujeto: sujeto, lineas: PresupuestoVoz.extraer(r));
  }

  static const _cortes = r'(?:de|con|y|para|por|el|la|que|del|en|a)';

  /// Pedido dictado: cliente tras "para", productos con cantidad y fecha
  /// ("crea un pedido para Ana de 20 sillas y 2 mesas para el sábado").
  static Intencion _pedidoDictado(TipoIntencion tipo, String t, FechaHoraVoz f) {
    var r = ' ${f.resto.replaceFirst(_pedido, ' ').replaceAll(RegExp(r'\bpor favor\b'), ' ')} '.replaceAll(RegExp(r'\s+'), ' ');
    var sujeto = '';
    final para = RegExp(
      ' (?:para|a nombre de|del cliente|de la clienta|cliente|clienta) (?:(?:el|la|don|dona|cliente|clienta|senor|senora|nuevo|nueva) )*'
      '((?!$_cortes\\b)[a-z]+(?: (?!$_cortes\\b)[a-z]+)*)(?= )',
    ).firstMatch(r);
    if (para != null && !ReglasNegocioVoz.noEsNombre(TextoVoz.recortar(para.group(1)!))) {
      sujeto = TextoVoz.recortar(para.group(1)!);
      r = r.replaceRange(para.start, para.end, ' ');
    }
    // Lo que queda: "de 20 sillas y 2 mesas para" → solo los productos.
    r = r
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim()
        .replaceFirst(RegExp(r'^(?:(?:de|con|que lleve|que lleva|lleva|por|y) )+'), '')
        .replaceFirst(RegExp(r'(?: (?:para|el|la|de|del|con|y))+$'), '');
    return Intencion(tipo: tipo, texto: t, fecha: f, sujeto: sujeto, lineas: PresupuestoVoz.extraer(r));
  }

  /// Tipo de gasto según las palabras dichas (DERCAS 11, `TiposGasto`).
  static String tipoGasto(String texto, {bool hayAyudante = false}) {
    if (hayAyudante || RegExp(r'ayudante|mesero|mesera|pague a').hasMatch(texto)) return 'ayudante';
    if (RegExp(r'taxi|gasolina|combustible|flete|transporte|pasaje|movilizacion|camioneta').hasMatch(texto)) return 'transporte';
    if (RegExp(r'\bdano|roto|rota|rompio|reparacion|arreglo').hasMatch(texto)) return 'dano';
    if (RegExp(r'compre|insumo|material|harina|hielo|flores|globos|ingrediente').hasMatch(texto)) return 'insumo';
    return 'otro';
  }
}

