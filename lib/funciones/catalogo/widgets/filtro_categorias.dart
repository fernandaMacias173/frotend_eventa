// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/tema/colores.dart';

/// Chips "Todas" + categorías propias del negocio. `null` = Todas.
class FiltroCategorias extends StatelessWidget {
  const FiltroCategorias({
    super.key,
    required this.categorias,
    required this.seleccionada,
    required this.alSeleccionar,
  });

  final List<String> categorias;
  final String? seleccionada;
  final ValueChanged<String?> alSeleccionar;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        for (final categoria in <String?>[null, ...categorias])
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              key: ValueKey('filtro-${categoria ?? 'todas'}'),
              label: Text(categoria ?? 'Todas'),
              selected: seleccionada == categoria,
              onSelected: (_) => alSeleccionar(categoria),
              // Texto Azul noche sobre Lila suave (DERCAS 19.3).
              selectedColor: ColoresEventa.secundario,
              backgroundColor: ColoresEventa.superficie,
              labelStyle: const TextStyle(color: ColoresEventa.primario),
              checkmarkColor: ColoresEventa.primario,
            ),
          ),
      ],
    ),
  );
}
