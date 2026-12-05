// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/tema/colores.dart';
import '../../../core/tema/colores_contexto.dart';

/// Mensaje de la conversación: el del dueño a la derecha (Lila suave, texto
/// Azul noche), el del asistente a la izquierda (superficie blanca).
class BurbujaAsistente extends StatelessWidget {
  const BurbujaAsistente({super.key, required this.texto, this.delUsuario = false, this.lineas = const []});

  final String texto;
  final bool delUsuario;
  final List<String> lineas;

  @override
  Widget build(BuildContext context) => Align(
        alignment: delUsuario ? Alignment.centerRight : Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.85),
          child: Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: delUsuario ? ColoresEventa.secundario : context.colorTarjeta,
              border: delUsuario ? null : Border.all(color: context.colorBorde),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(texto, style: TextStyle(color: delUsuario ? ColoresEventa.primario : context.colorTexto)),
                for (final l in lineas)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text('• $l', style: TextStyle(color: delUsuario ? ColoresEventa.primario : context.colorTexto)),
                  ),
              ],
            ),
          ),
        ),
      );
}
