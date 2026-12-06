// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/tema/colores.dart';
import '../../../core/tema/colores_contexto.dart';
import '../../../core/utilidades/dinero.dart';
import '../../../datos/modelos/item_inventario.dart';
import '../../../logica/cotizacion.dart';
import '../../../logica/modalidad_cobro.dart';
import '../../../logica/perfil_rubro.dart';
import '../../catalogo/widgets/icono_categoria.dart';
import 'vista_previa_articulo.dart';

/// Artículos activos del catálogo con controles de cantidad y, si se cobran
/// por día u hora, de duración (DERCAS v2.9). Desde v2.18 son tarjetas
/// visuales: foto o ilustración (al tocarla, vista previa), insignia de
/// stock libre del día y botón circular + animado. Los rubros "vitrina"
/// (repostería, catering) muestran la foto en grande.
class ListaArticulos extends StatelessWidget {
  const ListaArticulos({
    super.key,
    required this.items,
    required this.lineas,
    required this.alCambiar,
    this.rubro = '',
    this.libres,
  });

  final List<ItemInventario> items;
  final Map<String, LineaCotizacion> lineas;

  /// inventarioId → nueva línea (null para quitarla).
  final void Function(ItemInventario item, LineaCotizacion? linea) alCambiar;

  final String rubro;

  /// inventarioId → unidades libres ese día (solo ítems `stock`); null si
  /// no hay fecha elegida o el rubro no muestra stock.
  final Map<String, int>? libres;

  static LineaCotizacion nueva(ItemInventario i) => LineaCotizacion(
    inventarioId: i.id,
    nombre: i.nombre,
    precioUnitarioCentavos: i.precioCentavos,
    reglaCobro: i.reglaCobro,
    control: i.control,
    descuentosVolumen: i.descuentosVolumen,
  );

  void _previa(BuildContext context, ItemInventario i) => mostrarVistaPrevia(
    context,
    item: i,
    // Galería: el artículo y los demás de su categoría.
    vecinos: items.where((o) => o.categoria == i.categoria).toList(),
    rubro: rubro,
  );

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text('No hay artículos activos en esta categoría. Agrégalos en Catálogo.'),
      );
    }
    Widget tarjeta(ItemInventario i, {required bool vitrina}) => _Tarjeta(
      item: i,
      linea: lineas[i.id],
      rubro: rubro,
      libres: libres?[i.id],
      vitrina: vitrina,
      alCambiar: (l) => alCambiar(i, l),
      alVer: () => _previa(context, i),
    );
    if (!PerfilRubro.esVitrina(rubro)) {
      return Column(children: [for (final i in items) tarjeta(i, vitrina: false)]);
    }
    // Vitrina: dos columnas de tarjetas con foto grande.
    return LayoutBuilder(
      builder: (context, c) {
        final ancho = (c.maxWidth - 8) / 2;
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [for (final i in items) SizedBox(width: ancho, child: tarjeta(i, vitrina: true))],
        );
      },
    );
  }
}

/// Foto del artículo o, sin foto, el ícono de su categoría.
class FotoArticulo extends StatelessWidget {
  const FotoArticulo({super.key, required this.item, this.tamanoIcono = 28, this.rubro = ''});
  final ItemInventario item;
  final String rubro;
  final double tamanoIcono;

  @override
  Widget build(BuildContext context) {
    final icono = Center(
      child: Icon(iconoCategoria(item.categoria, rubro: rubro), size: tamanoIcono, color: context.colorTexto),
    );
    return ColoredBox(
      color: context.colorSuave,
      child: item.fotoPath.startsWith('https://')
          ? Image.network(item.fotoPath, fit: BoxFit.cover, errorBuilder: (_, _, _) => icono)
          : icono,
    );
  }
}

class _Tarjeta extends StatelessWidget {
  const _Tarjeta({
    required this.item,
    required this.linea,
    required this.rubro,
    required this.libres,
    required this.vitrina,
    required this.alCambiar,
    required this.alVer,
  });
  final ItemInventario item;
  final LineaCotizacion? linea;
  final String rubro;
  final int? libres;
  final bool vitrina;
  final ValueChanged<LineaCotizacion?> alCambiar;
  final VoidCallback alVer;

