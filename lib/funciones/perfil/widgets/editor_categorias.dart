// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/tema/colores.dart';
import '../../../logica/rubros.dart';
import '../../../core/textos_app.dart';
import 'textos_perfil.dart';

/// Categorías propias del negocio, editables (DERCAS 12.1 y 22.1).
class EditorCategorias extends StatefulWidget {
  const EditorCategorias({
    super.key,
    required this.categorias,
    required this.rubro,
    required this.alCambiar,
    this.habilitado = true,
  });

  final List<String> categorias;
  final String rubro;
  final VoidCallback alCambiar;
  final bool habilitado;

  @override
  State<EditorCategorias> createState() => _EditorCategoriasState();
}

class _EditorCategoriasState extends State<EditorCategorias> {
  final _nueva = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _nueva.dispose();
    super.dispose();
  }

  void _anadir() {
    // Mismas reglas que Rubros.anadir, con el mensaje en el idioma elegido.
    final error = errorCategoria(context.textos, widget.categorias, _nueva.text) ??
        Rubros.anadir(widget.categorias, _nueva.text);
    setState(() => _error = error);
    if (error == null) {
      _nueva.clear();
      widget.alCambiar();
    }
  }

  void _usarSugeridas() {
    for (final c in Rubros.categoriasSugeridas(widget.rubro)) {
      Rubros.anadir(widget.categorias, c);
    }
    setState(() => _error = null);
    widget.alCambiar();
  }

  @override
  Widget build(BuildContext context) {
    final sugeridas = Rubros.categoriasSugeridas(widget.rubro);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(context.textos.categoriasTitulo, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Text(
          context.textos.categoriasAyuda,
        ),
        const SizedBox(height: 16),
        if (widget.categorias.isEmpty)
          Text(context.textos.categoriasVacio)
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final categoria in widget.categorias)
                InputChip(
                  label: Text(categoria),
                  // Texto Azul noche sobre Lila suave (DERCAS 19.3).
                  backgroundColor: ColoresEventa.secundario,
                  labelStyle: const TextStyle(color: ColoresEventa.primario),
                  deleteIconColor: ColoresEventa.primario,
                  side: BorderSide.none,
                  deleteButtonTooltipMessage: context.textos.categoriaQuitar(categoria),
                  onDeleted: widget.habilitado
                      ? () {
                          setState(() => widget.categorias.remove(categoria));
                          widget.alCambiar();
                        }
                      : null,
                ),
            ],
          ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                key: const ValueKey('nueva-categoria'),
                controller: _nueva,
                enabled: widget.habilitado,
                maxLength: Rubros.maxCategoria,
                textCapitalization: TextCapitalization.sentences,
                onSubmitted: (_) => _anadir(),
                decoration: InputDecoration(
                  labelText: context.textos.categoriaNueva,
                  errorText: _error,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: IconButton.filled(
                key: const ValueKey('anadir-categoria'),
                tooltip: context.textos.categoriaAnadir,
                onPressed: widget.habilitado ? _anadir : null,
                icon: const Icon(Icons.add),
              ),
            ),
          ],
        ),
        if (sugeridas.isNotEmpty &&
            !sugeridas.every(
              (s) => widget.categorias.any((c) => c.toLowerCase() == s.toLowerCase()),
            ))
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: widget.habilitado ? _usarSugeridas : null,
              icon: const Icon(Icons.auto_awesome_outlined),
              label: Text(context.textos.categoriasSugeridas),
            ),
          ),
      ],
    );
  }
}
