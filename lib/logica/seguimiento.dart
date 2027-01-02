import 'cotizacion.dart';

/// Datos mínimos de un evento para el seguimiento del Dashboard (drill-down de
/// "Por cobrar (reservas)" y "Cotizaciones pendientes"). Lógica pura: sin
/// Flutter ni Firebase; la pantalla la arma con los eventos que ya escucha,
/// así que abrir el detalle no cuesta lecturas nuevas en Firestore.
class FichaSeguimiento {
  const FichaSeguimiento({
    required this.id,
    required this.clienteId,
    required this.clienteNombre,
    required this.fechaClave,
    required this.estado,
    required this.totalCentavos,
    required this.pagadoCentavos,
  });

  final String id;
  final String clienteId;
  final String clienteNombre;

  /// AAAA-MM-DD en hora de Ecuador (DERCAS 22.2).
  final String fechaClave;
  final String estado;
  final int totalCentavos;
  final int pagadoCentavos;

  /// Lo que falta cobrar; nunca negativo ni mayor que el total (igual que
  /// `Metricas.porCobrar`).
  int get saldoCentavos => (totalCentavos - pagadoCentavos).clamp(0, totalCentavos);

  /// AAAA-MM del evento.
  String get mes => fechaClave.substring(0, 7);
}

/// Cotizaciones pendientes de un mes (Borrador o Enviado).
class MesPendiente {
  const MesPendiente(this.mes, this.eventos);

  /// AAAA-MM.
  final String mes;

  /// Ordenadas por fecha, de la más antigua a la más reciente.
  final List<FichaSeguimiento> eventos;
}

/// Saldos por cobrar de un cliente (sus eventos en Reserva Parcial).
class SaldoCliente {
  const SaldoCliente({
    required this.clienteId,
    required this.clienteNombre,
    required this.saldoCentavos,
    required this.eventos,
  });

  final String clienteId;
  final String clienteNombre;
  final int saldoCentavos;

  /// Ordenados por fecha, del más antiguo al más reciente.
  final List<FichaSeguimiento> eventos;
}

class Seguimiento {
  Seguimiento._();

  /// Borrador y Enviado son las cotizaciones aún sin anticipo (DERCAS 15).
  static bool esPendiente(String estado) =>
      estado == EstadosEvento.borrador || estado == EstadosEvento.enviado;

  /// La fecha del evento ya pasó (p. ej., un Borrador de diciembre en enero).
  static bool vencido(FichaSeguimiento e, String hoy) => e.fechaClave.compareTo(hoy) < 0;

  /// Cotizaciones pendientes de **todas** las fechas, agrupadas por mes en
  /// orden cronológico: así aparecen también las de meses anteriores, que la
  /// métrica ya cuenta aunque la Agenda abra en el mes actual.
  static List<MesPendiente> pendientes(Iterable<FichaSeguimiento> eventos) {
    final lista = [for (final e in eventos) if (esPendiente(e.estado)) e]..sort(_porFecha);
    final grupos = <String, List<FichaSeguimiento>>{};
    for (final e in lista) {
      (grupos[e.mes] ??= []).add(e);
    }
    return [for (final MapEntry(:key, :value) in grupos.entries) MesPendiente(key, value)];
  }

  /// Saldos de los eventos en Reserva Parcial agrupados por cliente, del
  /// mayor saldo al menor. La suma coincide con `Metricas.porCobrar`; los
  /// eventos sin saldo no se listan porque no hay nada que cobrar.
  static List<SaldoCliente> porCobrar(Iterable<FichaSeguimiento> eventos) {
    final grupos = <String, List<FichaSeguimiento>>{};
    for (final e in eventos) {
      if (e.estado != EstadosEvento.reservaParcial || e.saldoCentavos == 0) continue;
      // Sin cliente enlazado se agrupa por el nombre escrito en el evento.
      final clave = e.clienteId.isEmpty ? 'nombre:${e.clienteNombre.trim()}' : e.clienteId;
      (grupos[clave] ??= []).add(e);
    }
    final saldos = [
      for (final lista in grupos.values)
        SaldoCliente(
          clienteId: lista.first.clienteId,
          // El nombre del evento más reciente, por si el cliente lo corrigió.
          clienteNombre: (lista..sort(_porFecha)).last.clienteNombre,
          saldoCentavos: lista.fold(0, (s, e) => s + e.saldoCentavos),
          eventos: lista,
        ),
    ];
    return saldos
      ..sort((a, b) {
        final porSaldo = b.saldoCentavos.compareTo(a.saldoCentavos);
        return porSaldo != 0 ? porSaldo : a.clienteNombre.toLowerCase().compareTo(b.clienteNombre.toLowerCase());
      });
  }

  static int _porFecha(FichaSeguimiento a, FichaSeguimiento b) {
    final f = a.fechaClave.compareTo(b.fechaClave);
    return f != 0 ? f : a.id.compareTo(b.id);
  }
}
