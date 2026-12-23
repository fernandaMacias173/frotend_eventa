// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/escritorio.dart';
import '../../../core/tema/colores.dart';
import '../../../core/tema/colores_contexto.dart';
import 'icono_categoria.dart';
import '../../../core/textos_app.dart';

/// Botones circulares "Todas" + categorías del negocio (v2.18): ícono
/// temático y selección animada en Lila suave. `null` = Todas.
class FiltroCategorias extends StatelessWidget {
  const FiltroCategorias({
    super.key,
    required this.categorias,
    required this.seleccionada,
    required this.alSeleccionar,
    this.rubro = '',
  });

  final List<String> categorias;

  /// Rubro del negocio: elige el ícono propio de cada categoría (v2.18).
  final String rubro;
  final String? seleccionada;
  final ValueChanged<String?> alSeleccionar;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final categoria in <String?>[null, ...categorias])
          _BotonCategoria(
            key: ValueKey('filtro-${categoria ?? 'todas'}'),
            etiqueta: categoria ?? context.textos.filtroTodas,
            icono: categoria == null ? Icons.apps_rounded : iconoCategoria(categoria, rubro: rubro),
            elegida: seleccionada == categoria,
            alTocar: () => alSeleccionar(categoria),
          ),
      ],
    ),
  );
}

class _BotonCategoria extends StatelessWidget {
  const _BotonCategoria({
    super.key,
    required this.etiqueta,
    required this.icono,
    required this.elegida,
    required this.alTocar,
  });

  final String etiqueta;
  final IconData icono;
  final bool elegida;
  final VoidCallback alTocar;

  static const _duracion = Duration(milliseconds: 220);

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: elegida,
    label: context.textos.categoriaValor(etiqueta),
    excludeSemantics: true,
    child: InkWell(
      onTap: alTocar,
      borderRadius: BorderRadius.circular(16),
      // Computadora: el botón toma el ancho de su nombre (una línea) para que
      // "Mesa de dulces" no se parta; en el teléfono sigue con 76 px.
      child: ConstrainedBox(
        constraints: Escritorio.activo(context)
            ? const BoxConstraints(minWidth: 76, maxWidth: 200)
            : const BoxConstraints.tightFor(width: 76),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: Escritorio.activo(context) ? 10 : 4, vertical: 4),
          child: Column(
            children: [
              AnimatedScale(
                scale: elegida ? 1.08 : 1,
                duration: _duracion,
                curve: Curves.easeOutBack,
                child: AnimatedContainer(
                  duration: _duracion,
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    // Seleccionada: Lila suave con borde Azul noche (DERCAS 19.3).
                    color: elegida ? ColoresEventa.secundario : context.colorSuave,
                    border: Border.all(
                      color: elegida ? ColoresEventa.primario : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: Icon(icono, color: elegida ? ColoresEventa.primario : context.colorTexto),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                etiqueta,
                maxLines: Escritorio.activo(context) ? 1 : 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontWeight: elegida ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
