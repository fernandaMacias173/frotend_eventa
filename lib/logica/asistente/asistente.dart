import '../../core/utilidades/dinero.dart';
import '../../core/utilidades/fechas.dart';
import '../cotizacion.dart';
import '../clientes.dart' show ReglasClientes;
import '../finanzas.dart';
import '../ocupacion_dia.dart';
import '../perfil_rubro.dart' show PerfilRubro, TipoRubro;
import '../apariencia.dart' show Temporadas;
import '../plan_notificaciones.dart' show ValidacionRecordatorio;
import '../presupuesto_mensual.dart';
import '../agenda_operativa.dart' show MensajesWhatsapp;
import '../analisis_ventas.dart';
import '../../core/constantes/guias_secciones.dart';
import 'apariencia_voz.dart';
import 'fechas_voz.dart';
import 'intenciones.dart';
import 'intenciones_negocio.dart';
import 'presupuesto_voz.dart';
import 'texto_voz.dart';

part 'acciones_voz.dart';
part 'avisos_voz.dart';
part 'consultas_voz.dart';
part 'negocio_voz.dart';
part 'registros_voz.dart';
part 'ventas_voz.dart';

class ClienteVoz {
  const ClienteVoz({
    required this.id,
    required this.nombre,
    this.whatsapp = '',
    this.correo = '',
    this.categoria = 'nuevo',
  });

  final String id;
  final String nombre;
  final String whatsapp;
  final String correo;

  /// Categoría CRM (`nuevo`, `recurrente`, `vip`, DERCAS 10).
  final String categoria;
}

/// Pago o gasto con su día (`fechaClave`), para las finanzas por periodo.
class MovimientoVoz {
  const MovimientoVoz(this.fechaClave, this.montoCentavos);

  final String fechaClave;
  final int montoCentavos;
}

/// Artículo del catálogo con su control de capacidad (DERCAS 14):
/// `stock` (unidades), `produccion` (límite diario) o `ninguno`.
class ArticuloVoz {
  const ArticuloVoz({
    required this.id,
    required this.nombre,
    this.categoria = '',
    this.control = 'ninguno',
    this.stockTotal,
    this.activo = true,
    this.precioCentavos = 0,
  });

  final String id;
  final String nombre;
  final String categoria;
  final String control;
  final int? stockTotal;
  final bool activo;
  final int precioCentavos;
}

class EventoVoz {
  const EventoVoz({
    required this.id,
    required this.clienteId,
    required this.clienteNombre,
    required this.fechaClave,
    required this.estado,
    this.totalCentavos = 0,
    this.pagadoCentavos = 0,
    this.lineas = const [],
    this.pagos = const [],
  });

  final String id;
  final String clienteId;
  final String clienteNombre;
  final String fechaClave;
  final String estado;
  final int totalCentavos;
  final int pagadoCentavos;

  /// Productos de la cotización (para la capacidad del día).
  final List<LineaCotizacion> lineas;

  /// Pagos registrados, con su día (finanzas por periodo).
  final List<MovimientoVoz> pagos;

  int get saldoCentavos => (totalCentavos - pagadoCentavos).clamp(0, totalCentavos);

  OcupacionEvento get ocupacion => OcupacionEvento(id: id, fechaClave: fechaClave, estado: estado, lineas: lineas);
  String get etiqueta => '$clienteNombre · ${Fechas.legible(fechaClave)}';
}

/// Datos del negocio que el asistente puede consultar (solo lectura).
class ContextoVoz {
  const ContextoVoz({
    required this.hoy,
    required this.ahora,
    this.clientes = const [],
    this.eventos = const [],
    this.productos = const [],
    this.resumenMes,
    this.caja,
    this.finanzasProtegidas = false,
    this.inventario = const [],
    this.limiteProduccion = 0,
    this.gastos = const [],
    this.rubro = '',
    this.nombreNegocio = '',
  });

  /// Nombre del negocio: firma de los mensajes de WhatsApp (v2.26).
  final String nombreNegocio;

  final String hoy;
  final DateTime ahora;
  final List<ClienteVoz> clientes;
  final List<EventoVoz> eventos;
  final List<ProductoVoz> productos;

  /// Ganancia del mes (F6); null mientras se cargan los gastos.
  final ResumenMes? resumenMes;

  /// Caja del mes (v2.16); null mientras se cargan los gastos o el tope.
  final EstadoCaja? caja;

  /// "Proteger Finanzas" activo y sin desbloquear: no se leen cifras.
  final bool finanzasProtegidas;

  /// Todo el catálogo (activos e inactivos) con su stock (v2.22).
  final List<ArticuloVoz> inventario;

  /// Límite de producción diario del negocio (0: sin límite).
  final int limiteProduccion;

  /// Gastos cargados (los de los eventos del mes), con su día.
  final List<MovimientoVoz> gastos;

