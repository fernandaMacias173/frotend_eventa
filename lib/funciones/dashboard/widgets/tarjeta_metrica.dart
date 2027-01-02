// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/tema/colores.dart';
import '../../../core/tema/colores_contexto.dart';
import '../../../core/tema/medidas.dart';
import '../../../core/tema/paleta_rubro.dart';
import '../../apariencia/widgets/movimiento.dart';

/// Métrica tocable del Dashboard (v2.18). Una sola tarjeta para el diseño de
/// teléfono y el de computadora. Sin [alTocar] no navega ni muestra la flecha ›.
class TarjetaMetrica extends StatelessWidget {
  const TarjetaMetrica({
    super.key,
    required this.clave,
    required this.icono,
    required this.titulo,
    required this.valor,
    required this.fondo,
    required this.ancho,
    required this.paleta,
    required this.mover,
    this.alTocar,
  });

  /// Sufijo de la clave del área tocable (`ir-<clave>`).
  final String clave;
  final IconData icono;
  final String titulo;
  final Widget valor;

  /// Ámbar o Lila; null usa el degradado del rubro.
  final Color? fondo;
  final double ancho;
  final PaletaRubro paleta;
  final bool mover;
  final VoidCallback? alTocar;

  @override
  Widget build(BuildContext context) {
    // Ámbar y Lila conservan su significado y llevan texto Azul noche.
    final texto = fondo == null ? context.colorTexto : ColoresEventa.primario;
    final textos = Theme.of(context).textTheme;
    return Rebote(
      activo: mover,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          key: ValueKey('ir-$clave'),
          borderRadius: BorderRadius.circular(Medidas.radioTarjeta),
          onTap: alTocar,
          child: Ink(
            width: ancho,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: fondo,
              gradient: fondo == null ? paleta.degradado(oscuro: context.modoOscuro) : null,
              borderRadius: BorderRadius.circular(Medidas.radioTarjeta),
              border: Border.all(color: fondo == null ? context.colorBorde : ColoresEventa.superficie.withValues(alpha: 0.5)),
              boxShadow: context.modoOscuro
                  ? null
                  : [BoxShadow(color: (fondo ?? paleta.acentoA).withValues(alpha: 0.35), blurRadius: 14, offset: const Offset(0, 6))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Icon(icono, color: texto),
                  const Spacer(),
                  if (alTocar != null) Icon(Icons.chevron_right, color: texto),
                ]),
                const SizedBox(height: 8),
                FittedBox(child: DefaultTextStyle.merge(style: textos.headlineSmall?.copyWith(color: texto), child: valor)),
                Text(titulo, style: textos.bodySmall?.copyWith(color: texto)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
