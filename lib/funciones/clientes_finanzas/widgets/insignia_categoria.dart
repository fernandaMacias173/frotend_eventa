// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/tema/colores.dart';
import '../../../core/textos_app.dart';
import '../textos_clientes.dart';

/// Insignia Normal / Recurrente / VIP. Texto Azul noche sobre Lila, Menta o
/// Blanco humo (DERCAS 19.3); siempre con ícono y texto, no solo color.
class InsigniaCategoria extends StatelessWidget {
  const InsigniaCategoria({super.key, required this.categoria});
  final String categoria;

  @override
  Widget build(BuildContext context) {
    final (color, icono) = switch (categoria) {
      'vip' => (ColoresEventa.secundario, Icons.star),
      'recurrente' => (ColoresEventa.terciario, Icons.repeat),
      _ => (ColoresEventa.fondo, Icons.person_outline),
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
          Text(
            categoriaCliente(context.textos, categoria),
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: ColoresEventa.primario,
            ),
          ),
        ],
      ),
    );
  }
}
