// Maqueta Visual (DERCAS 12.7): reglas puras del medidor de presupuesto.
// Montos en centavos enteros (22.2).

enum EstadoPresupuesto { dentro, cerca, excedido }

/// Porcentaje del tope de materiales desde el que se avisa "cerca del límite".
const umbralCercaPorciento = 90;

int sumarCentavos(Iterable<int> montos) => montos.fold(0, (a, b) => a + b);

class ResumenPresupuesto {
  const ResumenPresupuesto({required this.presupuesto, required this.envio, required this.materiales});

  /// Presupuesto total del cliente (todo incluido).
  final int presupuesto;

  /// Envío / transporte + mano de obra / montaje (reserva fija).
  final int envio;

  /// Material de la maqueta, calculado como el Cotizador (con descuentos).
  final int materiales;

  /// Tope disponible para materiales: presupuesto − envío y montaje.
  int get tope => presupuesto - envio;
  int get total => materiales + envio;
  int get disponible => tope - materiales;

  /// Como el envío es fijo, pasarse del tope de materiales es lo mismo que
  /// pasarse del total. Si el envío ya consume todo el presupuesto, no queda
  /// margen y se marca en rojo.
  EstadoPresupuesto get estado {
    if (tope <= 0 || materiales > tope) return EstadoPresupuesto.excedido;
    if (materiales * 100 >= tope * umbralCercaPorciento) return EstadoPresupuesto.cerca;
    return EstadoPresupuesto.dentro;
  }
}
