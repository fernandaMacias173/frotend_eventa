// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/tema/colores.dart';
import '../../../core/tema/colores_contexto.dart';
import '../../../core/tema/tema_rubro.dart';
import '../../../datos/servicios/apariencia_servicio.dart';
import '../../../core/utilidades/dinero.dart';
import '../../../datos/modelos/item_inventario.dart';
import '../../../logica/catalogo.dart';
import 'collage_fotos.dart';
import 'icono_categoria.dart';
import '../../../core/textos_app.dart';
import '../textos_catalogo.dart';
import '../../cotizador/textos_cotizador.dart';

class TarjetaItem extends StatelessWidget {
  const TarjetaItem({
    super.key,
    required this.item,
    required this.alEditar,
    required this.alCambiarActivo,
    required this.alEliminar,
    this.rubro = '',
    this.vitrina = false,
  });

  final ItemInventario item;

  /// Rubro del negocio (ícono de la categoría) y diseño vitrina (v2.18).
  final String rubro;
  final bool vitrina;
  final VoidCallback alEditar;
  final ValueChanged<bool> alCambiarActivo;
  final VoidCallback alEliminar;

  /// Fotos 2 y 3: solo los Combos las muestran (collage, v2.26).
  List<String> get _extras => Catalogo.esCombo(item.categoria) ? item.fotosExtra : const [];

  Widget _acciones(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: context.textos.editarA(item.nombre),
            onPressed: alEditar,
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: context.textos.eliminarA(item.nombre),
            onPressed: alEliminar,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      );

  /// Vitrina: foto grande arriba, nombre, precio y controles debajo.
  Widget _vitrina(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: alEditar,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 4 / 3,
              child: _Foto(item.fotoPath, item.categoria, rubro: rubro, tamano: null, extras: _extras),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 4, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.nombre, style: textos.titleSmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                  Text(item.categoria, style: textos.bodySmall),
                  Text(capacidadArticulo(context.textos, item.control, item.stockTotal), style: textos.bodySmall),
                  Text(item.activo ? context.textos.activo : context.textos.inactivo, style: textos.labelSmall),
                  const SizedBox(height: 6),
                  InsigniaPrecio(item: item),
                ],
              ),
            ),
            Row(
              children: [
                Transform.scale(
                  scale: 0.8,
                  child: Switch(value: item.activo, onChanged: alCambiarActivo),
                ),
                const Spacer(),
                _acciones(context),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (vitrina) return _vitrina(context);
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
                  _Foto(item.fotoPath, item.categoria, rubro: rubro, extras: _extras),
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
                          capacidadArticulo(context.textos, item.control, item.stockTotal),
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
                      Text(item.activo ? context.textos.activo : context.textos.inactivo),
                    ],
                  ),
                  _acciones(context),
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
              '${sufijoPrecio(context.textos, item.reglaCobro)}',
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

class _Foto extends ConsumerWidget {
  const _Foto(this.url, this.categoria, {this.rubro = '', this.tamano = 64, this.extras = const []});
  final String url;
  final List<String> extras;
  final String rubro;

  /// Lado del cuadro; null = ocupa el espacio del padre (vitrina).
  final double? tamano;

  /// Sin foto se muestra el ícono temático de la categoría (v2.18).
  final String categoria;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final icono = Icon(iconoCategoria(categoria, rubro: rubro), color: context.colorTexto, size: tamano == null ? 44 : 24);
    return Container(
      width: tamano,
      height: tamano,
      decoration: BoxDecoration(
        // Sin foto: degradado suave del acento del rubro (19.7).
        gradient: TemaRubro.de(ref.watch(proveedorApariencia).estiloPara(rubro), rubro)
            .marcoSinFoto(base: context.colorSuave),
        borderRadius: tamano == null ? null : BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: url.startsWith('https://') && extras.isNotEmpty
          ? CollageFotos(urls: [url, ...extras], alFallar: icono)
          : url.startsWith('https://')
          ? Image.network(
              url,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => icono,
            )
          : icono,
    );
  }
}