  /// Rubro del negocio: adapta el saludo y los ejemplos (DERCAS 12.6).
  final String rubro;

  Map<String, int> get stockTotales => {
        for (final a in inventario)
          if (a.control == 'stock') a.id: a.stockTotal ?? 0,
      };
}

enum _Campo {
  ninguno, cliente, fecha, hora, aclararHora, titulo, monto, ayudante, presupuesto, productos, producto,
  // v2.22
  nombreCliente, telefono, telefonoNuevo, cantidad,
}

enum _Eleccion { ninguna, cliente, evento, producto, articulo, metodoPago }

/// Conversación en curso: los datos ya entendidos y lo que falta.
class _Tramite {
  _Tramite(this.tipo);

  final TipoIntencion tipo;
  String sujeto = '';

  /// Método del pago dictado (v2.23): `efectivo`, `transferencia` o vacío.
  String metodoPago = '';
  String? clienteId;
  String clienteNombre = '';
  String? fecha;
  int? hora;
  int minuto = 0;
  bool horaAmbigua = false;
  String concepto = '';
  int? monto;
  String tipoGasto = TiposGasto.otro;
  String nombreAyudante = '';
  String? eventoId;
  String eventoEtiqueta = '';
  final lineas = <LineaCotizacion>[];
  final porAsociar = <LineaDictada>[];
  bool esBorrador = false;

  /// Cliente nuevo que se registra junto con el pedido (v2.22).
  String nombreNuevo = '';
  String whatsappNuevo = '';

  /// Frase original (con tildes) para restaurar nombres propios.
  String original = '';

  /// Ajuste de stock: artículo, cantidad y si es el total nuevo.
  String producto = '';
  String? articuloId;
  int? cantidad;
  bool esTotal = false;

  /// Pedido dictado ("crea un pedido para Ana de 20 sillas"): si no se
  /// dijeron productos, se preguntan.
  bool esPedido = false;
  bool sinProductos = false;
  _Campo esperando = _Campo.ninguno;
  _Eleccion eligiendo = _Eleccion.ninguna;
  List<OpcionVoz> opciones = const [];

  void tomarFecha(FechaHoraVoz f) {
    fecha = f.fechaClave ?? fecha;
    if (f.hora != null) {
      hora = f.hora;
      minuto = f.minuto;
      horaAmbigua = f.horaAmbigua;
    }
  }
}

/// Asistente operativo por voz y texto (F13, DERCAS 19.6, RN-07 y v2.12).
/// Interpreta, pregunta lo que falta y arma una tarjeta de confirmación.
/// **Nunca escribe**: solo entrega una [AccionConfirmada] cuando el dueño
/// confirma, y la interfaz es la que guarda con ella.
class Asistente {
  Asistente(this._contexto);

  final ContextoVoz Function() _contexto;
  _Tramite? _tramite;
  AccionPendiente? _pendiente;
  List<LineaDictada> _ultimoPresupuesto = const [];
  String _clientePresupuesto = '';
  String? _fechaPresupuesto;

  /// Acción esperando "Confirmar y guardar".
  AccionPendiente? get pendiente => _pendiente;

  RespuestaAsistente procesar(String frase) {
    final ctx = _contexto();
    final t = TextoVoz.normalizar(frase);
    if (t.isEmpty) return const RespuestaPregunta('No te escuché. ¿Puedes repetirlo?');
    final tipo = AnalizadorIntenciones.clasificar(t);

    if (_pendiente != null) {
      if (tipo == TipoIntencion.confirmar) return RespuestaEjecutar('Guardando…', confirmar()!);
      if (tipo == TipoIntencion.cancelar) return cancelar();
      // Cualquier otra frase es una corrección: la tarjeta anterior se descarta.
      _pendiente = null;
    }
    if (tipo == TipoIntencion.cancelar) return cancelar();

    final tr = _tramite;
    if (tr != null && tr.eligiendo != _Eleccion.ninguna) {
      // "me depositó", "en mano": el método se reconoce aunque no diga la opción.
      final metodo = tr.eligiendo == _Eleccion.metodoPago ? ReglasNegocioVoz.metodoPago(t) : '';
      final id = metodo.isNotEmpty ? metodo : _opcionDicha(t, tr.opciones);
      if (id != null) return elegir(id);
      if (tipo == TipoIntencion.desconocido || tipo == TipoIntencion.confirmar) {
        return RespuestaEleccion('No reconocí esa opción. Elige una de la lista o dime su nombre.', tr.opciones);
      }
    } else if (tr != null && tr.esperando != _Campo.ninguno) {
      final rellena = tr.esperando == _Campo.titulo ||
          tr.esperando == _Campo.producto ||
          tr.esperando == _Campo.nombreCliente ||
          tr.esperando == _Campo.telefono ||
          tr.esperando == _Campo.telefonoNuevo ||
          tr.esperando == _Campo.cantidad ||
          (tr.esperando == _Campo.productos && tipo == TipoIntencion.presupuesto) ||
          tipo == TipoIntencion.desconocido ||
          tipo == TipoIntencion.confirmar ||
          (tr.esperando == _Campo.presupuesto && tipo == TipoIntencion.presupuesto);
      if (rellena) return _llenar(tr, t, ctx, frase);
    }
    _tramite = null;
    return _nueva(frase, ctx);
  }

