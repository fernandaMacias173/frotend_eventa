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
  });

  final String clienteId;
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
        ('Acción', accion),
        ('Cliente', clienteNombre),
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

/// El dueño confirmó por voz: la interfaz ejecuta [confirmada].
class RespuestaEjecutar extends RespuestaAsistente {
  const RespuestaEjecutar(super.texto, this.confirmada);

  final AccionConfirmada confirmada;
}
