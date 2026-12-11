part of 'asistente.dart';

/// Escritura que el asistente propone y que espera confirmación (RN-07).
sealed class AccionPendiente {
  const AccionPendiente();

  /// Nombre de la acción para la tarjeta ("Agendar evento").
  String get accion;

  /// Filas de la tarjeta de confirmación: Acción, Concepto, Fecha/Hora, Monto…
  List<(String, String)> get filas;
}

class NuevoEvento extends AccionPendiente {
  const NuevoEvento({
    required this.clienteId,
    required this.clienteNombre,
    required this.fechaClave,
    this.hora,
    this.minuto = 0,
    this.titulo = '',
    this.lineas = const [],
    this.whatsappClienteNuevo,
  });

  /// Vacío si el cliente se registra junto con el pedido (v2.22).
  final String clienteId;

  /// WhatsApp (`+593…`) del cliente nuevo que se registra al confirmar; null
  /// si el cliente ya existía.
  final String? whatsappClienteNuevo;

  bool get registraCliente => whatsappClienteNuevo != null;
  final String clienteNombre;
  final String fechaClave;
  final int? hora;
  final int minuto;
  final String titulo;

  /// Productos del catálogo (borrador de cotización); vacío al agendar.
  final List<LineaCotizacion> lineas;

  int get totalCentavos => Totales.de(lineas, 0).total;

  String? get horaTexto => hora == null ? null : '${hora.toString().padLeft(2, '0')}:${minuto.toString().padLeft(2, '0')}';

  /// Notas del evento: el título y la hora dictados (el evento no tiene
  /// campo de hora, DERCAS 22.1).
  String get notas => [if (titulo.isNotEmpty) titulo, if (horaTexto != null) 'Hora: $horaTexto'].join(' · ');

  @override
  String get accion => lineas.isEmpty ? 'Agendar evento (Borrador)' : 'Crear borrador de cotización';

  @override
  List<(String, String)> get filas => [
        ('Acción', registraCliente ? '$accion y registrar cliente' : accion),
        ('Cliente', registraCliente ? '$clienteNombre (nuevo · $whatsappClienteNuevo)' : clienteNombre),
        ('Concepto', titulo.isEmpty ? 'Evento' : titulo),
        ('Fecha/Hora', '${Fechas.conDiaSemana(fechaClave)}${horaTexto == null ? '' : ', $horaTexto'}'),
        if (lineas.isNotEmpty)
          ('Productos', lineas.map((l) => '${l.cantidad} × ${l.nombre}').join(', ')),
        ('Monto', lineas.isEmpty ? 'Sin productos: complétalo en el Cotizador' : Dinero.formatear(totalCentavos)),
      ];
}

class NuevoRecordatorio extends AccionPendiente {
  const NuevoRecordatorio({required this.titulo, required this.fechaHora, this.eventoId = ''});

  final String titulo;

  /// Instante real (UTC) de la notificación.
  final DateTime fechaHora;
  final String eventoId;

  @override
  String get accion => 'Crear recordatorio';

  @override
  List<(String, String)> get filas => [
        ('Acción', accion),
        ('Concepto', titulo),
        ('Fecha/Hora', '${Fechas.conDiaSemana(Fechas.fechaClave(fechaHora))}, ${Fechas.horaEcuador(fechaHora)}'),
      ];
}

class NuevoGasto extends AccionPendiente {
  const NuevoGasto({
    required this.eventoId,
    required this.eventoEtiqueta,
    required this.concepto,
    required this.tipo,
    required this.montoCentavos,
    this.nombreAyudante = '',
  });

  final String eventoId;
  final String eventoEtiqueta;
  final String concepto;
  final String tipo;
  final int montoCentavos;
  final String nombreAyudante;

  @override
  String get accion => tipo == TiposGasto.ayudante ? 'Registrar pago a ayudante' : 'Registrar gasto';

  @override
  List<(String, String)> get filas => [
        ('Acción', accion),
        ('Concepto', concepto),
        ('Tipo', TiposGasto.etiquetas[tipo] ?? tipo),
        if (nombreAyudante.isNotEmpty) ('Ayudante', nombreAyudante),
        ('Evento', eventoEtiqueta),
        ('Monto', Dinero.formatear(montoCentavos)),
      ];
}

/// Cliente nuevo en `Negocios/{uid}/Clientes` (v2.22). Empieza como Nuevo,
/// sin eventos (DERCAS 10).
class NuevoCliente extends AccionPendiente {
  const NuevoCliente({required this.nombre, required this.whatsapp});

  final String nombre;

  /// Formato internacional (`+593991234567`), como el formulario de Clientes.
  final String whatsapp;

  @override
  String get accion => 'Registrar cliente';

  @override
  List<(String, String)> get filas => [
        ('Acción', accion),
        ('Cliente', nombre),
        ('WhatsApp', whatsapp),
        ('Categoría', 'Nuevo'),
      ];
}

/// Nuevo stock total de un artículo del catálogo (v2.22).
class AjustarStock extends AccionPendiente {
  const AjustarStock({required this.articuloId, required this.nombre, required this.anterior, required this.nuevo});