  /// "Confirmar y guardar" (botón o voz). Sin tarjeta pendiente: null.
  AccionConfirmada? confirmar() {
    final p = _pendiente;
    if (p == null) return null;
    _pendiente = null;
    _tramite = null;
    return AccionConfirmada._(p);
  }

  /// "Corregir / Cancelar": descarta todo sin guardar.
  RespuestaAsistente cancelar() {
    final habia = _pendiente != null || _tramite != null;
    _pendiente = null;
    _tramite = null;
    return RespuestaInfo(habia ? 'Listo, no guardé nada. Dime de nuevo lo que necesitas.' : 'No hay nada pendiente.');
  }

  /// Elección tocada en la lista (o dicha por nombre o posición).
  RespuestaAsistente elegir(String id) {
    final ctx = _contexto();
    final tr = _tramite;
    if (tr == null || tr.eligiendo == _Eleccion.ninguna) return const RespuestaInfo('Esa opción ya no está disponible.');
    switch (tr.eligiendo) {
      case _Eleccion.cliente:
        final c = ctx.clientes.where((c) => c.id == id).firstOrNull;
        if (c == null) return RespuestaEleccion('Ese cliente ya no existe. Elige otro.', tr.opciones);
        tr
          ..clienteId = c.id
          ..clienteNombre = c.nombre;
      case _Eleccion.evento:
        final e = ctx.eventos.where((e) => e.id == id).firstOrNull;
        if (e == null) return RespuestaEleccion('Ese evento ya no existe. Elige otro.', tr.opciones);
        tr
          ..eventoId = e.id
          ..eventoEtiqueta = e.etiqueta;
      case _Eleccion.producto:
        final p = ctx.productos.where((p) => p.id == id).firstOrNull;
        if (p == null || tr.porAsociar.isEmpty) return RespuestaEleccion('Ese producto ya no existe. Elige otro.', tr.opciones);
        tr.lineas.add(p.plantilla.con(cantidad: tr.porAsociar.removeAt(0).cantidad));
      case _Eleccion.articulo:
        final a = ctx.inventario.where((a) => a.id == id).firstOrNull;
        if (a == null) return RespuestaEleccion('Ese artículo ya no existe. Elige otro.', tr.opciones);
        tr
          ..articuloId = a.id
          ..producto = a.nombre;
      case _Eleccion.metodoPago:
        if (!MetodosPago.todos.contains(id)) return RespuestaEleccion('Elige Efectivo o Transferencia.', tr.opciones);
        tr.metodoPago = id;
      case _Eleccion.ninguna:
        break;
    }
    tr
      ..eligiendo = _Eleccion.ninguna
      ..opciones = const [];
    return _avanzar(tr, ctx);
  }

  /// Convierte el último presupuesto en un borrador de cotización. Solo con
  /// productos del catálogo y sus precios (decisión v2.12).
  RespuestaAsistente crearBorrador() {
    final ctx = _contexto();
    if (_ultimoPresupuesto.isEmpty) return const RespuestaInfo('Primero dime un presupuesto, por ejemplo "20 sillas y 2 mesas".');
    final faltan = [
      for (final l in _ultimoPresupuesto)
        if (BuscadorVoz.buscar(l.producto, ctx.productos, (p) => p.nombre).isEmpty) l.producto,
    ];
    if (faltan.isNotEmpty) {
      return RespuestaInfo(
        'No están en tu catálogo: ${faltan.join(', ')}. Agrégalos en Catálogo o dicta el presupuesto sin ellos para crear el borrador.',
      );
    }
    final tr = _Tramite(TipoIntencion.agendarEvento)
      ..esBorrador = true
      ..sujeto = _clientePresupuesto
      ..fecha = _fechaPresupuesto;
    tr.porAsociar.addAll(_ultimoPresupuesto);
    _tramite = tr;
    _pendiente = null;
    return _avanzar(tr, ctx);
  }

  String? _opcionDicha(String t, List<OpcionVoz> opciones) {
    const posiciones = {'primero': 0, 'primera': 0, '1': 0, 'segundo': 1, 'segunda': 1, '2': 1, 'tercero': 2, 'tercera': 2, '3': 2, 'cuarto': 3, 'cuarta': 3, '4': 3};
    final pos = posiciones[TextoVoz.recortar(t.replaceAll(RegExp(r'\b(?:opcion|numero)\b'), ' ').trim())];
    if (pos != null && pos < opciones.length) return opciones[pos].id;
    final m = BuscadorVoz.buscar(t, opciones, (o) => o.etiqueta);
    return m.length == 1 ? m.first.id : null;
  }

