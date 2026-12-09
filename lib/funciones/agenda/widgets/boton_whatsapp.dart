// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/tema/colores.dart';

/// Botón Menta para escribir por WhatsApp (v2.23). Usa un ícono genérico de
/// chat, nunca el logo de WhatsApp; texto Azul noche sobre Menta (19.3).
class BotonWhatsapp extends StatelessWidget {
  const BotonWhatsapp({super.key, required this.alTocar, this.texto = 'WhatsApp', this.compacto = false});

  final VoidCallback? alTocar;
  final String texto;

  /// Solo el ícono (filas angostas); el texto queda como descripción.
  final bool compacto;

  @override
  Widget build(BuildContext context) {
    final estilo = FilledButton.styleFrom(
      backgroundColor: ColoresEventa.terciario,
      foregroundColor: ColoresEventa.primario,
      minimumSize: compacto ? const Size(48, 48) : const Size(0, 44),
      padding: compacto ? EdgeInsets.zero : const EdgeInsets.symmetric(horizontal: 16),
      shape: const StadiumBorder(),
    );
    if (compacto) {
      return Tooltip(
        message: texto,
        child: FilledButton(onPressed: alTocar, style: estilo, child: const Icon(Icons.chat_outlined, size: 20)),
      );
    }
    return FilledButton.icon(
      onPressed: alTocar,
      style: estilo,
      icon: const Icon(Icons.chat_outlined, size: 20),
      label: Text(texto),
    );
  }
}
