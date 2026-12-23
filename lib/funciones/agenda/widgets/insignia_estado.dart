// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/tema/colores.dart';
import '../../../logica/cotizacion.dart';
import '../../../core/textos_app.dart';
import '../textos_agenda.dart';

/// Estado del evento con ícono y texto (no solo color). Texto Azul noche
/// sobre Lila, Menta, Ámbar, Coral o Blanco humo (DERCAS 19.3).
class InsigniaEstado extends StatelessWidget {
  const InsigniaEstado({super.key, required this.estado});
  final String estado;

  @override
  Widget build(BuildContext context) {
    final (color, icono) = switch (estado) {
      EstadosEvento.enviado => (ColoresEventa.secundario, Icons.send_outlined),
      EstadosEvento.reservaParcial => (
        ColoresEventa.ambar,
        Icons.hourglass_bottom,
      ),
      EstadosEvento.confirmado => (
        ColoresEventa.terciario,
        Icons.check_circle_outline,
      ),
      EstadosEvento.finalizado => (
        ColoresEventa.secundario,
        Icons.flag_outlined,
      ),
      EstadosEvento.cancelado => (ColoresEventa.coral, Icons.cancel_outlined),
      _ => (ColoresEventa.fondo, Icons.edit_note),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, size: 16, color: ColoresEventa.primario),
          const SizedBox(width: 4),
          // Flexible: en celdas angostas se recorta con "…" en vez de desbordar.
          Flexible(
            child: Text(
              estadoEvento(context.textos, estado),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: ColoresEventa.primario),
            ),
          ),
        ],
      ),
    );
  }
}
