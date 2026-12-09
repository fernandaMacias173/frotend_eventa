// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/utilidades/dinero.dart';
import '../../../logica/cotizacion.dart';

/// Efectivo o Transferencia (DERCAS 15 y 22.1, v2.23), como píldora
/// segmentada.
class SelectorMetodoPago extends StatelessWidget {
  const SelectorMetodoPago({super.key, required this.metodo, required this.alCambiar});

  final String metodo;
  final ValueChanged<String> alCambiar;

  @override
  Widget build(BuildContext context) => SegmentedButton<String>(
        key: const ValueKey('metodo-pago'),
        showSelectedIcon: false,
        segments: const [
          ButtonSegment(
            value: MetodosPago.efectivo,
            label: Text('Efectivo'),
            icon: Icon(Icons.payments_outlined),
          ),
          ButtonSegment(
            value: MetodosPago.transferencia,
            label: Text('Transferencia'),
            icon: Icon(Icons.account_balance_outlined),
          ),
        ],
        selected: {metodo},
        onSelectionChanged: (v) => alCambiar(v.first),
      );
}

/// Pregunta cómo se pagó [montoCentavos]; null si se cancela.
Future<String?> pedirMetodoPago(BuildContext context, int montoCentavos) {
  var metodo = MetodosPago.efectivo;
  return showDialog<String>(
    context: context,
    builder: (c) => StatefulBuilder(
      builder: (c, actualizar) => AlertDialog(
        title: Text('Registrar pago de ${Dinero.formatear(montoCentavos)}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('¿Cómo te pagó el cliente?'),
            const SizedBox(height: 12),
            SelectorMetodoPago(metodo: metodo, alCambiar: (m) => actualizar(() => metodo = m)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancelar')),
          TextButton(
            key: const ValueKey('confirmar-metodo-pago'),
            onPressed: () => Navigator.pop(c, metodo),
            child: const Text('Registrar'),
          ),
        ],
      ),
    ),
  );
}
