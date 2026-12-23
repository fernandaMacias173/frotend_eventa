// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/textos_app.dart';
import '../../../core/tema/colores.dart';
import '../../../core/tema/colores_contexto.dart';
import '../../../core/utilidades/dinero.dart';
import '../../../logica/maqueta/plantilla_maqueta.dart';
import '../maqueta_controlador.dart';
import 'vista_articulo.dart';

/// "Mis plantillas": composiciones guardadas en este teléfono (12.7).
class VistaPlantillas extends StatelessWidget {
  const VistaPlantillas({super.key, required this.controlador, required this.alUsar, required this.alQuitar});
  final MaquetaControlador controlador;
  final ValueChanged<PlantillaMaqueta> alUsar;
  final ValueChanged<PlantillaMaqueta> alQuitar;

  @override
  Widget build(BuildContext context) {
    final c = controlador;
    if (c.plantillas.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Text(
            context.textos.maquetaSinPlantillas,
            key: const ValueKey('maqueta-sin-plantillas'),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13.5, color: context.colorTexto.withValues(alpha: .75), height: 1.45),
          ),
        ),
      );
    }
    return ListView(
      key: const ValueKey('maqueta-plantillas'),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      children: [
        for (final p in c.plantillas) _Tarjeta(p, controlador: c, alUsar: alUsar, alQuitar: alQuitar),
      ],
    );
  }
}

class _Tarjeta extends StatelessWidget {
  const _Tarjeta(this.plantilla, {required this.controlador, required this.alUsar, required this.alQuitar});
  final PlantillaMaqueta plantilla;
  final MaquetaControlador controlador;
  final ValueChanged<PlantillaMaqueta> alUsar;
  final ValueChanged<PlantillaMaqueta> alQuitar;

  @override
  Widget build(BuildContext context) {
    final p = plantilla;
    final materiales = controlador.materialesDe(p);
    final faltan = p.colocaciones.where((c) => controlador.buscar(c.inventarioId) == null).length;
    return Card(
      key: ValueKey('maqueta-plantilla-${p.nombre}'),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(width: 110, height: 82, child: _Miniatura(p, controlador: controlador)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p.nombre, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: context.colorTexto)),
              const SizedBox(height: 2),
              Text(context.textos.maquetaTotalPlantilla(Dinero.formatear(materiales + p.envioCentavos)),
                  key: ValueKey('maqueta-total-plantilla-${p.nombre}'),
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: context.colorTexto)),
              Text(
                '${context.textos.maquetaDesglosePlantilla(Dinero.formatear(materiales), Dinero.formatear(p.envioCentavos))}'
                '${faltan > 0 ? context.textos.maquetaFaltan('$faltan') : ''}',
                style: TextStyle(fontSize: 11.5, color: context.colorTexto.withValues(alpha: .7), height: 1.35),
              ),
              const SizedBox(height: 6),
              Row(children: [
                Expanded(
                  child: FilledButton(
                    key: ValueKey('maqueta-usar-${p.nombre}'),
                    onPressed: () => alUsar(p),
                    child: FittedBox(fit: BoxFit.scaleDown, child: Text(context.textos.maquetaUsarPlantilla)),
                  ),
                ),
                IconButton(
                  key: ValueKey('maqueta-quitar-plantilla-${p.nombre}'),
                  tooltip: context.textos.maquetaBorrarPlantilla,
                  onPressed: () => alQuitar(p),
                  icon: const Icon(Icons.delete_outline),
                ),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// Vista previa a escala: patio de ejemplo y artículos en su lugar.
class _Miniatura extends StatelessWidget {
  const _Miniatura(this.plantilla, {required this.controlador});
  final PlantillaMaqueta plantilla;
  final MaquetaControlador controlador;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, l) {
        final tam = l.biggest;
        return Stack(children: [
          const FondoLienzo(),
          for (final col in plantilla.colocaciones)
            if (controlador.buscar(col.inventarioId) case final a?)
              Builder(builder: (_) {
                final t = tamanoEn(a, col.escala, tam, modoRapido: true);
                return Positioned(
                  left: col.x * tam.width - t.width / 2,
                  top: col.y * tam.height - t.height / 2,
                  width: t.width,
                  height: t.height,
                  child: Transform.rotate(angle: col.rotacion, child: VistaArticulo(a, modoRapido: true)),
                );
              }),
          Positioned.fill(child: IgnorePointer(child: DecoratedBox(decoration: BoxDecoration(border: Border.all(color: ColoresEventa.secundario))))),
        ]);
      });
}
