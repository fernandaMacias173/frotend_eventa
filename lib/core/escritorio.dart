// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Diseño para computadora de la App Web (DERCAS 5.1, etapa 6): menú lateral
/// y uso del ancho disponible. La app móvil (`lib/main.dart`) no coloca
/// [ModoWeb], así que en el teléfono nada de esto se activa y su vista no
/// cambia. En la web, una ventana angosta sigue viendo el diseño de teléfono.
class Escritorio {
  Escritorio._();

  /// Desde este ancho la web usa menú lateral y columnas.
  static const anchoMinimo = 1024.0;

  /// Ancho máximo del contenido de una sección, para que no se estire de
  /// lado a lado en monitores grandes.
  static const anchoContenido = 1240.0;

  /// Ancho máximo de la Maqueta (lienzo y panel de artículos).
  static const anchoMaqueta = 1400.0;

  /// Ancho de la columna de artículos de la Maqueta en escritorio.
  static const anchoPanelMaqueta = 340.0;

  /// Formulario de un trabajo del Portafolio: foto a la izquierda y campos.
  static const anchoFormularioTrabajo = 1040.0;
  static const anchoFotoTrabajo = 460.0;

  /// Ancho del menú lateral fijo.
  static const anchoMenu = 248.0;

  /// Desde este ancho de contenido, el Inicio y Clientes van en dos columnas.
  static const anchoDosColumnas = 900.0;

  static bool activo(BuildContext context) =>
      ModoWeb.presente(context) && MediaQuery.sizeOf(context).width >= anchoMinimo;
}

/// Marca la App Web; la coloca solo `EventaFlexWeb` (y las pruebas).
class ModoWeb extends InheritedWidget {
  const ModoWeb({super.key, required super.child});

  static bool presente(BuildContext context) => context.getInheritedWidgetOfExactType<ModoWeb>() != null;

  @override
  bool updateShouldNotify(ModoWeb oldWidget) => false;
}

/// Centra el contenido y limita su ancho, solo en escritorio. En el teléfono
/// devuelve [child] sin envolver.
class AnchoLegible extends StatelessWidget {
  const AnchoLegible({super.key, this.maximo = Escritorio.anchoContenido, required this.child});

  final double maximo;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!Escritorio.activo(context)) return child;
    return Align(
      alignment: Alignment.topCenter,
      child: LayoutBuilder(
        builder: (context, c) => SizedBox(
          width: c.maxWidth.clamp(0, maximo).toDouble(),
          height: c.hasBoundedHeight ? c.maxHeight : null,
          child: child,
        ),
      ),
    );
  }
}

/// Reparte [hijos] en dos columnas cuando hay ancho de escritorio (cada hijo
/// conserva su alto natural); si no, los apila como siempre con [espacio].
class ColumnasEscritorio extends StatelessWidget {
  const ColumnasEscritorio({super.key, required this.izquierda, required this.derecha, this.espacio = 16});

  final List<Widget> izquierda;
  final List<Widget> derecha;
  final double espacio;

  static List<Widget> _separar(List<Widget> hijos, double espacio) => [
        for (final (i, h) in hijos.indexed) ...[if (i > 0) SizedBox(height: espacio), h],
      ];

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        if (!Escritorio.activo(context) || c.maxWidth < Escritorio.anchoDosColumnas) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: _separar([...izquierda, ...derecha], espacio),
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: _separar(izquierda, espacio))),
            SizedBox(width: espacio * 1.5),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: _separar(derecha, espacio))),
          ],
        );
      });
}

/// Cuadrícula de tarjetas para escritorio: filas de [columnas] tarjetas del
/// mismo ancho (cada fila toma el alto de su tarjeta más alta).
class CuadriculaEscritorio extends StatelessWidget {
  const CuadriculaEscritorio({super.key, required this.hijos, this.columnas = 2, this.espacio = 12});

  final List<Widget> hijos;
  final int columnas;
  final double espacio;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < hijos.length; i += columnas)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var j = i; j < i + columnas; j++) ...[
                    if (j > i) SizedBox(width: espacio),
                    Expanded(child: j < hijos.length ? hijos[j] : const SizedBox.shrink()),
                  ],
                ],
              ),
            ),
        ],
      );
}
