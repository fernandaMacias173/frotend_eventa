import 'texto_voz.dart';

/// Reglas para consultar y registrar datos del negocio desde el asistente
/// (F13, DERCAS 19.6, v2.22): disponibilidad de días, inventario, clientes,
/// finanzas por periodo, pagos y stock. Lógica pura sobre texto ya
/// normalizado con [TextoVoz.normalizar].
class ReglasNegocioVoz {
  /// "por transferencia", "me depositó" → transferencia; "en efectivo",
  /// "en mano", "cash" → efectivo; si no lo dice, vacío (v2.23).
  static String metodoPago(String t) {
    if (RegExp(r'transferen|transfiri|deposit|por banco|al banco|a la cuenta').hasMatch(t)) return 'transferencia';
    if (RegExp(r'efectivo|en mano|cash|en billete|al contado|en plata').hasMatch(t)) return 'efectivo';
    return '';
  }

  ReglasNegocioVoz._();

  /// Palabras que hablan de días o de la agenda, nunca de un artículo ni de
  /// un cliente ("para el día", "para agendar una cita").
  static const palabrasDia = {
    'dia', 'dias', 'fecha', 'fechas', 'agenda', 'agendar', 'evento', 'eventos', 'cita', 'citas', 'espacio',
    'cupo', 'cupos', 'pedido', 'pedidos', 'reserva', 'reservas', 'compromiso', 'compromisos', 'entrega',
    'entregas', 'hoy', 'manana', 'semana', 'fin', 'libre', 'libres', 'disponible', 'disponibles', 'trabajo',
    'cotizacion', 'cotizaciones', 'clientes', 'cliente', 'recordatorios', 'algo', 'nada',
  };

  static const _articulos = {'el', 'la', 'los', 'las', 'mi', 'mis', 'tu', 'tus', 'un', 'una', 'unos', 'unas', 'algun', 'alguna', 'algunos', 'algunas', 'suficientes', 'suficiente'};

  static final _dinero = RegExp(r'\$|\bdolar(?:es)?\b|\busd\b|\bcentavos?\b');
  static final _verbosGasto = RegExp(r'\b(?:gaste|gasto|gastos|pague|compre)\b');

  /// Hay una fecha dicha (hoy, mañana, un día de la semana o una fecha).
  static final fechaDicha = RegExp(
    r'\b(?:hoy|manana|pasado manana|esta noche|esta tarde|lunes|martes|miercoles|jueves|viernes|sabado|domingo'
    r'|fin de semana|\d{1,2} de (?:enero|febrero|marzo|abril|mayo|junio|julio|agosto|septiembre|octubre|noviembre|diciembre)'
    r'|el (?:dia )?\d{1,2}|\d{1,2}/\d{1,2}|(?:en|dentro de) \d+ dias?|(?:en|dentro de) una semana)\b',
  );

  /// Pregunta por la semana completa ("¿qué días tengo libres esta semana?").
  static final semanaDicha = RegExp(r'\b(?:esta|la|proxima|toda la) semana\b|\bestos dias\b|\bproximos (?:7 )?dias\b');

  // ---------------------------------------------------------------- Clientes

  /// "Registra al cliente Carlos Pérez", "nuevo cliente Juan", "guarda a
  /// Pedro como cliente". No incluye pedidos ni eventos (esos ofrecen el
  /// registro dentro de su propio flujo).
  static final registrarCliente = RegExp(
    r'\b(?:registra(?:r|me|lo|la)?|agrega(?:r|me|lo|la)?|anade(?:lo|la)?|guarda(?:r|me|lo|la)?|crea(?:r|me)?|anota(?:r|me|lo|la)?'
    r'|ingresa(?:r|lo|la)?|apunta(?:r|me|lo|la)?|da(?:r)? de alta|alta)\b(?: (?:a|al|a la|el|la|un|una|nuevo|nueva|mi|otro|otra))*'
    r' (?:cliente|clienta)\b|\b(?:nuevo|nueva) (?:cliente|clienta)\b|\bcomo (?:nuevo |nueva |mi )?(?:cliente|clienta)\b',
  );
  static final _noEsCliente = RegExp(r'\b(?:pedido|cotizacion|proforma|evento|gasto|pago|abono|recordatorio|recuerdame)\b');