  RespuestaAsistente _nueva(String frase, ContextoVoz ctx) {
    final i = AnalizadorIntenciones.analizar(frase, ctx.hoy);
    switch (i.tipo) {
      case TipoIntencion.agendarEvento:
      case TipoIntencion.crearRecordatorio:
        final tr = _Tramite(i.tipo)
          ..sujeto = i.sujeto
          ..original = frase
          ..concepto = i.concepto
          ..tomarFecha(i.fecha);
        _tramite = tr;
        return _avanzar(tr, ctx);
      case TipoIntencion.registrarGasto:
        final tr = _Tramite(i.tipo)
          ..sujeto = i.sujeto
          ..concepto = i.concepto
          ..monto = i.montoCentavos
          ..nombreAyudante = i.nombreAyudante
          ..tipoGasto = AnalizadorIntenciones.tipoGasto(i.texto, hayAyudante: i.nombreAyudante.isNotEmpty);
        _tramite = tr;
        return _avanzar(tr, ctx);
      case TipoIntencion.consultarDeudaCliente:
      case TipoIntencion.buscarContacto:
        final tr = _Tramite(i.tipo)..sujeto = i.sujeto;
        _tramite = tr;
        return _avanzar(tr, ctx);
      case TipoIntencion.presupuesto:
        return _presupuesto(i, ctx);
      case TipoIntencion.crearPedido:
        final tr = _Tramite(TipoIntencion.agendarEvento)
          ..esBorrador = true
          ..esPedido = true
          ..sujeto = i.sujeto
          ..original = frase
          ..tomarFecha(i.fecha);
        tr.porAsociar.addAll(i.lineas);
        _tramite = tr;
        _pendiente = null;
        return _avanzar(tr, ctx);
      case TipoIntencion.cambiarApariencia:
        final c = i.apariencia;
        if (c == null) {
          return const RespuestaPregunta('¿Qué quieres cambiar? Por ejemplo: "pon modo oscuro", "activa las figuras de fondo" o "activa los detalles festivos".');
        }
        return RespuestaApariencia(c.descripcion(temporadaVigente: Temporadas.vigente(ctx.hoy)), c);
      case TipoIntencion.consultarClienteFiel:
        return _clienteFiel(ctx);
      case TipoIntencion.resumenNegocio:
        return _resumen(ctx);
      case TipoIntencion.guiaSeccion:
        return _guia(i.seccion);
      case TipoIntencion.saludo:
        // Saludo del rubro y, si hay, avisos de capacidad y stock (v2.23).
        final avisos = AvisosVoz.proactivos(ctx);
        return RespuestaInfo(
          '${AvisosVoz.saludo(ctx.rubro)}${avisos.isEmpty ? ' ¿En qué te ayudo hoy?' : ' Antes, ten en cuenta esto:'}',
          lineas: avisos,
        );
      case TipoIntencion.agradecer:
        return const RespuestaInfo('¡Con gusto! Aquí estoy cuando me necesites.');
      case TipoIntencion.consultarProximos:
        return _proximos(ctx);
      case TipoIntencion.consultarPorCobrar:
        return _porCobrar(ctx);
      case TipoIntencion.consultarGanancia:
        return _ganancia(ctx);
      case TipoIntencion.consultarCaja:
        return _caja(ctx);
      case TipoIntencion.ajustarCaja:
        final tr = _Tramite(i.tipo)..monto = i.montoCentavos;
        _tramite = tr;
        return _avanzar(tr, ctx);
      case TipoIntencion.registrarCliente:
        final tr = _Tramite(i.tipo)
          ..nombreNuevo = i.sujeto
          ..original = frase
          ..whatsappNuevo = i.telefono;
        _tramite = tr;
        return _avanzar(tr, ctx);
      case TipoIntencion.historialCliente:
        final tr = _Tramite(i.tipo)..sujeto = i.sujeto;
        _tramite = tr;
        return _avanzar(tr, ctx);
      case TipoIntencion.buscarCliente:
        return _buscarCliente(i, ctx);
      case TipoIntencion.listarClientes:
        return _listarClientes(ctx);
      case TipoIntencion.consultarInventario:
        return _inventario(i, ctx);
      case TipoIntencion.ajustarStock:
        final tr = _Tramite(i.tipo)
          ..producto = i.producto
          ..cantidad = i.cantidad
          ..esTotal = i.esTotal;
        _tramite = tr;
        return _avanzar(tr, ctx);
      case TipoIntencion.consultarDia:
        if (i.fecha.fechaClave == null && ReglasNegocioVoz.semanaDicha.hasMatch(i.texto)) return _semana(ctx);
        if (i.fecha.fechaClave == null && i.texto.contains('fin de semana')) return _finDeSemana(ctx);
        if (i.fecha.fechaClave == null) {
          _tramite = _Tramite(i.tipo)..esperando = _Campo.fecha;
          return const RespuestaPregunta('¿Qué día quieres revisar? Por ejemplo "mañana", "el sábado" o "15 de diciembre".');
        }
        return _dia(i.fecha.fechaClave!, ctx);
      case TipoIntencion.consultarFinanzas:
        return _finanzas(i.periodo, ctx);
      case TipoIntencion.consultarPendientes:
        return _pendientes(ctx);
      case TipoIntencion.registrarPago:
        final tr = _Tramite(i.tipo)
          ..sujeto = i.sujeto
          ..monto = i.montoCentavos
          ..metodoPago = ReglasNegocioVoz.metodoPago(i.texto);
        _tramite = tr;
        return _avanzar(tr, ctx);
      case TipoIntencion.recomendarVentas:
        return _recomendar(ctx);
      case TipoIntencion.mensajeCliente:
        return _mensajeCliente(i, ctx);
      case TipoIntencion.confirmar:
        return const RespuestaInfo('No hay nada pendiente por confirmar.');
      case TipoIntencion.cancelar:
        return cancelar();
      case TipoIntencion.ayuda:
        return _ayuda(null);
      case TipoIntencion.desconocido:
        return _ayuda(frase.trim());
    }
  }

