import '../core/utilidades/dinero.dart';
import '../core/utilidades/fechas.dart';
import 'cotizacion.dart';

/// Lo mínimo de un evento para alertas y notificaciones (sin Firebase).
class EventoAviso {
  const EventoAviso({
    required this.ocupacion,
    required this.cliente,
    required this.saldoCentavos,
  });

  final OcupacionEvento ocupacion;
  final String cliente;
  final int saldoCentavos;

  String get id => ocupacion.id;
  String get fechaClave => ocupacion.fechaClave;
  String get estado => ocupacion.estado;
}

/// Lo mínimo de un recordatorio (DERCAS 22.1, `Recordatorios`).
class TareaAviso {
  const TareaAviso({
    required this.id,
    required this.titulo,
    required this.fechaHora,
    required this.completado,
    this.eventoId = '',
  });

  final String id;
  final String titulo;
  final DateTime fechaHora;
  final bool completado;
  final String eventoId;

  String get fechaClave => Fechas.fechaClave(fechaHora);
}

enum TipoAlerta { conflicto, recordatorioVencido, recordatorioHoy, saldoPendiente, eventoProximo }

class Alerta {
  const Alerta({
    required this.tipo,
    required this.titulo,
    required this.detalle,
    this.eventoId,
    this.recordatorioId,
  });

  final TipoAlerta tipo;
  final String titulo;
  final String detalle;
  final String? eventoId;
  final String? recordatorioId;
}

/// Alertas automáticas del Dashboard (DERCAS 9 y 16).
class Alertas {
  Alertas._();

  /// "Hoy", "Mañana" o "En N días" respecto a [hoy].
  static String cuando(String fechaClave, String hoy) {
    if (fechaClave == hoy) return 'Hoy';
    if (fechaClave == Fechas.sumarDias(hoy, 1)) return 'Mañana';
    for (var n = 2; n <= 7; n++) {
      if (fechaClave == Fechas.sumarDias(hoy, n)) return 'En $n días';
    }
    return Fechas.legible(fechaClave);
  }

  static bool _entre(String fecha, String hoy, int dias) =>
      fecha.compareTo(hoy) >= 0 && fecha.compareTo(Fechas.sumarDias(hoy, dias)) <= 0;

  /// [stockTotales] y [nombres]: inventarioId → stockTotal / nombre.
  static List<Alerta> calcular({
    required List<EventoAviso> eventos,
    required List<TareaAviso> recordatorios,
    required Map<String, int> stockTotales,
    required Map<String, String> nombres,
    required int limiteProduccionDiario,
    required String hoy,
  }) {
    final alertas = <Alerta>[];
    final bloquean = eventos.where((e) => EstadosEvento.bloqueaCapacidad(e.estado)).toList()
      ..sort((a, b) => a.fechaClave.compareTo(b.fechaClave));

    // Conflicto de capacidad: puede aparecer al sincronizar reservas hechas
    // sin conexión desde dos dispositivos (DERCAS 16). Solo días futuros.
    final uso = UsoStock.de(bloquean.map((e) => e.ocupacion));
    final dias = {...uso.dias, ...bloquean.map((e) => e.fechaClave)}.where((d) => d.compareTo(hoy) >= 0).toList()
      ..sort();
    for (final dia in dias) {
      for (final MapEntry(key: item, value: usado) in uso.delDia(dia).entries) {
        final total = stockTotales[item] ?? 0;
        if (usado > total) {
          alertas.add(Alerta(
            tipo: TipoAlerta.conflicto,
            titulo: 'Conflicto de stock el ${Fechas.legible(dia)}',
            detalle: '${nombres[item] ?? 'Un artículo'}: reservaste $usado y solo tienes $total.',
          ));
        }
      }
      if (limiteProduccionDiario > 0) {
        final pedidos = bloquean.where((e) => e.fechaClave == dia && e.ocupacion.tieneProduccion).length;
        if (pedidos > limiteProduccionDiario) {
          alertas.add(Alerta(
            tipo: TipoAlerta.conflicto,
            titulo: 'Conflicto de producción el ${Fechas.legible(dia)}',
            detalle: 'Hay $pedidos pedidos y tu límite es $limiteProduccionDiario por día.',
          ));
        }
      }
    }

    final pendientes = recordatorios.where((r) => !r.completado).toList()
      ..sort((a, b) => a.fechaHora.compareTo(b.fechaHora));
    for (final r in pendientes) {
      final dia = r.fechaClave;
      if (dia.compareTo(hoy) > 0) continue;
      alertas.add(Alerta(
        tipo: dia == hoy ? TipoAlerta.recordatorioHoy : TipoAlerta.recordatorioVencido,
        titulo: r.titulo,
        detalle: dia == hoy ? 'Para hoy' : 'Vencido desde el ${Fechas.legible(dia)}',
        recordatorioId: r.id,
        eventoId: r.eventoId.isEmpty ? null : r.eventoId,
      ));
    }

    for (final e in bloquean) {
      if (e.estado == EstadosEvento.reservaParcial && e.saldoCentavos > 0 && _entre(e.fechaClave, hoy, 7)) {
        alertas.add(Alerta(
          tipo: TipoAlerta.saldoPendiente,
          titulo: 'Cobrar saldo de ${e.cliente}: ${Dinero.formatear(e.saldoCentavos)}',
          detalle: 'Evento ${cuando(e.fechaClave, hoy).toLowerCase()} (${Fechas.legible(e.fechaClave)}).',
          eventoId: e.id,
        ));
      }
    }
    // Un evento con saldo por cobrar ya tiene su alerta (que abre el mismo
    // evento): no se repite como "evento próximo".
    final conCobro = {for (final a in alertas) if (a.tipo == TipoAlerta.saldoPendiente) a.eventoId};
    for (final e in bloquean) {
      if (_entre(e.fechaClave, hoy, 3) && !conCobro.contains(e.id)) {
        alertas.add(Alerta(
          tipo: TipoAlerta.eventoProximo,
          titulo: '${cuando(e.fechaClave, hoy)}: evento de ${e.cliente}',
          detalle: Fechas.larga(e.fechaClave),
          eventoId: e.id,
        ));
      }
    }
    return alertas;
  }
}
