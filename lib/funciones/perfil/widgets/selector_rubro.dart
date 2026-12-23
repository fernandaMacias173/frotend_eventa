// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../logica/rubros.dart';
import '../../../core/textos_app.dart';
import 'textos_perfil.dart';

/// Selector de rubro con opción "Otro personalizado" (registro y perfil).
class SelectorRubro extends StatelessWidget {
  const SelectorRubro({
    super.key,
    required this.opcion,
    required this.personalizado,
    required this.alCambiar,
    this.habilitado = true,
  });

  final String? opcion;
  final TextEditingController personalizado;
  final ValueChanged<String?> alCambiar;
  final bool habilitado;

  /// Rubro final que se guarda en Firestore.
  static String resolver(String? opcion, TextEditingController personalizado) =>
      opcion == Rubros.otro ? personalizado.text.trim() : (opcion ?? '');

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      DropdownButtonFormField<String>(
        key: const ValueKey('rubro'),
        initialValue: opcion,
        isExpanded: true,
        onChanged: habilitado ? alCambiar : null,
        validator: (valor) =>
            valor == null ? context.textos.rubroElige : null,
        decoration: InputDecoration(labelText: context.textos.rubroTitulo),
        items: [
          for (final rubro in Rubros.opciones)
            DropdownMenuItem(
              value: rubro,
              child: Text(nombreRubro(context.textos, rubro), overflow: TextOverflow.ellipsis),
            ),
        ],
      ),
      if (opcion == Rubros.otro) ...[
        const SizedBox(height: 16),
        TextFormField(
          key: const ValueKey('rubro-personalizado'),
          controller: personalizado,
          enabled: habilitado,
          maxLength: Rubros.maxRubro,
          textCapitalization: TextCapitalization.sentences,
          validator: (v) => validarRubro(context.textos, v),
          decoration: InputDecoration(labelText: context.textos.rubroEscribe),
        ),
      ],
    ],
  );
}
