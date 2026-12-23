// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/textos_app.dart';

/// Selector Español / English de los documentos para el cliente
/// (DERCAS 19.8). Arranca en el idioma de la app y la elección no se guarda.
class SelectorIdiomaDocumento extends StatelessWidget {
  const SelectorIdiomaDocumento({super.key, required this.idioma, required this.alCambiar});

  final String idioma;
  final ValueChanged<String> alCambiar;

  @override
  Widget build(BuildContext context) {
    final t = context.textos;
    return Row(children: [
      Expanded(child: Text(t.documentoIdioma, style: Theme.of(context).textTheme.titleSmall)),
      SegmentedButton<String>(
        key: const ValueKey('idioma-documento'),
        showSelectedIcon: false,
        segments: [
          ButtonSegment(value: 'es', label: Text(t.documentoEspanol, key: const ValueKey('idioma-documento-es'))),
          ButtonSegment(value: 'en', label: Text(t.documentoIngles, key: const ValueKey('idioma-documento-en'))),
        ],
        selected: {idioma},
        onSelectionChanged: (s) => alCambiar(s.first),
      ),
    ]);
  }
}
