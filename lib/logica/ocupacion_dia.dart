/// Semáforo de ocupación por día del calendario (DERCAS 14 y 16).
/// Sin Flutter ni Firebase.
library;

import 'cotizacion.dart';

/// Nivel del día. El color nunca va solo: la interfaz añade ícono y texto.
enum NivelDia {
  /// Menos del umbral amarillo (por defecto 80 %).
  verde,

  /// Desde el umbral amarillo y menos del 100 %.
  amarillo,

  /// 100 %: límite alcanzado (stock de algún ítem o producción del día).
  rojo,
}

/// Ocupación de un día calculada por `fechaClave`.
class OcupacionDia {
  const OcupacionDia({
    required this.fechaClave,
    required this.nivel,
    required this.porcentaje,
    required this.pedidosProduccion,
    required this.limiteProduccion,
    required this.eventosActivos,
    required this.conflicto,
  });

  final String fechaClave;
  final NivelDia nivel;

  /// Mayor ocupación entre sus límites, truncada a entero (solo para mostrar).
  final int porcentaje;
  final int pedidosProduccion;
  final int limiteProduccion;

  /// Eventos que no están cancelados (Borrador y Enviada incluidos), para
  /// marcar en el calendario que el día tiene actividad.
  final int eventosActivos;

  /// Capacidad superada (por ejemplo, reservas offline desde dos
  /// dispositivos, DERCAS 16): el dueño debe resolverlo.
  final bool conflicto;

  bool get produccionLlena =>
      limiteProduccion > 0 && pedidosProduccion >= limiteProduccion;

  /// Texto accesible del nivel (acompaña siempre al color).
  String get etiqueta => conflicto
      ? 'Conflicto'
      : switch (nivel) {
          NivelDia.verde => 'Disponible',
          NivelDia.amarillo => 'Casi lleno',
          NivelDia.rojo => 'Lleno',
        };

  /// Calcula la ocupación de cada día que tenga eventos no cancelados.
  /// Solo Reserva parcial y Confirmado consumen capacidad (RN-02); los demás
  /// días quedan en Verde. El nivel del día es el mayor entre producción y el
  /// stock de cada ítem; el bloqueo real sigue siendo por ítem (DERCAS 14).
  static Map<String, OcupacionDia> calcular({
    required Iterable<OcupacionEvento> eventos,
    required Map<String, int> stockTotales,
    required int limiteProduccionDiario,
    int umbralAmarillo = 80,
  }) {
    final activos = <String, int>{};
    final pedidos = <String, int>{};
    final usado = <String, Map<String, int>>{};
    for (final e in eventos) {
      if (e.estado == EstadosEvento.cancelado) continue;
      activos.update(e.fechaClave, (n) => n + 1, ifAbsent: () => 1);
      if (!EstadosEvento.bloqueaCapacidad(e.estado)) continue;
      if (e.tieneProduccion) {
        pedidos.update(e.fechaClave, (n) => n + 1, ifAbsent: () => 1);
      }
      final delDia = usado.putIfAbsent(e.fechaClave, () => {});
      for (final l in e.lineas.where((l) => l.control == 'stock')) {
        delDia.update(
          l.inventarioId,
          (n) => n + l.cantidad,
          ifAbsent: () => l.cantidad,
        );
      }
    }

    final umbral = umbralAmarillo.clamp(1, 100);
    final resultado = <String, OcupacionDia>{};
    for (final dia in activos.keys) {
      var nivel = NivelDia.verde;
      var porcentaje = 0;
      var conflicto = false;

      void medir(int ocupado, int total) {
        if (ocupado <= 0) return;
        if (total <= 0 || ocupado > total) conflicto = true;
        final n = total <= 0 || ocupado >= total
            ? NivelDia.rojo
            : ocupado * 100 >= umbral * total
            ? NivelDia.amarillo
            : NivelDia.verde;
        if (n.index > nivel.index) nivel = n;
        final p = total <= 0 ? 100 : ocupado * 100 ~/ total;
        if (p > porcentaje) porcentaje = p;
      }

      final pedidosDia = pedidos[dia] ?? 0;
      if (limiteProduccionDiario > 0) medir(pedidosDia, limiteProduccionDiario);
      for (final item in (usado[dia] ?? const <String, int>{}).entries) {
        medir(item.value, stockTotales[item.key] ?? 0);
      }
      resultado[dia] = OcupacionDia(
        fechaClave: dia,
        nivel: nivel,
        porcentaje: porcentaje,
        pedidosProduccion: pedidosDia,
        limiteProduccion: limiteProduccionDiario,
        eventosActivos: activos[dia]!,
        conflicto: conflicto,
      );
    }
    return resultado;
  }
}
