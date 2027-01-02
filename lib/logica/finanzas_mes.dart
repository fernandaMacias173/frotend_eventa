import 'cotizacion.dart';
import 'seguimiento.dart';

/// Finanzas por mes (DERCAS 11, v2.35): selector de mes y año con
/// "Ganancia por eventos del mes" (regla de la Ganancia del mes aplicada al mes
/// elegido, por `fechaClave` del evento), "Cobrado en el mes" (por la fecha real
/// de cada pago) y "Pendientes / por conciliar". Lógica pura: sin Flutter ni
/// Firebase. Los meses son `AAAA-MM`.
class FinanzasMes {
  FinanzasMes._();

  static final _formato = RegExp(r'^\d{4}-(0[1-9]|1[0-2])$');

  static bool esMes(String mes) => _formato.hasMatch(mes);

  /// AAAA-MM de una fechaClave (AAAA-MM-DD).
  static String mesDe(String fechaClave) => fechaClave.substring(0, 7);

  /// Mes desplazado [meses] hacia adelante (o atrás si es negativo).
  static String desplazar(String mes, int meses) {
    final total = int.parse(mes.substring(0, 4)) * 12 + int.parse(mes.substring(5, 7)) - 1 + meses;
    final anio = total ~/ 12, numero = total % 12 + 1;
    return '${anio.toString().padLeft(4, '0')}-${numero.toString().padLeft(2, '0')}';
  }

  /// Primer día del mes: sirve como "hoy" para `ResumenMes.calcular`, que
  /// compara por el prefijo AAAA-MM.
  static String primerDia(String mes) => '$mes-01';

  /// Eventos cuyos gastos hay que escuchar en el mes elegido: los que cuentan
  /// para la Ganancia (Confirmados o Finalizados con fecha en el mes). Solo
  /// esos, para no abrir lecturas de meses que no se están viendo.
  static List<String> eventosConGastos(Map<String, ResumenEvento> eventos, String mes) => [
        for (final MapEntry(:key, :value) in eventos.entries)
          if (EstadosEvento.cuentaParaCliente(value.estado) && value.fechaClave.startsWith(mes)) key,
      ]..sort();

  /// Pagos cuya fecha real cae en [mes], de cualquier evento (también de
  /// eventos Cancelados: el dinero se recibió, DERCAS 15). Ordenados por fecha.
  static CobradoMes cobrado(Iterable<PagoDelMes> pagos, String mes) {
    final lista = [for (final p in pagos) if (p.fechaClave.startsWith(mes)) p]
      ..sort((a, b) {
        final f = a.fechaClave.compareTo(b.fechaClave);
        return f != 0 ? f : a.eventoId.compareTo(b.eventoId);
      });
    final porMetodo = <String, int>{};
    var total = 0;
    for (final p in lista) {
      total += p.montoCentavos;
      porMetodo[p.metodoPago] = (porMetodo[p.metodoPago] ?? 0) + p.montoCentavos;
    }
    return CobradoMes(totalCentavos: total, porMetodo: porMetodo, pagos: lista);
  }

  /// Lo que queda por conciliar en [mes]: Reservas Parciales con saldo (las de
  /// fecha pasada se marcan con `Seguimiento.vencido`) y Borradores o Enviadas
  /// cuya fecha ya pasó.
  static ConciliacionMes conciliar(Iterable<FichaSeguimiento> eventos, String mes, String hoy) {
    final delMes = [for (final e in eventos) if (e.fechaClave.startsWith(mes)) e]
      ..sort((a, b) {
        final f = a.fechaClave.compareTo(b.fechaClave);
        return f != 0 ? f : a.id.compareTo(b.id);
      });
    final reservas = [
      for (final e in delMes)
        if (e.estado == EstadosEvento.reservaParcial && e.saldoCentavos > 0) e,
    ];
    final vencidas = [
      for (final e in delMes)
        if (Seguimiento.esPendiente(e.estado) && Seguimiento.vencido(e, hoy)) e,
    ];
    return ConciliacionMes(
      reservasConSaldo: reservas,
      cotizacionesVencidas: vencidas,
      saldoCentavos: reservas.fold(0, (s, e) => s + e.saldoCentavos),
    );
  }
}

/// Un pago registrado en un evento (`Eventos.pagos`, 22.1).
class PagoDelMes {
  const PagoDelMes({
    required this.eventoId,
    required this.clienteNombre,
    required this.fechaClaveEvento,
    required this.fechaClave,
    required this.montoCentavos,
    this.metodoPago = '',
  });

  final String eventoId;
  final String clienteNombre;
  final String fechaClaveEvento;

  /// Fecha real del pago (AAAA-MM-DD, hora de Ecuador).
  final String fechaClave;
  final int montoCentavos;

  /// `efectivo`, `transferencia` o vacío en pagos anteriores (v2.23).
  final String metodoPago;
}

class CobradoMes {
  const CobradoMes({required this.totalCentavos, required this.porMetodo, required this.pagos});
  final int totalCentavos;
  final Map<String, int> porMetodo;
  final List<PagoDelMes> pagos;
}

class ConciliacionMes {
  const ConciliacionMes({
    required this.reservasConSaldo,
    required this.cotizacionesVencidas,
    required this.saldoCentavos,
  });
  final List<FichaSeguimiento> reservasConSaldo;
  final List<FichaSeguimiento> cotizacionesVencidas;
  final int saldoCentavos;

  bool get vacia => reservasConSaldo.isEmpty && cotizacionesVencidas.isEmpty;
}