  static bool esRegistroCliente(String t) => registrarCliente.hasMatch(t) && !_noEsCliente.hasMatch(t);

  static final listarClientes = RegExp(
    r'\b(?:mis|todos (?:mis|los)|lista(?:r)?(?: de)?(?: mis| los)?|cuantos|que|ver(?: mis| los)?|muestrame(?: mis| los)?|dame(?: mis| los)?) clientes\b'
    r'|\bclientes (?:tengo|guardados|registrados|que tengo)\b',
  );

  /// "¿Quién tiene el número 0991234567?", "busca al cliente Ana".
  static final buscarCliente = RegExp(
    r'\bbusca(?:r|me)? (?:a |al |a la |el |la )?(?:cliente|clienta)\b|\b(?:quien|que cliente|de quien) (?:tiene|es)\b.*\d{6,}'
    r'|\b(?:cliente|clienta) con (?:el )?(?:numero|telefono|celular|whatsapp)\b',
  );

  /// "Historial de Ana", "pedidos de Luis", "¿qué me ha pedido Ana?".
  static final historialCliente = RegExp(
    r'\b(?:historial|historia|pedidos|eventos|compras|cotizaciones|reservas|trabajos) (?:de|del) '
    r'(?!(?:hoy|manana|esta|este|la semana|el mes|mes|semana|ayer|pasado)\b)(?:la |el )?(?:cliente |clienta )?([a-z][a-z ]*)$'
    r'|\bque (?:me )?ha (?:pedido|comprado|contratado|alquilado|cotizado) (?:la |el )?(?:cliente |clienta )?([a-z][a-z ]*)$',
  );

  /// Teléfono dicho: 7 a 15 dígitos, con espacios o guiones ("099 123 4567").
  static final telefono = RegExp(r'\+?\d(?:[ -]?\d){6,14}');

  static String? telefonoEn(String t) => telefono.firstMatch(t)?.group(0);

  /// Nombre del cliente a registrar: lo que queda sin verbos, artículos ni
  /// el teléfono.
  static String nombreClienteNuevo(String t) {
    var r = ' ${t.replaceAll(telefono, ' ')} ';
    r = r.replaceAll(
      RegExp(r' (?:con )?(?:el |su )?(?:numero|telefono|celular|whatsapp|cel|contacto)(?: de (?:contacto|telefono|celular))?(?: es| que es)?(?= )'),
      ' ',
    );
    r = r.replaceAll(
      RegExp(r' (?:registra(?:r|me|lo|la)?|agrega(?:r|me|lo|la)?|anade(?:lo|la)?|guarda(?:r|me|lo|la)?|crea(?:r|me)?|anota(?:r|me|lo|la)?'
          r'|ingresa(?:r|lo|la)?|apunta(?:r|me|lo|la)?|da(?:r)? de alta|alta|por favor|a nombre de|que se llama|llamad[oa]|se llama'
          r'|como|cliente|clienta|nuevo|nueva|mi|otro|otra|un|una|al|a la|a|el|la|de|en|mis|clientes|y)(?= )'),
      ' ',
    );
    return TextoVoz.recortar(r.replaceAll(RegExp(r'\s+'), ' ').trim());
  }

  /// Sujeto que en realidad es una fecha o una palabra de agenda ("para el
  /// día de hoy", "para agendar una cita"): no es un cliente.
  static bool noEsNombre(String sujeto) {
    final p = sujeto.split(' ').where((e) => e.isNotEmpty).toList();
    if (p.isEmpty) return true;
    return palabrasDia.contains(p.first) || fechaDicha.hasMatch(sujeto) || RegExp(r'\d').hasMatch(sujeto);
  }

  // -------------------------------------------------------------- Inventario

