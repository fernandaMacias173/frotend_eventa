import '../core/utilidades/dinero.dart';
import '../core/utilidades/fechas.dart';
import 'alertas.dart';
import 'cotizacion.dart';

/// Una notificación local que debe quedar programada en el dispositivo.
class NotificacionPlan {
  const NotificacionPlan({
    required this.id,
    required this.titulo,
    required this.cuerpo,
    required this.cuando,
  });

  final int id;
  final String titulo;
  final String cuerpo;

  /// Instante en UTC.
  final DateTime cuando;

  String get firma => '$id|$titulo|$cuerpo|${cuando.toUtc().toIso8601String()}';
}

/// Notificaciones locales programadas (DERCAS 9), calculadas sin Firebase
/// para poder probarlas. Funcionan sin conexión porque viven en el equipo.
class PlanNotificaciones {
  PlanNotificaciones._();

  /// Hora de los avisos automáticos: 09:00 de Ecuador (UTC-5) = 14:00 UTC.
  static const horaAvisoUtc = 14;

  /// Android limita las alarmas pendientes; se programan las más próximas.
  static const maximo = 50;

  /// Id estable (FNV-1a de 31 bits) para que reprogramar no duplique avisos.
  static int idDe(String clave) {
    var h = 0x811c9dc5;
    for (final c in clave.codeUnits) {
      h ^= c;
      h = (h * 0x01000193) & 0xffffffff;
    }
    return h & 0x7fffffff;
  }

  /// 09:00 de Ecuador del día [fechaClave].
  static DateTime nueveDe(String fechaClave) {
    final p = fechaClave.split('-').map(int.parse).toList();
    return DateTime.utc(p[0], p[1], p[2], horaAvisoUtc);
  }

  static List<NotificacionPlan> calcular({
    required List<EventoAviso> eventos,
    required List<TareaAviso> recordatorios,
    required DateTime ahora,
  }) {
    final plan = <NotificacionPlan>[];
    final clientes = {for (final e in eventos) e.id: e.cliente};

    // Recordatorios configurables, a la fecha y hora elegidas.
    for (final r in recordatorios) {
      if (r.completado || !r.fechaHora.isAfter(ahora)) continue;
      final cliente = clientes[r.eventoId];
      plan.add(NotificacionPlan(
        id: idDe('r:${r.id}'),
        titulo: r.titulo,
        cuerpo: cliente == null ? 'Recordatorio de EventaFlex' : 'Evento de $cliente',
        cuando: r.fechaHora.toUtc(),
      ));
    }

    for (final e in eventos.where((e) => EstadosEvento.bloqueaCapacidad(e.estado))) {
      // El día anterior a las 09:00: "Mañana tienes un evento".
      final visperas = nueveDe(Fechas.sumarDias(e.fechaClave, -1));
      if (visperas.isAfter(ahora)) {
        plan.add(NotificacionPlan(
          id: idDe('e:${e.id}'),
          titulo: 'Mañana: evento de ${e.cliente}',
          cuerpo: 'Revisa la ficha logística en la Agenda.',
          cuando: visperas,
        ));
      }
      // Reserva parcial: tres días antes a las 09:00, cobrar el saldo.
      final cobro = nueveDe(Fechas.sumarDias(e.fechaClave, -3));
      if (e.estado == EstadosEvento.reservaParcial && e.saldoCentavos > 0 && cobro.isAfter(ahora)) {
        plan.add(NotificacionPlan(
          id: idDe('s:${e.id}'),
          titulo: 'Saldo pendiente de ${e.cliente}',
          cuerpo: 'Cobra ${Dinero.formatear(e.saldoCentavos)} antes del evento del ${Fechas.legible(e.fechaClave)}.',
          cuando: cobro,
        ));
      }
    }
    plan.sort((a, b) => a.cuando.compareTo(b.cuando));
    return plan.take(maximo).toList();
  }
}

/// Validación del formulario de recordatorio (mismos límites que las reglas).
class ValidacionRecordatorio {
  ValidacionRecordatorio._();

  static const maxTitulo = 100;

  /// Ejemplos del DERCAS 9 que se ofrecen como atajo.
  static const sugerencias = [
    'Comprar insumos',
    'Confirmar diseño del pastel',
    'Cobrar saldo pendiente del 50%',
  ];

  static String? titulo(String texto) {
    final t = texto.trim();
    if (t.isEmpty) return 'Escribe qué tienes que recordar.';
    if (t.length > maxTitulo) return 'Máximo $maxTitulo caracteres.';
    return null;
  }
}
