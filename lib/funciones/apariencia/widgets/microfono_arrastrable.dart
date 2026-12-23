// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/textos_app.dart';
import '../../../datos/servicios/apariencia_servicio.dart';
import '../../../logica/apariencia.dart';
import 'escena_viva.dart';

/// Botón flotante del asistente (DERCAS 19.6) que se puede arrastrar. Al
/// soltarlo se acopla al borde más cercano y la posición queda guardada.
/// Va dentro de un Stack que ocupa el área de contenido.
class MicrofonoArrastrable extends ConsumerStatefulWidget {
  const MicrofonoArrastrable({super.key, required this.alAbrir});

  final VoidCallback alAbrir;

  @override
  ConsumerState<MicrofonoArrastrable> createState() => _MicrofonoArrastrableState();
}

class _MicrofonoArrastrableState extends ConsumerState<MicrofonoArrastrable> {
  static const _tamano = PosicionMicrofono.tamano;
  static const _margen = PosicionMicrofono.margen;
  Offset? _libre; // posición mientras se arrastra

  @override
  Widget build(BuildContext context) {
    final a = ref.watch(proveedorApariencia);
    final mover = hayMovimiento(context, ref);
    return LayoutBuilder(builder: (context, c) {
      // Deja un margen sobre la barra inferior cuando está abajo del todo.
      final alto = (c.maxHeight - _tamano - _margen).clamp(0.0, double.infinity);
      final izquierda = _libre?.dx ?? (a.micDerecha ? c.maxWidth - _tamano - _margen : _margen);
      final arriba = _libre?.dy ?? a.micAltura * alto;
      return Stack(children: [
        AnimatedPositioned(
          duration: Duration(milliseconds: _libre != null || !mover ? 0 : 380),
          curve: Curves.easeOutBack,
          left: izquierda,
          top: arriba,
          child: GestureDetector(
            onPanStart: (_) => setState(() => _libre = Offset(izquierda, arriba)),
            onPanUpdate: (d) => setState(() {
              final o = _libre! + d.delta;
              _libre = Offset(o.dx.clamp(0, c.maxWidth - _tamano), o.dy.clamp(0, alto));
            }),
            onPanEnd: (_) {
              final o = _libre!;
              setState(() => _libre = null);
              ref.read(proveedorApariencia.notifier).moverMicrofono(
                    derecha: PosicionMicrofono.acoplarDerecha(o.dx, c.maxWidth, _tamano),
                    altura: alto == 0 ? a.micAltura : o.dy / alto,
                  );
            },
            child: Semantics(
              hint: context.textos.microfonoAyuda,
              child: FloatingActionButton(
                key: const ValueKey('abrir-asistente'),
                heroTag: 'asistente',
                tooltip: context.textos.microfonoTooltip,
                onPressed: widget.alAbrir,
                child: const Icon(Icons.mic_none),
              ),
            ),
          ),
        ),
      ]);
    });
  }
}