  static final _inventarioDirecto = RegExp(r'\b(?:inventario|stock|existencias?|materiales|material|ingredientes?|insumos?|bodega)\b');
  static final _alcanza = RegExp(r'\b(?:me )?alcanza(?:n|ria|rian|ra|ran)? (?:para|con) (.+)$');
  static final _hayDisponibles = RegExp(
    r'\b(?:hay|tengo|tienes|tenemos|queda|quedan|me quedan?|sobran?|me sobran?) ((?:\d+ )?[a-z]+(?: [a-z]+){0,2}) (?:disponibles?|libres?|suficientes?|en (?:bodega|stock|inventario))\b',
  );
  static final _cuantosHay = RegExp(r'\bcuant[oa]s ([a-z]+(?: [a-z]+){0,2}) (?:tengo|me quedan|quedan|hay|tienes|tenemos|me sobran|sobran)\b');
  static final _quedan = RegExp(r'\b(?:quedan|me quedan|todavia hay|aun hay|aun tengo|todavia tengo) ([a-z]+(?: [a-z]+){0,2})$');
  static final _hayCorto = RegExp(
    r'^(?:y |oye |dime )?(?:hay|tienes|tengo|tenemos|queda|quedan|me quedan?)(?: (?:algun[oa]s?|suficientes?))? ([a-z]+(?: [a-z]+){0,2})$',
  );