  RespuestaAsistente _llenar(_Tramite tr, String t, ContextoVoz ctx, String frase) {
    switch (tr.esperando) {
      case _Campo.cliente:
        tr
          ..sujeto = TextoVoz.recortar(t)
          ..original = frase
          ..clienteId = null;
      case _Campo.fecha:
        final f = FechasVoz.extraer(t, ctx.hoy);
        if (f.fechaClave == null) {
          return const RespuestaPregunta('No entendí la fecha. Dime, por ejemplo, "el sábado", "mañana" o "15 de diciembre".');
        }
        if (tr.tipo == TipoIntencion.consultarDia) {
          _tramite = null;
          return _dia(f.fechaClave!, ctx);
        }
        tr.tomarFecha(f);
      case _Campo.nombreCliente:
        tr.nombreNuevo = TextoVoz.restaurar(frase, TextoVoz.recortar(t));
        final tel = ReglasNegocioVoz.telefonoEn(t);
        if (tel != null) {
          tr
            ..whatsappNuevo = tel
            ..nombreNuevo = TextoVoz.restaurar(frase, ReglasNegocioVoz.nombreClienteNuevo(t));
        }
      case _Campo.telefono:
        // Un número corto también se valida, para avisar que no sirve.
        final tel = ReglasNegocioVoz.telefonoEn(t) ?? RegExp(r'\d+').firstMatch(t)?.group(0);
        if (tel == null) return const RespuestaPregunta('No entendí el número. Díctamelo así: 0991234567.');
        tr.whatsappNuevo = tel;
      case _Campo.telefonoNuevo:
        final tel = ReglasNegocioVoz.telefonoEn(t) ?? RegExp(r'\d+').firstMatch(t)?.group(0);
        if (tel != null) {
          tr.whatsappNuevo = tel;
        } else if (AnalizadorIntenciones.clasificar(t) == TipoIntencion.confirmar ||
            RegExp(r'^(?:registra(?:lo|la)?|crealo|creala|agregalo|agregala|si registra\w*)').hasMatch(t)) {
          return const RespuestaPregunta('Perfecto. ¿Cuál es su número de WhatsApp? Es obligatorio para enviarle la proforma.');
        } else {
          // Dijo otro nombre: se busca de nuevo entre los clientes.
          tr
            ..nombreNuevo = ''
            ..sujeto = TextoVoz.recortar(t)
            ..original = frase;
        }
      case _Campo.cantidad:
        final n = RegExp(r'\d+').firstMatch(t);
        if (n == null) return const RespuestaPregunta('No entendí la cantidad. Dime un número, por ejemplo "20".');
        final v = int.parse(n.group(0)!);
        tr.cantidad = tr.esTotal || (tr.cantidad ?? 1) > 0 ? v : -v;
      case _Campo.hora:
        final f = FechasVoz.extraer(RegExp(r'^\d').hasMatch(t) ? 'a las $t' : t, ctx.hoy);
        if (f.hora == null) return const RespuestaPregunta('No entendí la hora. Dime, por ejemplo, "a las 9 de la mañana".');
        tr.tomarFecha(f);
      case _Campo.aclararHora:
        final h = FechasVoz.aclararHora(tr.hora!, t);
        if (h == null) return RespuestaPregunta('¿A las ${tr.hora} de la mañana o de la tarde?');
        tr
          ..hora = h
          ..horaAmbigua = false;
      case _Campo.titulo:
        tr.concepto = TextoVoz.capitalizar(TextoVoz.recortar(t));
      case _Campo.monto:
        final m = AnalizadorIntenciones.monto(t);
        if (m == null) return const RespuestaPregunta('No entendí el monto. Dime, por ejemplo, "20 dólares con 50".');
        tr.monto = m.$1;
      case _Campo.ayudante:
        tr.nombreAyudante = TextoVoz.capitalizar(TextoVoz.recortar(t));
      case _Campo.productos:
        if (RegExp(r'^(?:sin productos|ninguno|ninguna|despues|luego|mas tarde|solo (?:la fecha|agendar))').hasMatch(t)) {
          tr.sinProductos = true;
        } else {
          final lineas = PresupuestoVoz.extraer(t);
          if (lineas.isEmpty) {
            return const RespuestaPregunta('No entendí los productos. Dime cantidades y nombres, por ejemplo "20 sillas y 2 mesas", o "sin productos".');
          }
          tr.porAsociar.addAll(lineas);
        }
      case _Campo.producto:
        final dicho = tr.porAsociar.removeAt(0);
        // "quitar": sigue sin ese producto; si no, se busca el nombre dicho.
        if (!RegExp(r'^(?:quita(?:r|lo)?|omite(?:lo)?|omitir|sin (?:eso|ese|esa|el|la)|saltalo|no lo tengo|no la tengo|ninguno|ninguna)\b').hasMatch(t)) {
          tr.porAsociar.insert(0, LineaDictada(cantidad: dicho.cantidad, producto: TextoVoz.recortar(t)));
        }
      case _Campo.presupuesto:
        _tramite = null;
        return _presupuesto(AnalizadorIntenciones.comoPresupuesto(t, ctx.hoy), ctx);
      case _Campo.ninguno:
        break;
    }
    tr.esperando = _Campo.ninguno;
    return _avanzar(tr, ctx);
  }

