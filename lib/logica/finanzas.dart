import 'cotizacion.dart';

/// Tipos de gasto del diccionario (DERCAS 22.1, `Gastos.tipo`).
class TiposGasto {
  TiposGasto._();

  static const insumo = 'insumo';
  static const transporte = 'transporte';
  static const dano = 'dano';
  static const ayudante = 'ayudante';
  static const otro = 'otro';

  static const etiquetas = <String, String>{
    insumo: 'Insumos',
    transporte: 'Transporte',
    dano: 'Daños',
    otro: 'Otro',
    ayudante: 'Ayudante',
  };

  /// Gastos operativos (todo lo que no es pago a ayudantes).
  static const operativos = [insumo, transporte, dano, otro];
}

/// Lo mínimo de un gasto para calcular (sin Firebase).
class MovimientoGasto {
  const MovimientoGasto({required this.tipo, required this.montoCentavos, this.anulado = false});
  final String tipo;
  final int montoCentavos;

  /// Anulado (v2.35): sigue visible en la lista, pero no suma en ningún cálculo.
  final bool anulado;
}

/// Ganancia Neta Real de un evento (DERCAS 11):
/// `Total pagado − Σ gastos operativos − Σ pagos a ayudantes`, en centavos.
class Rentabilidad {
  const Rentabilidad({
    required this.cobradoCentavos,
    required this.operativosCentavos,
    required this.ayudantesCentavos,
  });

  final int cobradoCentavos;
  final int operativosCentavos;
  final int ayudantesCentavos;

  int get gastosCentavos => operativosCentavos + ayudantesCentavos;
  int get gananciaCentavos => cobradoCentavos - gastosCentavos;
  bool get hayPerdida => gananciaCentavos < 0;

  /// Margen sobre lo cobrado en porcentaje entero (redondeo al más cercano,
  /// sin `double`); null si aún no se ha cobrado nada.
  int? get margenPorcentaje {
    if (cobradoCentavos <= 0) return null;
    final g = gananciaCentavos;
    final redondeo = (g.abs() * 100 * 2 + cobradoCentavos) ~/ (cobradoCentavos * 2);
    return g < 0 ? -redondeo : redondeo;
  }

  static Rentabilidad calcular({
    required int cobradoCentavos,
    required Iterable<MovimientoGasto> gastos,
  }) {
    var operativos = 0, ayudantes = 0;
    for (final g in gastos) {
      if (g.anulado) continue;
      if (g.tipo == TiposGasto.ayudante) {
        ayudantes += g.montoCentavos;
      } else {
        operativos += g.montoCentavos;
      }
    }
    return Rentabilidad(
      cobradoCentavos: cobradoCentavos,
      operativosCentavos: operativos,
      ayudantesCentavos: ayudantes,
    );
  }
}

/// Resumen financiero del mes en curso para el Dashboard (DERCAS 11):
/// suma la Ganancia Neta Real de los eventos Confirmados o Finalizados cuya
/// `fechaClave` cae en el mes. Reserva parcial no cuenta aquí: su saldo va a
/// "Por cobrar".
class ResumenMes {
  const ResumenMes({
    required this.cobradoCentavos,
    required this.gastosCentavos,
    required this.eventos,
    required this.porCobrarCentavos,
  });

  final int cobradoCentavos;
  final int gastosCentavos;
  final int eventos;
  final int porCobrarCentavos;

  int get gananciaCentavos => cobradoCentavos - gastosCentavos;

  Rentabilidad get comoRentabilidad => Rentabilidad(
        cobradoCentavos: cobradoCentavos,
        operativosCentavos: gastosCentavos,
        ayudantesCentavos: 0,
      );

  /// ¿Este evento entra en la ganancia del mes de [hoy] (AAAA-MM-DD)?
  static bool cuentaEnMes(ResumenEvento e, String hoy) =>
      EstadosEvento.cuentaParaCliente(e.estado) && e.fechaClave.startsWith(hoy.substring(0, 7));

  /// [gastosPorEvento] usa la misma clave que [eventos] (id del evento).
  static ResumenMes calcular({
    required Map<String, ResumenEvento> eventos,
    required Map<String, List<MovimientoGasto>> gastosPorEvento,
    required String hoy,
  }) {
    var cobrado = 0, gastos = 0, cuenta = 0, porCobrar = 0;
    for (final MapEntry(key: id, value: e) in eventos.entries) {
      if (e.estado == EstadosEvento.reservaParcial) {
        porCobrar += (e.totalCentavos - e.pagadoCentavos).clamp(0, e.totalCentavos);
      }
      if (!cuentaEnMes(e, hoy)) continue;
      cuenta++;
      cobrado += e.pagadoCentavos;
      for (final g in gastosPorEvento[id] ?? const <MovimientoGasto>[]) {
        if (!g.anulado) gastos += g.montoCentavos;
      }
    }
    return ResumenMes(
      cobradoCentavos: cobrado,
      gastosCentavos: gastos,
      eventos: cuenta,
      porCobrarCentavos: porCobrar,
    );
  }
}

/// Validación del formulario de gasto (mismos límites que las reglas, B2).
class ValidacionGasto {
  ValidacionGasto._();

  static const maxConcepto = 80;
  static const maxNombreAyudante = 60;

  /// $1.000.000,00 como tope de un solo gasto.
  static const maxMontoCentavos = 100000000;

  /// Los gastos se registran en eventos reales y abiertos: con fecha
  /// reservada (Reserva parcial) o Confirmados (DERCAS 11). Finalizado y
  /// Cancelado ya no se editan (DERCAS 15, reglas B2).
  static bool admiteGastos(String estado) => EstadosEvento.bloqueaCapacidad(estado);

  /// Anular o corregir un gasto (v2.35): también en Finalizado, para conciliar
  /// meses anteriores (excepción a DERCAS 15); nunca en Cancelado.
  static bool admiteAnulacion(String estado) => estado != EstadosEvento.cancelado;

  static const minMotivo = 3;
  static const maxMotivo = 120;

  static String? motivoAnulacion(String texto) {
    final t = texto.trim();
    if (t.length < minMotivo) return 'Explica el motivo (al menos 3 caracteres).';
    if (t.length > maxMotivo) return 'Usa como máximo 120 caracteres.';
    return null;
  }

  static String? concepto(String texto) {
    final t = texto.trim();
    if (t.isEmpty) return 'Escribe el concepto del gasto.';
    if (t.length > maxConcepto) return 'Máximo $maxConcepto caracteres.';
    return null;
  }

  static String? nombreAyudante(String texto) {
    final t = texto.trim();
    if (t.isEmpty) return 'Escribe el nombre del ayudante.';
    if (t.length > maxNombreAyudante) return 'Máximo $maxNombreAyudante caracteres.';
    return null;
  }

  static String? monto(int? centavos) {
    if (centavos == null || centavos <= 0) return 'Escribe un monto mayor que 0.';
    if (centavos > maxMontoCentavos) return 'El monto es demasiado alto.';
    return null;
  }
}
