// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constantes/guias_secciones.dart';
import '../../../core/tema/colores_contexto.dart';
import '../../../core/tema/medidas.dart';
import '../../../core/tema/paleta_rubro.dart';
import '../../../datos/servicios/apariencia_servicio.dart';
import '../../../logica/apariencia.dart';
import 'escena_viva.dart';

/// Sol/Luna: cambia entre claro y oscuro con un giro suave del ícono.
class BotonSolLuna extends ConsumerWidget {
  const BotonSolLuna({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final oscuro = context.modoOscuro;
    final mover = hayMovimiento(context, ref);
    return IconButton(
      key: const ValueKey('cambiar-modo'),
      tooltip: oscuro ? 'Cambiar a modo claro' : 'Cambiar a modo oscuro',
      onPressed: () => ref
          .read(proveedorApariencia.notifier)
          .cambiarModo(oscuro ? ModoApariencia.claro : ModoApariencia.oscuro),
      icon: AnimatedSwitcher(
        duration: Duration(milliseconds: mover ? 420 : 0),
        transitionBuilder: (hijo, a) => RotationTransition(
          turns: Tween(begin: 0.6, end: 1.0).animate(CurvedAnimation(parent: a, curve: Curves.easeOutBack)),
          child: ScaleTransition(scale: a, child: hijo),
        ),
        child: Icon(
          oscuro ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
          key: ValueKey(oscuro),
        ),
      ),
    );
  }
}

/// Guía breve y humana de cada sección (didáctica visual, v2.14).
class BotonGuia extends StatelessWidget {
  const BotonGuia({super.key, required this.titulo, required this.texto});

  final String titulo;
  final String texto;

  /// Textos compartidos con el asistente (core/constantes).
  static const guias = GuiasSecciones.textos;

  /// Hay espacio para el ícono en la cabecera (si no, la guía va al menú).
  static bool cabe(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= 360 && MediaQuery.textScalerOf(context).scale(14) <= 20;

  @override
  Widget build(BuildContext context) => IconButton(
        key: const ValueKey('guia-seccion'),
        tooltip: 'Cómo funciona esta sección',
        icon: const Icon(Icons.help_outline),
        onPressed: () => mostrar(context, titulo, texto),
      );

  static Future<void> mostrar(BuildContext context, String titulo, String texto) => showModalBottomSheet<void>(
          context: context,
          showDragHandle: true,
          builder: (contexto) => SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(Medidas.espacioL, 0, Medidas.espacioL, Medidas.espacioL),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(titulo, style: Theme.of(contexto).textTheme.titleLarge),
                const SizedBox(height: Medidas.espacioS),
                Text(texto, key: const ValueKey('texto-guia')),
                const SizedBox(height: Medidas.espacioM),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton(onPressed: () => Navigator.pop(contexto), child: const Text('Entendido')),
                ),
              ]),
            ),
          ),
        );
}

/// Tarjeta con profundidad: degradado del estilo del rubro (solo paleta
/// oficial), borde fino translúcido y sombra coloreada suave.
class TarjetaProfunda extends StatelessWidget {
  const TarjetaProfunda({super.key, required this.estilo, required this.child, this.relleno = Medidas.espacioM});

  final EstiloRubro estilo;
  final Widget child;
  final double relleno;

  @override
  Widget build(BuildContext context) {
    final p = PaletaRubro.de(estilo);
    final oscuro = context.modoOscuro;
    return Container(
      padding: EdgeInsets.all(relleno),
      decoration: BoxDecoration(
        gradient: p.degradado(oscuro: oscuro),
        borderRadius: BorderRadius.circular(Medidas.radioTarjeta),
        border: Border.all(color: context.colorBorde),
        boxShadow: p.sombra(oscuro: oscuro),
      ),
      child: child,
    );
  }
}
