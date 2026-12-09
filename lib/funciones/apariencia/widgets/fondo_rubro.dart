// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/tema/colores_contexto.dart';
import '../../../core/tema/tema_rubro.dart';
import '../../../datos/repositorios/perfil_repositorio.dart';
import '../../../datos/servicios/apariencia_servicio.dart';

/// Tema del rubro activo: el estilo de Apariencia (o el sugerido por el
/// rubro) y los íconos del rubro del perfil, en vivo.
TemaRubro temaRubroActual(WidgetRef ref) {
  final rubro = ref.watch(proveedorRubroNegocio).value ?? '';
  return TemaRubro.de(ref.watch(proveedorApariencia).estiloPara(rubro), rubro);
}

/// Fondo con tinte pastel y marca de agua del rubro (19.7). Decorativo:
/// no recibe toques ni lo lee el lector de pantalla.
class FondoRubro extends ConsumerWidget {
  const FondoRubro({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = temaRubroActual(ref);
    final oscuro = context.modoOscuro;
    final fondo = tema.fondo(base: Theme.of(context).scaffoldBackgroundColor, oscuro: oscuro);
    final marca = tema.marca(oscuro: oscuro);
    return Stack(
      key: ValueKey('fondo-rubro-${tema.estilo.name}'),
      children: [
        Positioned.fill(
          child: AnimatedContainer(duration: const Duration(milliseconds: 300), color: fondo),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: RepaintBoundary(
                child: Stack(clipBehavior: Clip.hardEdge, children: [
                  Positioned(
                    top: -24,
                    right: -32,
                    child: Transform.rotate(
                      angle: -0.25,
                      child: Icon(tema.icono, key: const ValueKey('marca-rubro'), size: 200, color: marca),
                    ),
                  ),
                  Positioned(
                    bottom: 96,
                    left: -28,
                    child: Transform.rotate(angle: 0.2, child: Icon(tema.iconoSecundario, size: 132, color: marca)),
                  ),
                  // Aro fino geométrico, aún más tenue.
                  Positioned(
                    top: 220,
                    right: 40,
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: marca, width: 2)),
                    ),
                  ),
                ]),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}