  /// Frase sin la fecha ni sus conectores finales ("para el", "o sí").
  static String sinFecha(String t) => t
      .replaceAll(fechaDicha, ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim()
      .replaceAll(RegExp(r'(?: (?:para|el|este|esta|de|del|o si|si|no))+$'), '');

  /// Grupo nominal sin artículos ni la fecha.
  static List<String> _nucleo(String grupo) => grupo
      .split(' ')
      .where((p) => p.isNotEmpty && !_articulos.contains(p) && !RegExp(r'^\d+$').hasMatch(p))
      .toList();

  static bool _hablaDeDias(String grupo) => _nucleo(grupo).any(palabrasDia.contains);

  /// "¿Hay sillas disponibles?", "¿qué materiales tengo?", "¿me alcanza
  /// para 30 mesas?", "¿quedan ingredientes?".
  static bool esConsultaInventario(String t) {
    if (_dinero.hasMatch(t) || _verbosGasto.hasMatch(t)) return false;
    if (_inventarioDirecto.hasMatch(t)) return true;
    final s = sinFecha(t);
    for (final re in [_alcanza, _hayDisponibles, _cuantosHay, _quedan, _hayCorto]) {
      final m = re.firstMatch(s);
      if (m != null && _nucleo(m.group(1)!).isNotEmpty && !_hablaDeDias(m.group(1)!)) return true;
    }
    return false;
  }

  static const _vaciasInventario = {
    'hay', 'tengo', 'tienes', 'tenemos', 'queda', 'quedan', 'me', 'sobran', 'sobra', 'disponibles', 'disponible', 'libres', 'libre',
    'suficientes', 'suficiente', 'cuantos', 'cuantas', 'cuanto', 'cuanta', 'alcanza', 'alcanzan', 'alcanzaria', 'alcanzarian', 'alcanzara',
    'para', 'con', 'en', 'el', 'la', 'los', 'las', 'de', 'del', 'mi', 'mis', 'inventario', 'stock', 'existencias', 'existencia', 'bodega',
    'que', 'si', 'o', 'no', 'todavia', 'aun', 'algun', 'alguna', 'algunos', 'algunas', 'unidades', 'unidad', 'materiales', 'material',
    'ingredientes', 'ingrediente', 'insumos', 'insumo', 'y', 'ver', 'dime', 'revisa', 'consulta', 'a', 'al', 'dia', 'fecha', 'tiene',
    'muestrame', 'lista', 'cual', 'cuales', 'es', 'son', 'esta', 'estan', 'todo', 'todos', 'todas', 'por', 'favor', 'un', 'una',
    'nos', 'te', 'le', 'se', 'puedo', 'puedes', 'ofrecer', 'alquilar', 'rentar', 'usar', 'contar', 'cuento',
  };

  /// Cantidad y artículo preguntados (sin la fecha). Artículo vacío: todo
  /// el inventario.
  static (int?, String) articuloConsultado(String resto) {
    final cantidad = RegExp(r'\b(\d+)\b').firstMatch(resto);
    final palabras = resto
        .replaceAll(RegExp(r'\b\d+\b'), ' ')
        .split(' ')
        .where((p) => p.isNotEmpty && !_vaciasInventario.contains(p))
        .toList();
    return (cantidad == null ? null : int.parse(cantidad.group(1)!), palabras.join(' '));
  }

  /// "Suma 20 sillas al inventario", "quita 5 mesas del stock",
  /// "actualiza el stock de sillas a 120".
  static final _stockFijo = RegExp(
    r'\b(?:actualiza|cambia|fija|pon|deja|ajusta|corrige)(?:r|le)? (?:el |mi )?(?:stock|inventario|existencias?|cantidad) (?:de|del|total de) (?:la |el |las |los )?([a-z][a-z ]*?) (?:a|en) (\d+)\b',
  );
  static final _stockSumar = RegExp(
    r'\b(?:suma(?:r|le|me)?|agrega(?:r|le|me)?|anade|anadele|aumenta(?:r|le)?|incrementa(?:r|le)?|registra(?:r|me)?|ingresa(?:r)?|mete(?:r)?'
    r'|pon(?:er|le)?|llegaron|entraron|compre|carga(?:r)?)\b',
  );
  static final _stockRestar = RegExp(
    r'\b(?:resta(?:r|le)?|quita(?:r|le)?|descuenta(?:r|le)?|saca(?:r|le)?|baja(?:r|le)?|elimina(?:r)?|se (?:rompieron|danaron|perdieron|dano|rompio|perdio))\b',
  );
  static final _destinoStock = RegExp(r'\b(?:al|del|en el|en mi|a mi|de mi|el|en|a|de)? ?(?:inventario|stock|existencias?|bodega)\b');

  static bool esAjusteStock(String t) {
    if (_dinero.hasMatch(t)) return false;
    if (_stockFijo.hasMatch(t)) return true;
    return _destinoStock.hasMatch(t) && (_stockSumar.hasMatch(t) || _stockRestar.hasMatch(t));
  }

  /// (artículo, cantidad, ¿es el total nuevo?). Cantidad negativa: restar.
  static (String, int?, bool) ajusteStock(String t) {
    final fijo = _stockFijo.firstMatch(t);
    if (fijo != null) return (TextoVoz.recortar(fijo.group(1)!), int.parse(fijo.group(2)!), true);
    final signo = _stockRestar.hasMatch(t) ? -1 : 1;
    final cantidad = RegExp(r'\b(\d+)\b').firstMatch(t);
    var r = t
        .replaceAll(_stockSumar, ' ')
        .replaceAll(_stockRestar, ' ')
        .replaceAll(_destinoStock, ' ')
        .replaceAll(RegExp(r'\b\d+\b'), ' ')
        .replaceAll(RegExp(r'\b(?:por favor|unidades?|mas|nuevas?|nuevos?|otr[oa]s?|me|le|hoy|ya)\b'), ' ');
    r = TextoVoz.recortar(r.replaceAll(RegExp(r'\s+'), ' ').trim());
    return (r, cantidad == null ? null : signo * int.parse(cantidad.group(1)!), false);
  }

  // ------------------------------------------------------------------ Agenda

  static final _pistaDia = RegExp(
    r'\b(?:disponib\w*|libres?|espacio|cupos?|ocupad[oa]s?|llen[oa]s?|tengo (?:algo|algun\w*|eventos?|pedidos?|entregas?|compromisos?|citas?|reservas?|trabajo|el dia|la fecha|ese dia|libre|espacio|disponible)'
    r'|hay (?:algo|algun\w*|eventos?|pedidos?|entregas?|reservas?|citas?|espacio|cupos?)|que (?:tengo|hay)|(?:como|que tal) (?:esta|va|anda) (?:mi |la )?agenda'
    r'|mi agenda|cuantos (?:eventos|pedidos)|que eventos|puedo (?:agendar|reservar|aceptar|tomar))\b',
  );
  static final _imperativo = RegExp(
    r'^(?:por favor )?(?:agenda(?:me|r)?|crea(?:r|me)?|registra(?:r|me)?|anota(?:r|me)?|apunta(?:r|me)?|reserva(?:r|me)?|guarda(?:r|me)?'
    r'|haz(?:me)?|pon(?:me)?|agrega(?:r|me)?|nuevo|nueva|recuerdame|avisame)\b',
  );

  /// "¿Para el día de hoy no tengo eventos disponibles o sí?", "¿tengo el
  /// día disponible mañana para agendar una cita?", "¿estoy libre el 15?".
  static bool esConsultaDia(String t) {
    if (_imperativo.hasMatch(t) || !_pistaDia.hasMatch(t)) return false;
    if (fechaDicha.hasMatch(t)) return true;
    // Sin un día concreto ("¿qué eventos tengo esta semana?" sigue siendo la
    // lista de próximos eventos): solo si pregunta por espacio libre.
    return RegExp(r'\b(?:dias?|fechas?|libres?|disponib\w*|espacio|cupos?|ocupad\w*|llen[oa]s?)\b').hasMatch(t);
  }

  // ---------------------------------------------------------------- Finanzas

  /// Consultas de ingresos, gastos y balance (sin montos dictados).
  static final _finanzas = RegExp(
    r'\b(?:ingresos?|ventas|cobros|balance|flujo de caja|entradas de dinero)\b'
    r'|cuanto (?:he |hemos )?(?:cobrado|cobre|vendido|vendi|facturado|ingresado|recibido|recibi|gastado|gaste|entrado)\b'
    r'|cuanto (?:me |nos )?(?:entro|ha entrado|han pagado)\b|\b(?:mis|los|cuantos|que|cuales) gastos\b|\bgastos (?:de|del|esta|este|hoy|he tenido|tengo|tuve)\b'
    r'|\btengo gastos\b',
  );

  static bool esConsultaFinanzas(String t) => !RegExp(r'\d').hasMatch(t) && _finanzas.hasMatch(t);

  /// `hoy`, `semana` o `mes` (por defecto).
  static String periodo(String t) {
    if (RegExp(r'\b(?:hoy|el dia de hoy|en el dia)\b').hasMatch(t)) return 'hoy';
    if (RegExp(r'\bsemana\b').hasMatch(t)) return 'semana';
    return 'mes';
  }

  static final pendientes = RegExp(
    r'\bpedidos? pendientes?\b|\bcotizaciones? (?:pendientes?|por cerrar|sin confirmar|abiertas?|por confirmar)\b'
    r'|\bque (?:tengo|hay|me queda) pendiente\b|\bque (?:pedidos|cotizaciones) (?:tengo|faltan|estan pendientes|me faltan)\b'
    r'|\bpendientes? (?:de|por) (?:confirmar|cerrar|cobro|cobrar)\b|^(?:mis )?pendientes$',
  );

  // ------------------------------------------------------------------- Pagos

  /// "Ana me pagó 50 dólares", "registra un abono de 100 de Luis".
  static final registrarPago = RegExp(
    r'\b(?:registra(?:r|me)?|anota(?:r|me)?|apunta(?:r|me)?|agrega(?:r)?|ingresa(?:r)?|suma(?:r)?) (?:un |una |el |la |otro |otra )?(?:pago|abono|anticipo|cobro|ingreso)\b'
    r'|\bme (?:pago|pagaron|abono|abonaron|deposito|depositaron|transfirio|transfirieron|dio|dieron|adelanto|adelantaron)\b'
    r'|\b(?:recibi|cobre)\b.*\d|\b(?:pago|abono|anticipo|adelanto) de \$? ?\d',
  );

  /// Cliente del pago: "de Ana", "Ana me pagó", "del evento de Luis".
  static String clientePago(String resto) {
    // "... en efectivo", "... por transferencia": el método no es parte del nombre (v2.23).
    resto = resto
        .replaceAll(RegExp(r' (?:en|por|con|al|a la|via) (?:efectivo|transferencia|deposito|banco|cuenta|mano|cash)\b'), '')
        .trim();
    final antes = RegExp(r'^(?:el |la |don |dona )?([a-z]+(?: [a-z]+)?) me (?:pago|pagaron|abono|abonaron|deposito|depositaron|transfirio|transfirieron|dio|dieron|adelanto|adelantaron)\b')
        .firstMatch(resto);
    if (antes != null && !palabrasDia.contains(antes.group(1)!.split(' ').first)) return antes.group(1)!;
    final de = RegExp(r'\b(?:de|del|para|a cuenta de|por)(?: (?:el|la|evento|pedido|cliente|clienta|de|del|don|dona))* ([a-z]+(?: [a-z]+)?)$').firstMatch(resto);
    if (de == null) return '';
    final nombre = TextoVoz.recortar(de.group(1)!.replaceAll(RegExp(r'\b(?:anticipo|abono|pago|cobro|ingreso|dolares?|efectivo|transferencia)\b'), ' ').trim());
    return noEsNombre(nombre) ? '' : nombre;
  }
}