  RespuestaPregunta _preguntar(_Tramite tr, _Campo campo, String texto) {
    tr.esperando = campo;
    return RespuestaPregunta(texto);
  }

  /// Resuelve el cliente dicho; null si ya está elegido.
  RespuestaAsistente? _cliente(_Tramite tr, ContextoVoz ctx, String pregunta) {
    if (tr.clienteId != null) return null;
    // Cliente nuevo dictado en el mismo pedido (v2.22).
    if (tr.nombreNuevo.isNotEmpty && tr.tipo == TipoIntencion.agendarEvento) return _clienteNuevoEnPedido(tr, ctx);
    if (ReglasNegocioVoz.noEsNombre(tr.sujeto)) tr.sujeto = '';
    if (tr.sujeto.isEmpty) return _preguntar(tr, _Campo.cliente, pregunta);
    final halladas = BuscadorVoz.buscar(tr.sujeto, ctx.clientes, (c) => c.nombre);
    if (halladas.isEmpty) {
      final dicho = tr.sujeto;
      tr.sujeto = '';
      // En pedidos y eventos se ofrece registrarlo sin salir del flujo.
      if (tr.tipo == TipoIntencion.agendarEvento) {
        tr.nombreNuevo = TextoVoz.restaurar(tr.original, dicho);
        return _preguntar(
          tr,
          _Campo.telefonoNuevo,
          '${tr.nombreNuevo} no está en tus clientes. ¿Lo registro como cliente nuevo? Dime su número de WhatsApp, o dime otro nombre si me equivoqué.',
        );
      }
      return _preguntar(tr, _Campo.cliente, 'No encontré a "$dicho" en tus clientes. Dime otro nombre o di "registra al cliente $dicho".');
    }
    if (halladas.length > 1) {
      tr
        ..eligiendo = _Eleccion.cliente
        ..opciones = [for (final c in halladas.take(6)) OpcionVoz(c.id, c.nombre)];
      return RespuestaEleccion('Encontré varios clientes. ¿Cuál es?', tr.opciones);
    }
    tr
      ..clienteId = halladas.first.id
      ..clienteNombre = halladas.first.nombre;
    return null;
  }

  RespuestaAsistente _avanzar(_Tramite tr, ContextoVoz ctx) => switch (tr.tipo) {
        TipoIntencion.agendarEvento => _avanzarEvento(tr, ctx),
        TipoIntencion.crearRecordatorio => _avanzarRecordatorio(tr, ctx),
        TipoIntencion.registrarGasto => _avanzarGasto(tr, ctx),
        TipoIntencion.ajustarCaja => _avanzarTope(tr, ctx),
        TipoIntencion.consultarDeudaCliente || TipoIntencion.buscarContacto => _avanzarConsultaCliente(tr, ctx),
        TipoIntencion.historialCliente => _avanzarHistorial(tr, ctx),
        TipoIntencion.registrarCliente => _avanzarClienteNuevo(tr, ctx),
        TipoIntencion.ajustarStock => _avanzarStock(tr, ctx),
        TipoIntencion.registrarPago => _avanzarPago(tr, ctx),
        _ => cancelar(),
      };

