// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/tema/colores.dart';
import '../../../core/tema/colores_contexto.dart';
import '../../../core/utilidades/dinero.dart';
import '../../../datos/modelos/item_inventario.dart';
import '../../../logica/catalogo.dart';
import '../../../logica/modalidad_cobro.dart';
import 'icono_categoria.dart';

class TarjetaItem extends StatelessWidget {
  const TarjetaItem({
    super.key,
    required this.item,
    required this.alEditar,
    required this.alCambiarActivo,
    required this.alEliminar,
  });

  final ItemInventario item;
  final VoidCallback alEditar;
  final ValueChanged<bool> alCambiarActivo;
  final VoidCallback alEliminar;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return Card(
      child: InkWell(
        onTap: alEditar,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Foto(item.fotoPath, item.categoria),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.nombre, style: textos.titleMedium),
                        Text(item.categoria, style: textos.bodySmall),
                        if (item.descripcion.isNotEmpty)
                          Text(
                            item.descripcion,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        const SizedBox(height: 4),
                        Text(
                          Catalogo.capacidad(item.control, item.stockTotal),
                          style: textos.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(child: InsigniaPrecio(item: item)),
                ],
              ),
              const Divider(height: 24),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Switch(
                        value: item.activo,
                        onChanged: alCambiarActivo,
                      ),
                      Text(item.activo ? 'Activo' : 'Inactivo'),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Editar ${item.nombre}',
                        onPressed: alEditar,
                        icon: const Icon(Icons.edit_outlined),
                      ),
                      IconButton(
                        tooltip: 'Eliminar ${item.nombre}',
                        onPressed: alEliminar,
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Precio con su modalidad: `$15,00 / día`, `$25,00 / hora`, `$1,50 c/u`
/// (DERCAS v2.9). Lila suave con texto Azul noche (DERCAS 19.3).
class InsigniaPrecio extends StatelessWidget {
  const InsigniaPrecio({super.key, required this.item});
  final ItemInventario item;

  @override
  Widget build(BuildContext context) {
    final icono = switch (item.reglaCobro) {
      'dia' => Icons.date_range_outlined,
      'hora' => Icons.schedule,
      'paquete' => Icons.inventory_2_outlined,
      _ => Icons.sell_outlined,
    };
    return Container(
      key: ValueKey('precio-${item.id}'),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: ColoresEventa.secundario,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, size: 16, color: ColoresEventa.primario),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              '${Dinero.formatear(item.precioCentavos)}'
              '${ModalidadCobro.sufijo(item.reglaCobro)}',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: ColoresEventa.primario,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Foto extends StatelessWidget {
  const _Foto(this.url, this.categoria);
  final String url;

  /// Sin foto se muestra el ícono temático de la categoría (v2.18).
  final String categoria;

  @override
  Widget build(BuildContext context) {
    final icono = Icon(iconoCategoria(categoria), color: context.colorTexto);
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: context.colorSuave,
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: url.startsWith('https://')
          ? Image.network(
              url,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => icono,
            )
          : icono,
    );
  }
}
