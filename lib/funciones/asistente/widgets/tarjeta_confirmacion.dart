// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/tema/colores.dart';
import '../../../logica/asistente/asistente.dart';

/// Tarjeta de confirmación del asistente (RN-07): muestra lo interpretado
/// y no guarda nada hasta "Confirmar y guardar".
class TarjetaConfirmacion extends StatelessWidget {
  const TarjetaConfirmacion({
    super.key,
    required this.accion,
    required this.guardando,
    required this.alConfirmar,
    required this.alCancelar,
  });

  final AccionPendiente accion;
  final bool guardando;
  final VoidCallback alConfirmar;
  final VoidCallback alCancelar;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return Card(
      key: const ValueKey('tarjeta-confirmacion'),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: ColoresEventa.primario, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              const Icon(Icons.fact_check_outlined, color: ColoresEventa.primario),
              const SizedBox(width: 8),
              Expanded(child: Text('Confirma antes de guardar', style: textos.titleMedium)),
            ]),
            const SizedBox(height: 12),
            for (final (etiqueta, valor) in accion.filas)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 96,
                      child: Text(etiqueta, style: const TextStyle(fontWeight: FontWeight.w600)),
                    ),
                    Expanded(child: Text(valor, key: ValueKey('fila-$etiqueta'))),
                  ],
                ),
              ),
            const SizedBox(height: 4),
            Text('También puedes decir "Sí, confirmar" o "Cancelar".', style: textos.bodySmall),
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  key: const ValueKey('asistente-cancelar'),
                  onPressed: guardando ? null : alCancelar,
                  icon: const Icon(Icons.edit_off_outlined),
                  label: const Text('Corregir / Cancelar'),
                ),
                FilledButton.icon(
                  key: const ValueKey('asistente-confirmar'),
                  onPressed: guardando ? null : alConfirmar,
                  icon: guardando
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.check),
                  label: const Text('Confirmar y guardar'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