  RespuestaAsistente _confirmacion(AccionPendiente a, String texto) {
    _pendiente = a;
    _tramite = null;
    return RespuestaConfirmacion(texto, a);
  }

  RespuestaAsistente _avanzarEvento(_Tramite tr, ContextoVoz ctx) {
    // Borrador: cada producto dictado debe corresponder a uno del catálogo.
    while (tr.porAsociar.isNotEmpty) {
      final l = tr.porAsociar.first;
      final halladas = BuscadorVoz.buscar(l.producto, ctx.productos, (p) => p.nombre);
      if (halladas.length == 1) {
        tr.lineas.add(halladas.first.plantilla.con(cantidad: l.cantidad));
        tr.porAsociar.removeAt(0);
        continue;
      }
      if (halladas.isEmpty) {
        if (ctx.productos.isEmpty) {
          _tramite = null;
          return const RespuestaInfo('Tu catálogo está vacío. Agrega tus productos en Catálogo y así uso sus precios en tus pedidos.');
        }
        // Solo productos del catálogo, con sus precios (v2.12): se pide
        // únicamente el nombre con el que está guardado.
        return _preguntar(
          tr,
          _Campo.producto,
          'No encontré "${l.producto}" en tu catálogo. ¿Cómo se llama ahí? Si no lo tienes, di "quitar" y sigo sin él.',
        );
      }
      tr
        ..eligiendo = _Eleccion.producto
        ..opciones = [for (final p in halladas.take(6)) OpcionVoz(p.id, '${p.nombre} · ${Dinero.formatear(p.precioCentavos)}')];
      return RespuestaEleccion('¿Cuál "${l.producto}" de tu catálogo?', tr.opciones);
    }
    final r = _cliente(tr, ctx, tr.esPedido ? '¿Para qué cliente es el pedido?' : tr.esBorrador ? '¿Para qué cliente es la cotización?' : '¿Para qué cliente es el evento?');
    if (r != null) return r;
    if (tr.esPedido && tr.lineas.isEmpty && !tr.sinProductos) {
      return _preguntar(
        tr,
        _Campo.productos,
        '¿Qué lleva el pedido de ${tr.clienteNombre}? Dime cantidades y productos de tu catálogo, por ejemplo "20 sillas y 2 mesas".',
      );
    }
    if (tr.fecha == null) return _preguntar(tr, _Campo.fecha, '¿Para qué fecha es el evento de ${tr.clienteNombre}?');
    if (tr.fecha!.compareTo(ctx.hoy) < 0) {
      tr.fecha = null;
      return _preguntar(tr, _Campo.fecha, 'Esa fecha ya pasó. ¿Para qué fecha es el evento?');
    }
    if (tr.horaAmbigua) return _preguntar(tr, _Campo.aclararHora, '¿A las ${tr.hora} de la mañana o de la tarde?');
    return _confirmacion(
      NuevoEvento(
        clienteId: tr.clienteId!,
        clienteNombre: tr.clienteNombre,
        whatsappClienteNuevo: tr.whatsappNuevo.isEmpty ? null : tr.whatsappNuevo,
        fechaClave: tr.fecha!,
        hora: tr.hora,
        minuto: tr.minuto,
        titulo: tr.concepto,
        lineas: List.of(tr.lineas),
      ),
      tr.esPedido && tr.lineas.isNotEmpty
          ? 'Revisa el pedido. Usé los precios de tu catálogo y queda como Borrador de cotización: no bloquea la agenda hasta que registres un anticipo.'
          : tr.lineas.isNotEmpty
          ? 'Revisa la cotización. Se usan los precios de tu catálogo y queda como Borrador (no bloquea la agenda).'
          : 'Revisa el evento. Queda como Borrador hasta que agregues productos y un anticipo.',
    );
  }

  RespuestaAsistente _avanzarRecordatorio(_Tramite tr, ContextoVoz ctx) {
    if (tr.concepto.isEmpty) return _preguntar(tr, _Campo.titulo, '¿Qué quieres que te recuerde?');
    if (tr.concepto.length > ValidacionRecordatorio.maxTitulo) {
      tr.concepto = '';
      return _preguntar(tr, _Campo.titulo, 'Es muy largo (máximo ${ValidacionRecordatorio.maxTitulo} caracteres). Dímelo más corto.');
    }
    if (tr.fecha == null) return _preguntar(tr, _Campo.fecha, '¿Qué día te lo recuerdo?');
    if (tr.hora == null) return _preguntar(tr, _Campo.hora, '¿A qué hora te lo recuerdo?');
    if (tr.horaAmbigua) return _preguntar(tr, _Campo.aclararHora, '¿A las ${tr.hora} de la mañana o de la tarde?');
    final cuando = Fechas.instanteEcuador(tr.fecha!, tr.hora!, tr.minuto);
    if (!cuando.isAfter(ctx.ahora)) {
      tr
        ..fecha = null
        ..hora = null;
      return _preguntar(tr, _Campo.fecha, 'Esa fecha y hora ya pasaron. ¿Qué día te lo recuerdo?');
    }
    return _confirmacion(NuevoRecordatorio(titulo: tr.concepto, fechaHora: cuando), 'Revisa el recordatorio antes de guardarlo.');
  }

