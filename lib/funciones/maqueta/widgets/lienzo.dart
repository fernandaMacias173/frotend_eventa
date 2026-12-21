// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/escritorio.dart';
import '../../../core/tema/colores.dart';
import '../../../core/utilidades/dinero.dart';
import '../maqueta_controlador.dart';
import 'elemento_transformable.dart';
import 'medidor_presupuesto.dart';
import 'vista_articulo.dart';

/// Lienzo de la maqueta. Solo el fondo y los elementos quedan dentro del
/// RepaintBoundary [claveCaptura]: la imagen exportada no lleva el medidor
/// ni los botones.
class Lienzo extends StatefulWidget {
  const Lienzo({
    super.key,
    required this.controlador,
    required this.claveCaptura,
    required this.alSubirFoto,
    required this.alEditarPresupuesto,
    required this.alDuplicar,
  });

  final MaquetaControlador controlador;
  final GlobalKey claveCaptura;
  final VoidCallback alSubirFoto;
  final VoidCallback alEditarPresupuesto;

  /// Duplicar la selección (la pantalla avisa si está agotado).
  final VoidCallback alDuplicar;

  @override
  State<Lienzo> createState() => _LienzoState();
}

/// Ayuda del lienzo vacío. En la App Web se explica con el mouse (las
/// manijas giran y cambian el tamaño); en el teléfono, con los dedos.
String textoAyudaLienzo(BuildContext context) {
  if (!ModoWeb.presente(context)) {
    return 'Toca un artículo de abajo para colocarlo. Arrástralo con un dedo; con dos dedos cambias su tamaño y lo giras.';
  }
  final donde = Escritorio.activo(context) ? 'de la derecha' : 'de abajo';
  return 'Haz clic en un artículo $donde para colocarlo y arrástralo con el mouse. '
      'Al seleccionarlo, usa las manijas para girarlo o cambiar su tamaño.';
}

class _LienzoState extends State<Lienzo> {
  final _area = GlobalKey();

  Offset _aLocal(Offset global) {
    final caja = _area.currentContext?.findRenderObject() as RenderBox?;
    return caja?.globalToLocal(global) ?? global;
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controlador;
    final sel = c.elementoSeleccionado;
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: LayoutBuilder(builder: (context, limites) {
        final tam = limites.biggest;
        return Stack(
          key: _area,
          children: [
            RepaintBoundary(
              key: widget.claveCaptura,
              child: SizedBox.fromSize(
                size: tam,
                child: Stack(
                  clipBehavior: Clip.hardEdge,
                  children: [
                    Positioned.fill(
                      child: GestureDetector(
                        key: const ValueKey('fondo-lienzo'),
                        behavior: HitTestBehavior.opaque,
                        onTap: () => c.seleccionar(null),
                        child: FondoLienzo(foto: c.fotoFondo),
                      ),
                    ),
                    for (final e in c.elementos)
                      ElementoTransformable(
                        key: ValueKey(e.uid),
                        elemento: e,
                        lienzo: tam,
                        seleccionado: e.uid == c.seleccionado,
                        modoRapido: c.modoRapido,
                        aLocal: _aLocal,
                        alSeleccionar: () => c.seleccionar(e.uid),
                        alTransformar: ({centro, escala, rotacion}) =>
                            c.transformar(e.uid, centro: centro, escala: escala, rotacion: rotacion),
                      ),
                  ],
                ),
              ),
            ),
            if (c.elementos.isEmpty)
              Positioned(
                left: 24,
                right: 24,
                bottom: 20,
                child: IgnorePointer(child: _Pista(textoAyudaLienzo(context))),
              ),
            Positioned(
              right: 10,
              top: 10,
              child: MedidorPresupuesto(resumen: c.resumen, alTocar: widget.alEditarPresupuesto),
            ),
            // El chip va encima del medidor: con letra grande se pueden tocar.
            Positioned(
              left: 12,
              top: 12,
              child: _Chip(
                key: const ValueKey('subir-foto'),
                icono: Icons.photo_camera_outlined,
                texto: c.fotoFondo == null ? 'Subir Foto' : 'Cambiar Foto',
                alTocar: widget.alSubirFoto,
              ),
            ),
            if (sel != null)
              Positioned(
                left: 12,
                right: 12,
                bottom: 12,
                child: Row(children: [
                  Flexible(
                    child: _Chip(
                      icono: Icons.sell_outlined,
                      texto: '${sel.articulo.nombre} ${Dinero.formatear(sel.articulo.precioCentavos)}',
                      alTocar: null,
                    ),
                  ),
                  const Spacer(),
                  _BotonRedondo(
                    key: const ValueKey('duplicar'),
                    icono: Icons.copy_rounded,
                    etiqueta: 'Duplicar',
                    alTocar: widget.alDuplicar,
                  ),
                  const SizedBox(width: 8),
                  _BotonRedondo(
                    key: const ValueKey('eliminar'),
                    icono: Icons.delete_outline,
                    etiqueta: 'Eliminar',
                    alTocar: c.eliminarSeleccionado,
                    peligro: true,
                  ),
                ]),
              ),
          ],
        );
      }),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({super.key, required this.icono, required this.texto, required this.alTocar});
  final IconData icono;
  final String texto;
  final VoidCallback? alTocar;

  @override
  Widget build(BuildContext context) {
    const color = ColoresEventa.primario;
    return Material(
      color: ColoresEventa.superficie.withValues(alpha: 0.95),
      borderRadius: BorderRadius.circular(10),
      elevation: 2,
      shadowColor: ColoresEventa.primario.withValues(alpha: .2),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: alTocar,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icono, size: 16, color: color),
            const SizedBox(width: 6),
            Flexible(
              child: Text(texto,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: color)),
            ),
          ]),
        ),
      ),
    );
  }
}

class _BotonRedondo extends StatelessWidget {
  const _BotonRedondo({super.key, required this.icono, required this.etiqueta, required this.alTocar, this.peligro = false});
  final IconData icono;
  final String etiqueta;
  final VoidCallback alTocar;
  final bool peligro;

  @override
  Widget build(BuildContext context) => Tooltip(
        message: etiqueta,
        child: Material(
          color: peligro ? Color.lerp(ColoresEventa.coral, ColoresEventa.superficie, .72) : ColoresEventa.superficie,
          shape: const CircleBorder(),
          elevation: 2,
          shadowColor: ColoresEventa.primario.withValues(alpha: .2),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: alTocar,
            child: SizedBox(
              width: 40,
              height: 40,
              child: Icon(icono, size: 20, color: ColoresEventa.primario, semanticLabel: etiqueta),
            ),
          ),
        ),
      );
}

class _Pista extends StatelessWidget {
  const _Pista(this.texto);
  final String texto;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: ColoresEventa.superficie.withValues(alpha: 0.92), borderRadius: BorderRadius.circular(12)),
        child: Text(texto, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12.5, color: ColoresEventa.primario, height: 1.4)),
      );
}