  Widget _contador(String clave, String etiqueta, int valor, ValueChanged<int> cambiar) => Row(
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

  /// Botón circular + o contador de cantidad, con transición de escala.
  Widget _accion() {
    final l = linea;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      transitionBuilder: (hijo, a) => ScaleTransition(scale: a, child: hijo),
      child: l == null
          ? _BotonMas(
              key: ValueKey('agregar-${item.id}'),
              tooltip: 'Agregar ${item.nombre}',
              alTocar: () => alCambiar(ListaArticulos.nueva(item)),
            )
          : KeyedSubtree(
              key: ValueKey('contador-${item.id}'),
              child: _contador(item.id, 'cantidad', l.cantidad, (v) => alCambiar(v <= 0 ? null : l.con(cantidad: v))),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = linea;
    final textos = Theme.of(context).textTheme;
    final precio = Text(
      '${Dinero.formatear(item.precioCentavos)}${ModalidadCobro.sufijo(item.reglaCobro)}',
      style: textos.bodySmall,
    );
    final nombre = Text(
      item.nombre,
      style: textos.titleSmall,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
    final insignia = libres == null ? null : _InsigniaStock(key: ValueKey('stock-${item.id}'), libres: libres!);
    final foto = Semantics(
      button: true,
      label: 'Ver ${item.nombre}',
      excludeSemantics: true,
      child: InkWell(
        key: ValueKey('ver-${item.id}'),
        onTap: alVer,
        child: Hero(
          tag: 'articulo-${item.id}',
          child: FotoArticulo(item: item, tamanoIcono: vitrina ? 40 : 28, rubro: rubro),
        ),
      ),
    );
    final extras = <Widget>[
      // Por evento/unidad no muestra duración: se cotiza solo con cantidad.
      if (l != null && l.usaDuracion) _Duracion(linea: l, contador: _contador, alCambiar: alCambiar),
      if (l != null)
        Text(
          'Subtotal: ${Dinero.formatear(l.subtotalCentavos)}'
          '${l.porcentajeVolumen > 0 ? ' (−${l.porcentajeVolumen.toStringAsFixed(l.porcentajeVolumen % 1 == 0 ? 0 : 1)} % por volumen)' : ''}',
          textAlign: TextAlign.end,
          style: textos.bodySmall,
        ),
    ];
    if (vitrina) {
      return Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(aspectRatio: 4 / 3, child: foto),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 4, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  nombre,
                  Row(
                    children: [
                      Expanded(child: precio),
                      _accion(),
                    ],
                  ),
                  ?insignia,
                  ...extras,
                ],
              ),
            ),
          ],
        ),
      );
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 4, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(width: 56, height: 56, child: foto),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      nombre,
                      precio,
                      if (insignia != null) ...[const SizedBox(height: 4), insignia],
                    ],
                  ),
                ),
                _accion(),
              ],
            ),
            ...extras,
          ],
        ),
      ),
    );
  }
}

class _Duracion extends StatelessWidget {
  const _Duracion({required this.linea, required this.contador, required this.alCambiar});
  final LineaCotizacion linea;
  final Widget Function(String, String, int, ValueChanged<int>) contador;
  final ValueChanged<LineaCotizacion?> alCambiar;

  @override
  Widget build(BuildContext context) {
    final l = linea;
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(top: 4),
        padding: const EdgeInsets.only(left: 12),
        decoration: BoxDecoration(
          color: context.colorSuave,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              l.reglaCobro == 'dia' ? Icons.date_range_outlined : Icons.schedule,
              size: 18,
              color: context.colorTexto,
            ),
            const SizedBox(width: 6),
            Text(l.reglaCobro == 'dia' ? 'Días' : 'Horas'),
            contador(
              'd-${l.inventarioId}',
              l.reglaCobro == 'dia' ? 'días' : 'horas',
              l.duracion,
              (v) => alCambiar(l.con(duracion: v < 1 ? 1 : v)),
            ),
          ],
        ),
      ),
    );
  }
}

/// "12 libres" en Menta, "Últimas 2" en Ámbar o "Sin stock" en Coral, con
/// texto Azul noche e ícono (no solo color, DERCAS 19.3).
class _InsigniaStock extends StatelessWidget {
  const _InsigniaStock({super.key, required this.libres});
  final int libres;

  @override
  Widget build(BuildContext context) {
    final (color, icono, texto) = switch (libres) {
      0 => (ColoresEventa.coral, Icons.block, 'Sin stock ese día'),
      <= 3 => (ColoresEventa.ambar, Icons.warning_amber_rounded, 'Últimas $libres ese día'),
      _ => (ColoresEventa.terciario, Icons.check_circle_outline, '$libres libres ese día'),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, size: 14, color: ColoresEventa.primario),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              texto,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: ColoresEventa.primario, fontSize: 11, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

/// Botón circular Azul noche con "+" blanco que se encoge al tocarlo.
class _BotonMas extends StatefulWidget {
  const _BotonMas({super.key, required this.tooltip, required this.alTocar});
  final String tooltip;
  final VoidCallback alTocar;

  @override
  State<_BotonMas> createState() => _BotonMasState();
}

class _BotonMasState extends State<_BotonMas> {
  bool _presionado = false;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: widget.tooltip,
    child: Semantics(
      button: true,
      label: widget.tooltip,
      excludeSemantics: true,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _presionado = true),
        onTapCancel: () => setState(() => _presionado = false),
        onTapUp: (_) => setState(() => _presionado = false),
        onTap: widget.alTocar,
        child: AnimatedScale(
          scale: _presionado ? 0.85 : 1,
          duration: const Duration(milliseconds: 120),
          child: Container(
            // Área táctil de 48 dp con un círculo visible de 40 dp.
            width: 48,
            height: 48,
            alignment: Alignment.center,
            child: Container(
              width: 40,
              height: 40,
              // Azul noche con + blanco; en modo oscuro (tarjeta Azul noche),
              // Lila suave con + Azul noche para que se distinga.
              decoration: BoxDecoration(
                color: context.modoOscuro ? ColoresEventa.secundario : ColoresEventa.primario,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.add,
                color: context.modoOscuro ? ColoresEventa.primario : ColoresEventa.superficie,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