  /// Ajustar el tope de la Caja del mes (v2.16). Se guarda en el teléfono,
  /// pero igual pasa por la tarjeta de confirmación (RN-07).
  RespuestaAsistente _avanzarTope(_Tramite tr, ContextoVoz ctx) {
    if (ctx.finanzasProtegidas) {
      _tramite = null;
      return const RespuestaInfo('Tus finanzas están protegidas. Desbloquéalas en el Inicio y vuelve a pedírmelo.');
    }
    final error = tr.monto == null ? null : ValidacionPresupuesto.tope(tr.monto);
    if (tr.monto == null || error != null) {
      tr.monto = null;
      return _preguntar(tr, _Campo.monto, error ?? '¿Cuál es el nuevo tope de gastos del mes? Por ejemplo, "500 dólares".');
    }
    return _confirmacion(
      AjustarTope(topeCentavos: tr.monto!, anteriorCentavos: ctx.caja?.topeCentavos ?? 0),
      'Revisa el nuevo tope antes de guardarlo.',
    );
  }

  RespuestaAsistente _avanzarGasto(_Tramite tr, ContextoVoz ctx) {
    if (tr.eventoId == null) {
      var candidatos = ctx.eventos.where((e) => ValidacionGasto.admiteGastos(e.estado)).toList();
      if (candidatos.isEmpty) {
        _tramite = null;
        return const RespuestaInfo('No tienes eventos en Reserva parcial o Confirmado. Los gastos se anotan en esos eventos.');
      }
      var aviso = '';
      if (tr.sujeto.isNotEmpty) {
        final filtrados = candidatos.where((e) => BuscadorVoz.parecido(tr.sujeto, e.clienteNombre) >= 0.5).toList();
        if (filtrados.isEmpty) {
          aviso = 'No encontré un evento abierto de "${tr.sujeto}". ';
        } else {
          candidatos = filtrados;
        }
        tr.sujeto = '';
      }
      if (candidatos.length == 1 && aviso.isEmpty) {
        tr
          ..eventoId = candidatos.first.id
          ..eventoEtiqueta = candidatos.first.etiqueta;
      } else {
        // Primero los próximos (del más cercano), luego los pasados.
        candidatos.sort((a, b) {
          final fa = a.fechaClave.compareTo(ctx.hoy) >= 0, fb = b.fechaClave.compareTo(ctx.hoy) >= 0;
          if (fa != fb) return fa ? -1 : 1;
          return fa ? a.fechaClave.compareTo(b.fechaClave) : b.fechaClave.compareTo(a.fechaClave);
        });
        tr
          ..eligiendo = _Eleccion.evento
          ..opciones = [for (final e in candidatos.take(6)) OpcionVoz(e.id, e.etiqueta)];
        return RespuestaEleccion('$aviso¿A qué evento corresponde el gasto?', tr.opciones);
      }
    }
    final errorMonto = tr.monto == null ? null : ValidacionGasto.monto(tr.monto);
    if (tr.monto == null || errorMonto != null) {
      tr.monto = null;
      return _preguntar(tr, _Campo.monto, errorMonto ?? '¿De cuánto fue el gasto?');
    }
    if (tr.tipoGasto == TiposGasto.ayudante) {
      if (tr.nombreAyudante.isEmpty) return _preguntar(tr, _Campo.ayudante, '¿Cómo se llama el ayudante?');
      if (ValidacionGasto.nombreAyudante(tr.nombreAyudante) != null) {
        tr.nombreAyudante = '';
        return _preguntar(tr, _Campo.ayudante, 'El nombre es muy largo. ¿Cómo se llama el ayudante?');
      }
      if (tr.concepto.isEmpty) tr.concepto = 'Pago a ${tr.nombreAyudante}';
    }
    if (tr.concepto.isEmpty) return _preguntar(tr, _Campo.titulo, '¿En qué fue el gasto?');
    final errorConcepto = ValidacionGasto.concepto(tr.concepto);
    if (errorConcepto != null) {
      tr.concepto = '';
      return _preguntar(tr, _Campo.titulo, '$errorConcepto ¿En qué fue el gasto?');
    }
    return _confirmacion(
      NuevoGasto(
        eventoId: tr.eventoId!,
        eventoEtiqueta: tr.eventoEtiqueta,
        concepto: tr.concepto,
        tipo: tr.tipoGasto,
        montoCentavos: tr.monto!,
        nombreAyudante: tr.tipoGasto == TiposGasto.ayudante ? tr.nombreAyudante : '',
      ),
      'Revisa el gasto antes de guardarlo.',
    );
  }
}
