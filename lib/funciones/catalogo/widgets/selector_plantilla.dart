// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/tema/colores.dart';
import '../../../core/tema/colores_contexto.dart';
import '../../../logica/catalogo_pdf.dart';
import '../../../core/textos_app.dart';
import '../textos_catalogo.dart';

/// Cuatro tarjetas para elegir la plantilla cerrada del catálogo PDF. Cada
/// una muestra una miniatura de su portada (Coral y Ámbar aparecen solo como
/// muestra de la plantilla Festiva, DERCAS 19.3 v2.13).
class SelectorPlantilla extends StatelessWidget {
  const SelectorPlantilla({super.key, required this.seleccionada, required this.alElegir});

  final PlantillaCatalogo seleccionada;
  final ValueChanged<PlantillaCatalogo> alElegir;

  @override
  Widget build(BuildContext context) => Column(children: [
        for (final p in PlantillaCatalogo.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _Opcion(plantilla: p, activa: p == seleccionada, alTocar: () => alElegir(p)),
          ),
      ]);
}

class _Opcion extends StatelessWidget {
  const _Opcion({required this.plantilla, required this.activa, required this.alTocar});

  final PlantillaCatalogo plantilla;
  final bool activa;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return Semantics(
      selected: activa,
      button: true,
      child: Material(
        color: context.colorTarjeta,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: activa ? context.colorTexto : context.colorBorde, width: activa ? 2 : 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: ValueKey('plantilla-${plantilla.name}'),
          onTap: alTocar,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              _Miniatura(plantilla),
              const SizedBox(width: 16),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(nombrePlantillaCatalogo(context.textos, plantilla), style: textos.titleMedium),
                  const SizedBox(height: 4),
                  Text(detallePlantillaCatalogo(context.textos, plantilla), style: textos.bodyMedium),
                ]),
              ),
              Icon(activa ? Icons.check_circle : Icons.circle_outlined, color: context.colorTexto),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Portada en miniatura (proporción A4).
class _Miniatura extends StatelessWidget {
  const _Miniatura(this.plantilla);
  final PlantillaCatalogo plantilla;

  static Widget _circulo(double tam, Color color, {Color? borde}) => Container(
        width: tam,
        height: tam,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: borde == null ? null : Border.all(color: borde, width: 1.5),
        ),
      );

  static Widget _linea(double ancho, Color color) => Container(width: ancho, height: 3, color: color);

  @override
  Widget build(BuildContext context) {
    final contenido = switch (plantilla) {
      PlantillaCatalogo.editorialMenta => Column(children: [
          Container(
            height: 34,
            color: ColoresEventa.terciario,
            alignment: Alignment.center,
            child: _circulo(16, ColoresEventa.superficie),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 7),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _linea(30, ColoresEventa.primario),
              const SizedBox(height: 4),
              _linea(14, ColoresEventa.terciario),
            ]),
          ),
        ]),
      PlantillaCatalogo.galaNocturna => Container(
          margin: const EdgeInsets.all(4),
          decoration: BoxDecoration(border: Border.all(color: ColoresEventa.secundario, width: 0.8)),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            _circulo(16, ColoresEventa.superficie),
            const SizedBox(height: 8),
            _linea(28, ColoresEventa.superficie),
          ]),
        ),
      PlantillaCatalogo.festivaCoral => Stack(clipBehavior: Clip.hardEdge, children: [
          Positioned(right: -12, top: -12, child: _circulo(34, ColoresEventa.coral)),
          Positioned(left: -10, bottom: -10, child: _circulo(26, ColoresEventa.ambar)),
          Positioned(
            left: 7,
            top: 22,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _circulo(14, ColoresEventa.superficie, borde: ColoresEventa.coral),
              const SizedBox(height: 6),
              _linea(30, ColoresEventa.primario),
            ]),
          ),
        ]),
      PlantillaCatalogo.temporadaFestividades => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            height: 36,
            color: ColoresEventa.primario,
            padding: const EdgeInsets.only(left: 6, top: 6),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _circulo(12, ColoresEventa.superficie, borde: ColoresEventa.secundario),
              const Spacer(),
              const Icon(Icons.ac_unit, size: 12, color: ColoresEventa.secundario),
              const SizedBox(width: 2),
              const Icon(Icons.favorite, size: 8, color: ColoresEventa.terciario),
              const SizedBox(width: 4),
            ]),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 7),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _linea(26, ColoresEventa.primario),
              const SizedBox(height: 4),
              _linea(14, ColoresEventa.secundario),
            ]),
          ),
        ]),
    };
    return ExcludeSemantics(
      child: Container(
        width: 56,
        height: 78,
        clipBehavior: Clip.hardEdge,
        decoration: BoxDecoration(
          color: plantilla == PlantillaCatalogo.galaNocturna ? ColoresEventa.primario : ColoresEventa.fondo,
          borderRadius: BorderRadius.circular(4),
        ),
        child: contenido,
      ),
    );
  }
}
