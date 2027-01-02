import 'cotizacion.dart';
import 'finanzas.dart';

/// Presupuesto operativo mensual, "Caja del mes" (DERCAS 11.1, v2.16).
///
/// El dueño fija un tope en centavos (se guarda solo en el teléfono) y la
/// app lo compara con los gastos reales registrados en los eventos del mes
/// (Gastos de Firestore). No crea campos ni colecciones nuevas.
class CategoriasCaja {
  CategoriasCaja._();

  /// Nombre de cada tipo de gasto (DERCAS 22.1) dentro de la Caja del mes.
  static const etiquetas = <String, String>{
    TiposGasto.dano: 'Reposición de mobiliario',
    TiposGasto.transporte: 'Pasajes y fletes',
    TiposGasto.ayudante: 'Pago de ayudantes',
    TiposGasto.insumo: 'Insumos',
    TiposGasto.otro: 'Otros',
  };

  /// Orden fijo del desglose.
  static const orden = [
    TiposGasto.dano,
    TiposGasto.transporte,
    TiposGasto.ayudante,
    TiposGasto.insumo,
    TiposGasto.otro,
  ];
}

class EstadoCaja {
  const EstadoCaja({
    required this.topeCentavos,
    required this.gastadoCentavos,
    required this.porCategoria,
  });

  /// 0 si el dueño aún no fijó un tope.
  final int topeCentavos;
  final int gastadoCentavos;

  /// Tipo de gasto → centavos (solo los que tienen gasto).
  final Map<String, int> porCategoria;

  /// Desde este porcentaje se muestra la alerta en Coral.
  static const umbralAlerta = 80;

  bool get tieneTope => topeCentavos > 0;

  /// Lo que queda; negativo si se pasó del tope.
  int get disponibleCentavos => topeCentavos - gastadoCentavos;

  bool get excedido => tieneTope && gastadoCentavos > topeCentavos;

  /// Porcentaje entero gastado (redondeado hacia abajo, sin `double`).
  int get porcentaje => tieneTope ? gastadoCentavos * 100 ~/ topeCentavos : 0;

  /// "Alerta en Coral al superar el 80 %": estrictamente mayor que el 80 %,
  /// comparado en centavos para no perder precisión.
  bool get enAlerta => tieneTope && gastadoCentavos * 100 > topeCentavos * umbralAlerta;

  /// Fracción 0–1 para dibujar la barra (la barra se llena al 100 %).
  double get fraccionBarra =>
      !tieneTope ? 0 : (gastadoCentavos >= topeCentavos ? 1 : gastadoCentavos / topeCentavos);

  /// ¿Los gastos de este evento entran en la caja del mes de [hoy]?
  /// Cuenta cualquier evento del mes con gastos registrados: Reserva
  /// parcial, Confirmado, Finalizado y también Cancelado (el dinero ya
  /// salió). Borrador y Enviada no admiten gastos.
  static bool cuentaEnCaja(ResumenEvento e, String hoy) =>
      e.estado != EstadosEvento.borrador &&
      e.estado != EstadosEvento.enviado &&
      e.fechaClave.startsWith(hoy.substring(0, 7));

  /// [gastosPorEvento] usa la misma clave que [eventos] (id del evento).
  static EstadoCaja calcular({
    required int topeCentavos,
    required Map<String, ResumenEvento> eventos,
    required Map<String, List<MovimientoGasto>> gastosPorEvento,
    required String hoy,
  }) {
    final porCategoria = <String, int>{};
    var gastado = 0;
    for (final MapEntry(key: id, value: e) in eventos.entries) {
      if (!cuentaEnCaja(e, hoy)) continue;
      for (final g in gastosPorEvento[id] ?? const <MovimientoGasto>[]) {
        if (g.anulado) continue;
        gastado += g.montoCentavos;
        final tipo = CategoriasCaja.etiquetas.containsKey(g.tipo) ? g.tipo : TiposGasto.otro;
        porCategoria[tipo] = (porCategoria[tipo] ?? 0) + g.montoCentavos;
      }
    }
    return EstadoCaja(
      topeCentavos: topeCentavos < 0 ? 0 : topeCentavos,
      gastadoCentavos: gastado,
      porCategoria: porCategoria,
    );
  }
}

/// Validación del tope mensual (mismo máximo que un gasto, DERCAS 22.2).
class ValidacionPresupuesto {
  ValidacionPresupuesto._();

  static String? tope(int? centavos) {
    if (centavos == null || centavos <= 0) return 'Escribe un tope mayor que 0.';
    if (centavos > ValidacionGasto.maxMontoCentavos) return 'El tope es demasiado alto.';
    return null;
  }
}
