// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/tema/colores.dart';
import '../../../core/utilidades/dinero.dart';
import '../../../datos/modelos/item_inventario.dart';
import 'lista_articulos.dart';
import '../../../core/textos_app.dart';
import '../textos_cotizador.dart';

/// Vista previa de un artículo (v2.18): foto grande y miniaturas de los
/// demás artículos de su categoría para pasar de uno a otro. Cada artículo
/// tiene una sola foto (`fotoPath`, DERCAS 22.1).
Future<void> mostrarVistaPrevia(
  BuildContext context, {
  required ItemInventario item,
  required List<ItemInventario> vecinos,
  required String rubro,
}) {
  final galeria = vecinos.any((v) => v.id == item.id) ? vecinos : [item, ...vecinos];
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _VistaPrevia(
      galeria: galeria,
      inicial: galeria.indexWhere((v) => v.id == item.id),
      rubro: rubro,
    ),
  );
}

class _VistaPrevia extends StatefulWidget {
  const _VistaPrevia({required this.galeria, required this.inicial, required this.rubro});
  final List<ItemInventario> galeria;
  final int inicial;
  final String rubro;

  @override
  State<_VistaPrevia> createState() => _VistaPreviaState();
}

class _VistaPreviaState extends State<_VistaPrevia> {
  late int _actual = widget.inicial;
  late final _paginas = PageController(initialPage: widget.inicial);

  @override
  void dispose() {
    _paginas.dispose();
    super.dispose();
  }

  void _ir(int i) => _paginas.animateToPage(i, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final item = widget.galeria[_actual];
    final alto = MediaQuery.sizeOf(context).height;
    return SafeArea(
      key: const ValueKey('vista-previa'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: (alto * 0.42).clamp(200, 360),
              child: PageView.builder(
                controller: _paginas,
                itemCount: widget.galeria.length,
                onPageChanged: (i) => setState(() => _actual = i),
                itemBuilder: (_, i) {
                  final v = widget.galeria[i];
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: i == widget.inicial
                        ? Hero(tag: 'articulo-${v.id}', child: FotoArticulo(item: v, tamanoIcono: 72, rubro: widget.rubro))
                        : FotoArticulo(item: v, tamanoIcono: 72, rubro: widget.rubro),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            Text(item.nombre, style: textos.titleLarge, key: const ValueKey('vista-previa-nombre')),
            Text(
              '${Dinero.formatear(item.precioCentavos)}${sufijoPrecio(context.textos, item.reglaCobro)} · '
              '${modalidadRubro(context.textos, item.reglaCobro, widget.rubro)}',
              style: textos.bodyMedium,
            ),
            if (item.descripcion.trim().isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(item.descripcion, maxLines: 4, overflow: TextOverflow.ellipsis),
            ],
            if (widget.galeria.length > 1) ...[
              const SizedBox(height: 12),
              SizedBox(
                height: 60,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: widget.galeria.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (_, i) => Semantics(
                    button: true,
                    selected: i == _actual,
                    label: context.textos.verArticulo(widget.galeria[i].nombre),
                    excludeSemantics: true,
                    child: GestureDetector(
                      key: ValueKey('miniatura-${widget.galeria[i].id}'),
                      onTap: () => _ir(i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 60,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: i == _actual ? ColoresEventa.secundario : Colors.transparent,
                            width: 3,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(7),
                          child: FotoArticulo(item: widget.galeria[i], tamanoIcono: 22, rubro: widget.rubro),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 12),
            OutlinedButton(onPressed: () => Navigator.pop(context), child: Text(context.textos.legalCerrar)),
          ],
        ),
      ),
    );
  }
}
