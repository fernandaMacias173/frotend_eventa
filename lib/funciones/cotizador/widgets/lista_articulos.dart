// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/utilidades/dinero.dart';
import '../../../datos/modelos/item_inventario.dart';
import '../../../logica/cotizacion.dart';

const _sufijos = {'unidad': 'c/u', 'hora': 'por hora', 'paquete': 'paquete'};

/// Artículos activos del catálogo con controles de cantidad (y horas).
class ListaArticulos extends StatelessWidget {
  const ListaArticulos({
    super.key,
    required this.items,
    required this.lineas,
    required this.alCambiar,
  });

  final List<ItemInventario> items;
  final Map<String, LineaCotizacion> lineas;

  /// inventarioId → nueva línea (null para quitarla).
  final void Function(ItemInventario item, LineaCotizacion? linea) alCambiar;

  static LineaCotizacion nueva(ItemInventario i) => LineaCotizacion(
    inventarioId: i.id,
    nombre: i.nombre,
    precioUnitarioCentavos: i.precioCentavos,
    reglaCobro: i.reglaCobro,
    control: i.control,
    descuentosVolumen: i.descuentosVolumen,
  );

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text('No hay artículos activos en esta categoría. Agrégalos en Catálogo.'),
      );
    }
    return Column(
      children: [
        for (final i in items)
          _Fila(
            item: i,
            linea: lineas[i.id],
            alCambiar: (l) => alCambiar(i, l),
          ),
      ],
    );
  }
}

class _Fila extends StatelessWidget {
  const _Fila({required this.item, required this.linea, required this.alCambiar});
  final ItemInventario item;
  final LineaCotizacion? linea;
  final ValueChanged<LineaCotizacion?> alCambiar;

  Widget _contador(String clave, String etiqueta, int valor, ValueChanged<int> cambiar) =>
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            key: ValueKey('menos-$clave'),
            tooltip: 'Restar $etiqueta',
            onPressed: () => cambiar(valor - 1),
            icon: const Icon(Icons.remove_circle_outline),
          ),
          Text('$valor', key: ValueKey('valor-$clave')),
          IconButton(
            key: ValueKey('mas-$clave'),
            tooltip: 'Sumar $etiqueta',
            onPressed: () => cambiar(valor + 1),
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final l = linea;
    final textos = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.nombre, style: textos.titleSmall),
                      Text(
                        '${Dinero.formatear(item.precioCentavos)} ${_sufijos[item.reglaCobro] ?? ''}'
                        '${item.control == 'stock' ? ' · stock ${item.stockTotal ?? 0}' : ''}',
                        style: textos.bodySmall,
                      ),
                    ],
                  ),
                ),
                if (l == null)
                  IconButton(
                    key: ValueKey('agregar-${item.id}'),
                    tooltip: 'Agregar ${item.nombre}',
                    onPressed: () => alCambiar(ListaArticulos.nueva(item)),
                    icon: const Icon(Icons.add_shopping_cart_outlined),
                  )
                else
                  _contador(item.id, 'cantidad', l.cantidad, (v) => alCambiar(v <= 0 ? null : l.con(cantidad: v))),
              ],
            ),
            if (l != null && l.reglaCobro == 'hora')
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Text('Horas'),
                  _contador('h-${item.id}', 'horas', l.horas, (v) => alCambiar(l.con(horas: v < 1 ? 1 : v))),
                ],
              ),
            if (l != null)
              Text(
                'Subtotal: ${Dinero.formatear(l.subtotalCentavos)}'
                '${l.porcentajeVolumen > 0 ? ' (−${l.porcentajeVolumen.toStringAsFixed(l.porcentajeVolumen % 1 == 0 ? 0 : 1)} % por volumen)' : ''}',
                textAlign: TextAlign.end,
                style: textos.bodySmall,
              ),
          ],
        ),
      ),
    );
  }
}
