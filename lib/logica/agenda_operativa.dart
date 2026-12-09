import '../core/utilidades/dinero.dart';
import '../core/utilidades/fechas.dart';
import 'cotizacion.dart';

/// Mensajes prellenados para WhatsApp (DERCAS v2.17). La app solo abre el
/// chat con `wa.me`: el dueño revisa el texto y lo envía él mismo (RF-06,
/// sin API de WhatsApp Business ni envíos automáticos).
class MensajesWhatsapp {
  MensajesWhatsapp._();

  static String _primerNombre(String nombre) {
    final p = nombre.trim().split(RegExp(r'\s+')).first;
    return p.isEmpty ? '' : ' $p';
  }

  static String _firma(String negocio) =>
      negocio.trim().isEmpty ? '' : ', te escribe ${negocio.trim()}';

  /// Recordatorio amable del saldo pendiente de un evento.
  static String cobro({
    required String cliente,
    required String negocio,
    required int saldoCentavos,
    required String fechaClave,
  }) =>
      'Hola${_primerNombre(cliente)}${_firma(negocio)}. Te recuerdo con cariño el saldo pendiente de '
      '${Dinero.formatear(saldoCentavos)} de tu evento del ${Fechas.conDiaSemana(fechaClave).toLowerCase()}. '
      'Puedes avisarme cuando realices el pago. ¡Gracias!';

  /// Saludo sobre el evento, para eventos sin saldo pendiente.
  static String saludo({
    required String cliente,
    required String negocio,
    required String fechaClave,
  }) =>
      'Hola${_primerNombre(cliente)}${_firma(negocio)}. Te escribo por tu evento del '
      '${Fechas.conDiaSemana(fechaClave).toLowerCase()}.';

  /// Envío de la cotización recién guardada (v2.23).
  static String cotizacion({
    required String cliente,
    required String negocio,
    required String fechaClave,
    required int totalCentavos,
  }) =>
      'Hola${_primerNombre(cliente)}${_firma(negocio)}. Te comparto la cotización de tu evento del '
      '${Fechas.conDiaSemana(fechaClave).toLowerCase()} por ${Dinero.formatear(totalCentavos)}. '
      'Cualquier duda o cambio, me avisas por aquí. ¡Gracias!';

  /// Aviso del día de entrega o retiro (v2.23).
  static String movimiento({
    required String cliente,
    required String negocio,
    required bool entrega,
    required bool hoy,
  }) =>
      'Hola${_primerNombre(cliente)}${_firma(negocio)}. ${hoy ? 'Hoy' : 'Mañana'} '
      '${entrega ? 'vamos con la entrega de tu pedido' : 'pasamos a retirar lo alquilado'}. '
      'Te escribo cuando estemos en camino. ¡Gracias!';

  /// `https://wa.me/<dígitos>?text=<mensaje>`; null si no hay número.
  static Uri? enlace(String whatsapp, String texto) {
    final digitos = whatsapp.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitos.length < 8) return null;
    return Uri.parse(
      'https://wa.me/$digitos?text=${Uri.encodeComponent(texto)}',
    );
  }
}

/// Lo mínimo de un evento para planificar entregas y retiros.
class EventoOperativo {
  const EventoOperativo({
    required this.id,
    required this.cliente,
    required this.fechaClave,
    required this.estado,
    this.items = const [],
  });

  final String id;
  final String cliente;
  final String fechaClave;
  final String estado;
  final List<LineaCotizacion> items;
}

enum TipoMovimiento { entrega, retiro }

class MovimientoDia {
  const MovimientoDia({
    required this.eventoId,
    required this.tipo,
    required this.fechaClave,
  });

  final String eventoId;
  final TipoMovimiento tipo;
  final String fechaClave;
}

/// "Hoy y mañana: entregas y retiros" del Dashboard (DERCAS v2.17).
///
/// * Entrega: evento reservado (Reserva parcial o Confirmado) cuyo día es
///   hoy o mañana.
/// * Retiro: alquiler por días (ítem `stock` cobrado por `dia` con
///   `duracion` > 1, v2.9) cuyo último día ocupado es hoy o mañana. También
///   cuenta un evento Finalizado, porque el mobiliario puede seguir afuera.
///
/// Borradores, Enviadas y Canceladas no generan movimientos.
class PlanEntregas {
  PlanEntregas._();

  static List<MovimientoDia> calcular(
    Iterable<EventoOperativo> eventos,
    String hoy,
  ) {
    final manana = Fechas.sumarDias(hoy, 1);
    bool cerca(String dia) => dia == hoy || dia == manana;
    final lista = <(MovimientoDia, String)>[];
    for (final e in eventos) {
      final reservado = EstadosEvento.bloqueaCapacidad(e.estado);
      if (reservado && cerca(e.fechaClave)) {
        lista.add((
          MovimientoDia(
            eventoId: e.id,
            tipo: TipoMovimiento.entrega,
            fechaClave: e.fechaClave,
          ),
          e.cliente,
        ));
      }
      if (!reservado && e.estado != EstadosEvento.finalizado) continue;
      var ultimo = e.fechaClave;
      for (final l in e.items) {
        final dias = l.diasOcupados(e.fechaClave);
        if (dias.length > 1 && dias.last.compareTo(ultimo) > 0) {
          ultimo = dias.last;
        }
      }
      if (ultimo != e.fechaClave && cerca(ultimo)) {
        lista.add((
          MovimientoDia(
            eventoId: e.id,
            tipo: TipoMovimiento.retiro,
            fechaClave: ultimo,
          ),
          e.cliente,
        ));
      }
    }
    // Hoy antes que mañana; entregas antes que retiros; luego por cliente.
    lista.sort((a, b) {
      final dia = a.$1.fechaClave.compareTo(b.$1.fechaClave);
      if (dia != 0) return dia;
      final tipo = a.$1.tipo.index.compareTo(b.$1.tipo.index);
      return tipo != 0
          ? tipo
          : a.$2.toLowerCase().compareTo(b.$2.toLowerCase());
    });
    return [for (final (m, _) in lista) m];
  }
}
