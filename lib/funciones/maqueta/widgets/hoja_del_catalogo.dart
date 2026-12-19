import 'dart:io';

// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/tema/colores.dart';
import '../../../core/tema/colores_contexto.dart';
import '../../../core/utilidades/dinero.dart';
import '../maqueta_controlador.dart';
import 'vista_articulo.dart';

/// Qué eligió el dueño en "Del Catálogo".
class EleccionArticulo {
  const EleccionArticulo(this.articulo, {this.recortar = false});
  final ArticuloMaqueta articulo;

  /// true: quiere recortar la foto del catálogo en vez de colocarlo.
  final bool recortar;
}

Future<T?> _hoja<T>(BuildContext context, {required String titulo, required String vacio, required List<Widget> celdas, String? subtitulo}) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.75),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
              child: Text(titulo, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: context.colorTexto)),
            ),
            if (subtitulo != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Text(subtitulo, style: TextStyle(fontSize: 12.5, color: context.colorTexto.withValues(alpha: .7))),
              ),
            const SizedBox(height: 6),
            if (celdas.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                child: Text(vacio,
                    key: const ValueKey('maqueta-catalogo-vacio'),
                    style: TextStyle(fontSize: 13, color: context.colorTexto.withValues(alpha: .7), height: 1.4)),
              )
            else
              Flexible(
                child: GridView.count(
                  key: const ValueKey('maqueta-grilla-catalogo'),
                  shrinkWrap: true,
                  crossAxisCount: 3,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.72,
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: celdas,
                ),
              ),
          ]),
        ),
      ),
    );

/// "Del Catálogo": artículos reales con su recorte o foto. Tocar coloca;
/// las tijeras recortan su foto del catálogo. Con [soloElegir] (foto nueva de
/// galería o cámara) solo se elige a qué artículo pertenece.
Future<EleccionArticulo?> elegirDelCatalogo(
  BuildContext context,
  MaquetaControlador c, {
  required String rubro,
  bool soloElegir = false,
}) =>
    _hoja<EleccionArticulo>(
      context,
      titulo: soloElegir ? '¿De qué artículo es esta foto?' : 'Del Catálogo',
      subtitulo: soloElegir
          ? 'El recorte se guarda en este teléfono para ese artículo.'
          : 'Tus artículos y fotos ya subidas. Con las tijeras recortas la foto del catálogo.',
      vacio: 'Todavía no tienes artículos activos. Créalos en la pestaña Catálogo.',
      celdas: [
        for (final a in c.articulos)
          Builder(builder: (context) {
            final disponible = c.disponible(a);
            final agotado = disponible == 0 && !soloElegir;
            return Stack(children: [
              Positioned.fill(
                child: InkWell(
                  key: ValueKey('maqueta-del-catalogo-${a.id}'),
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => Navigator.pop(context, EleccionArticulo(a)),
                  child: Opacity(
                    opacity: agotado ? 0.5 : 1,
                    child: Column(children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: ColoresEventa.fondo,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: agotado ? ColoresEventa.coral : ColoresEventa.secundario),
                          ),
                          padding: const EdgeInsets.all(6),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: VistaArticulo(a, modoRapido: false, miniatura: true, rubro: rubro),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(a.item.nombre,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: context.colorTexto)),
                      Text(
                        agotado
                            ? 'Agotado'
                            : '${Dinero.formatear(a.item.precioCentavos)}${disponible == null ? '' : ' · Disp: $disponible'}',
                        maxLines: 1,
                        style: TextStyle(fontSize: 10.5, color: context.colorTexto.withValues(alpha: .7)),
                      ),
                    ]),
                  ),
                ),
              ),
              if (!soloElegir && a.tieneFoto)
                Positioned(
                  top: 2,
                  right: 2,
                  child: IconButton.filledTonal(
                    key: ValueKey('maqueta-recortar-${a.id}'),
                    tooltip: 'Recortar la foto del catálogo',
                    visualDensity: VisualDensity.compact,
                    iconSize: 16,
                    onPressed: () => Navigator.pop(context, EleccionArticulo(a, recortar: true)),
                    icon: const Icon(Icons.content_cut),
                  ),
                ),
            ]);
          }),
      ],
    );

/// Fotos de espacios ya usadas como fondo, guardadas en el teléfono.
Future<String?> elegirFondoGuardado(BuildContext context, List<String> fondos) => _hoja<String>(
      context,
      titulo: 'Fotos de espacios guardadas',
      vacio: 'Todavía no hay fotos de espacios. Las que subas desde la galería o la cámara se guardan aquí, solo en este teléfono.',
      celdas: [
        for (final (i, ruta) in fondos.indexed)
          Builder(
            builder: (context) => InkWell(
              key: ValueKey('maqueta-fondo-guardado-$i'),
              borderRadius: BorderRadius.circular(14),
              onTap: () => Navigator.pop(context, ruta),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.file(File(ruta), fit: BoxFit.cover, cacheWidth: 300),
              ),
            ),
          ),
      ],
    );
