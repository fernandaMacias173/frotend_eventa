// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/tema/colores.dart';
import '../../../core/utilidades/dinero.dart';
import '../../../datos/modelos/item_inventario.dart';
import '../../../logica/catalogo.dart';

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
    final sufijo = switch (item.reglaCobro) {
      'hora' => ' / hora',
      'paquete' => ' / paquete',
      _ => '',
    };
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
                  _Foto(item.fotoPath),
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
                  Text(
                    '${Dinero.formatear(item.precioCentavos)}$sufijo',
                    style: textos.titleMedium,
                  ),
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

class _Foto extends StatelessWidget {
  const _Foto(this.url);
  final String url;

  @override
  Widget build(BuildContext context) {
    const icono = Icon(Icons.inventory_2_outlined, color: ColoresEventa.primario);
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: ColoresEventa.fondo,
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
