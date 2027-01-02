import 'imagen_maqueta.dart';

// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/tema/colores.dart';
import '../../../logica/maqueta/adorno_maqueta.dart';
import '../../../logica/maqueta/presupuesto_maqueta.dart';
import '../../catalogo/widgets/icono_categoria.dart';
import '../maqueta_controlador.dart';
import 'dibujos_maqueta.dart';

/// Tamaño en píxeles de un artículo en un lienzo de tamaño [lienzo].
Size tamanoEn(ArticuloMaqueta a, double escala, Size lienzo, {required bool modoRapido}) {
  final ancho = a.anchoBase * lienzo.width * escala;
  return Size(ancho, ancho / a.proporcion(modoRapido: modoRapido));
}

/// Colores del semáforo (DERCAS 19.3): fondo suave del estado, borde del
/// estado y texto siempre Azul noche.
({Color fondo, Color borde}) coloresSemaforo(EstadoPresupuesto e) => switch (e) {
      EstadoPresupuesto.dentro => (fondo: Color.lerp(ColoresEventa.terciario, ColoresEventa.superficie, .72)!, borde: ColoresEventa.terciario),
      EstadoPresupuesto.cerca => (fondo: Color.lerp(ColoresEventa.ambar, ColoresEventa.superficie, .7)!, borde: ColoresEventa.ambar),
      EstadoPresupuesto.excedido => (fondo: Color.lerp(ColoresEventa.coral, ColoresEventa.superficie, .75)!, borde: ColoresEventa.coral),
    };

/// Color de la paleta oficial de cada opción de adorno (19.3; sin Lila fuerte).
Color colorDeAdorno(ColorAdorno c) => switch (c) {
      ColorAdorno.azulNoche => ColoresEventa.primario,
      ColorAdorno.lila => ColoresEventa.secundario,
      ColorAdorno.menta => ColoresEventa.terciario,
      ColorAdorno.ambar => ColoresEventa.ambar,
      ColorAdorno.coral => ColoresEventa.coral,
      ColorAdorno.blanco => ColoresEventa.superficie,
    };

/// Cómo se ve un artículo: recorte → foto del catálogo → dibujo → ícono de
/// su categoría. En el modo rápido, dibujo → ícono.
class VistaArticulo extends StatelessWidget {
  const VistaArticulo(this.articulo, {super.key, required this.modoRapido, this.miniatura = false, this.rubro = ''});
  final ArticuloMaqueta articulo;
  final bool modoRapido;

  /// En la barra de artículos (círculo pequeño) la foto llena el espacio.
  final bool miniatura;
  final String rubro;

  @override
  Widget build(BuildContext context) {
    final a = articulo;
    Widget dibujoOIcono() {
      if (a.dibujo != null) {
        final tonos = a.adorno == null ? null : [for (final c in a.adorno!.colores) colorDeAdorno(c)];
        final dibujo = SizedBox.expand(
          child: CustomPaint(painter: PintorElemento(a.dibujo!, tonos: tonos, conLazo: a.adorno?.conLazo ?? false)),
        );
        return miniatura ? Padding(padding: const EdgeInsets.all(8), child: dibujo) : dibujo;
      }
      return LayoutBuilder(
        builder: (_, l) => Container(
          decoration: BoxDecoration(
            color: miniatura ? null : ColoresEventa.superficie,
            borderRadius: BorderRadius.circular(12),
            border: miniatura ? null : Border.all(color: ColoresEventa.secundario, width: 1.5),
          ),
          alignment: Alignment.center,
          child: Icon(iconoCategoria(a.item.categoria, rubro: rubro),
              size: (l.biggest.shortestSide * .55).clamp(12, 120), color: ColoresEventa.primario),
        ),
      );
    }

    // Un adorno rápido siempre es su dibujo con sus colores (v2.36).
    if (modoRapido || a.esAdorno) return dibujoOIcono();
    if (a.recorte != null) {
      return ImagenMaqueta(
        ruta: a.recorte!.ruta,
        fit: miniatura ? BoxFit.contain : BoxFit.fill,
        error: dibujoOIcono,
      );
    }
    if (a.tieneFoto) {
      final foto = Image.network(a.item.fotoPath, fit: BoxFit.cover, errorBuilder: (_, _, _) => dibujoOIcono());
      return miniatura
          ? SizedBox.expand(child: foto)
          : Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: ColoresEventa.superficie, width: 3),
                boxShadow: [BoxShadow(color: ColoresEventa.primario.withValues(alpha: .25), blurRadius: 6)],
              ),
              child: ClipRRect(borderRadius: BorderRadius.circular(7), child: SizedBox.expand(child: foto)),
            );
    }
    return dibujoOIcono();
  }
}

/// Foto del espacio del cliente o, si no hay, el patio de ejemplo.
class FondoLienzo extends StatelessWidget {
  const FondoLienzo({super.key, this.foto});
  final String? foto;

  @override
  Widget build(BuildContext context) {
    const patio = CustomPaint(painter: PintorPatio(), child: SizedBox.expand());
    if (foto == null) return patio;
    return ImagenMaqueta(ruta: foto!, fit: BoxFit.cover, width: double.infinity, height: double.infinity, error: () => patio);
  }
}