  final String articuloId;
  final String nombre;
  final int anterior;
  final int nuevo;

  int get diferencia => nuevo - anterior;

  @override
  String get accion => 'Ajustar stock';

  @override
  List<(String, String)> get filas => [
        ('Acción', accion),
        ('Artículo', nombre),
        ('Antes', '$anterior u.'),
        ('Cambio', '${diferencia >= 0 ? '+' : ''}$diferencia u.'),
        ('Ahora', '$nuevo u.'),
      ];
}

/// Pago (ingreso) de un pedido (v2.22). El estado cambia según lo pagado,
/// igual que en el Cotizador (DERCAS 15).
class RegistrarPago extends AccionPendiente {
  const RegistrarPago({
    required this.eventoId,
    required this.eventoEtiqueta,
    required this.montoCentavos,
    required this.estadoNuevo,
    required this.saldoTrasPagoCentavos,
    this.metodoPago = '',
  });

  final String eventoId;
  final String eventoEtiqueta;
  final int montoCentavos;
  final String estadoNuevo;
  final int saldoTrasPagoCentavos;

  /// `efectivo` o `transferencia` (v2.23).
  final String metodoPago;

  @override
  String get accion => 'Registrar pago';

  @override
  List<(String, String)> get filas => [
        ('Acción', accion),
        ('Pedido', eventoEtiqueta),
        ('Monto', Dinero.formatear(montoCentavos)),
        ('Método', MetodosPago.etiqueta(metodoPago)),
        ('Saldo', saldoTrasPagoCentavos <= 0 ? 'Pagado completo' : Dinero.formatear(saldoTrasPagoCentavos)),
        ('Estado', EstadosEvento.etiquetas[estadoNuevo] ?? estadoNuevo),
      ];
}

/// Nuevo tope de la Caja del mes (v2.16). Se guarda solo en el teléfono.
class AjustarTope extends AccionPendiente {
  const AjustarTope({required this.topeCentavos, this.anteriorCentavos = 0});

  final int topeCentavos;
  final int anteriorCentavos;

  @override
  String get accion => 'Ajustar tope de la Caja del mes';

  @override
  List<(String, String)> get filas => [
        ('Acción', accion),
        ('Concepto', 'Presupuesto operativo mensual'),
        if (anteriorCentavos > 0) ('Antes', Dinero.formatear(anteriorCentavos)),
        ('Monto', Dinero.formatear(topeCentavos)),
      ];
}

/// Permiso de escritura. Solo lo crea [Asistente] cuando el dueño confirma
/// (botón o "sí, confirmar"): el ejecutor de escrituras no acepta otra cosa.
class AccionConfirmada {
  AccionConfirmada._(this.accion);

  final AccionPendiente accion;
}

class OpcionVoz {
  const OpcionVoz(this.id, this.etiqueta);

  final String id;
  final String etiqueta;
}

/// Lo que el asistente responde a cada frase.
sealed class RespuestaAsistente {
  const RespuestaAsistente(this.texto);

  /// Texto que se muestra y, si la voz está activa, se lee.
  final String texto;
}

/// Respuesta de consulta o cálculo: no escribe nada.
class RespuestaInfo extends RespuestaAsistente {
  const RespuestaInfo(super.texto, {this.lineas = const [], this.ofreceBorrador = false});

  final List<String> lineas;

  /// El presupuesto calculado puede convertirse en borrador de cotización.
  final bool ofreceBorrador;
}

/// Falta un dato o es ambiguo: se pregunta antes de armar la tarjeta.
class RespuestaPregunta extends RespuestaAsistente {
  const RespuestaPregunta(super.texto);
}

/// Hay varias coincidencias (clientes, eventos, productos): elegir una.
class RespuestaEleccion extends RespuestaAsistente {
  const RespuestaEleccion(super.texto, this.opciones);

  final List<OpcionVoz> opciones;
}

/// Tarjeta de confirmación: nada se guarda hasta "Confirmar y guardar".
class RespuestaConfirmacion extends RespuestaAsistente {
  const RespuestaConfirmacion(super.texto, this.accion);

  final AccionPendiente accion;
}

/// Cambio de apariencia: la interfaz lo aplica al instante. Es una
/// preferencia del teléfono (DERCAS 19.7), no un dato del negocio, así que
/// no pasa por la tarjeta de RN-07 ni toca Firestore.
class RespuestaApariencia extends RespuestaAsistente {
  const RespuestaApariencia(super.texto, this.cambio);

  final CambioApariencia cambio;
}

/// Mensaje listo para WhatsApp (v2.26). Flexi no envía nada: el dueño lo
/// revisa y lo envía él mismo desde WhatsApp (RF-06).
class RespuestaWhatsapp extends RespuestaAsistente {
  const RespuestaWhatsapp(super.texto, {required this.mensaje, required this.whatsapp, required this.cliente});

  final String mensaje;
  final String whatsapp;
  final String cliente;
}

/// El dueño confirmó por voz: la interfaz ejecuta [confirmada].
class RespuestaEjecutar extends RespuestaAsistente {
  const RespuestaEjecutar(super.texto, this.confirmada);

  final AccionConfirmada confirmada;
}
