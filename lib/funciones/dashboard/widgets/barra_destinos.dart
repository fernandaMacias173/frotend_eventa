// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/tema/colores.dart';
import '../../../core/tema/colores_contexto.dart';
import '../../../core/tema/medidas.dart';

const etiquetasDestinos = [
  'Inicio',
  'Agenda',
  'Cotizador',
  'Catálogo',
  'Clientes',
];
const titulosDestinos = [
  'Inicio',
  'Agenda',
  'Cotizador',
  'Catálogo y Portafolio',
  'Clientes y Finanzas',
];

/// Ícono inactivo (contorno) de cada pestaña.
const iconosDestinos = [
  Icons.dashboard_outlined,
  Icons.calendar_month_outlined,
  Icons.calculate_outlined,
  Icons.collections_bookmark_outlined,
  Icons.people_outline,
];

/// Ícono de la pestaña activa (relleno redondeado).
const iconosDestinosActivos = [
  Icons.dashboard_rounded,
  Icons.calendar_month_rounded,
  Icons.calculate_rounded,
  Icons.collections_bookmark_rounded,
  Icons.people_rounded,
];

/// Barra inferior de 5 pestañas (DERCAS 5 y 19): cápsula flotante con
/// esquinas redondeadas y una píldora Lila suave detrás del ícono activo.
/// Las 5 pestañas comparten el ancho por igual y la etiqueta se reduce si
/// no cabe (texto grande del sistema o pantallas de 320–360 dp), así nunca
/// se corta; el lector de pantalla lee el nombre completo de la sección.
class BarraDestinos extends StatelessWidget {
  const BarraDestinos({
    super.key,
    required this.indice,
    required this.seleccionar,
    this.animar = true,
  });
  final int indice;
  final ValueChanged<int> seleccionar;

  /// Falso con "Quitar animaciones" o el interruptor de Apariencia apagado.
  final bool animar;

  static const duracion = Duration(milliseconds: 250);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      Medidas.espacioS + Medidas.espacioXs,
      Medidas.espacioXs,
      Medidas.espacioS + Medidas.espacioXs,
      Medidas.espacioS,
    ),
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: context.colorTarjeta,
        borderRadius: BorderRadius.circular(Medidas.radioHoja),
        border: Border.all(
          color: context.modoOscuro
              ? context.colorBorde
              : ColoresEventa.primario.withValues(alpha: 0.06),
        ),
        boxShadow: [
          BoxShadow(
            color: ColoresEventa.primario.withValues(alpha: context.modoOscuro ? 0.4 : 0.1),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(Medidas.espacioXs),
        child: Row(
          children: [
            for (var i = 0; i < etiquetasDestinos.length; i++)
              Expanded(
                child: _Destino(
                  indice: i,
                  activo: indice == i,
                  duracion: animar ? duracion : Duration.zero,
                  alPulsar: () {
                    HapticFeedback.lightImpact();
                    seleccionar(i);
                  },
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class _Destino extends StatelessWidget {
  const _Destino({
    required this.indice,
    required this.activo,
    required this.duracion,
    required this.alPulsar,
  });
  final int indice;
  final bool activo;
  final Duration duracion;
  final VoidCallback alPulsar;

  @override
  Widget build(BuildContext context) {
    const curva = Curves.easeOutCubic;
    // Sobre la píldora Lila suave el ícono va en Azul noche (regla de
    // legibilidad 19.3), en modo claro y en modo oscuro.
    final colorIcono = activo
        ? ColoresEventa.primario
        : context.colorTexto.withValues(alpha: 0.72);
    final colorEtiqueta = activo
        ? context.colorTexto
        : context.colorTexto.withValues(alpha: 0.72);
    final estilo = Theme.of(context).textTheme.labelMedium!.copyWith(
      color: colorEtiqueta,
      fontWeight: activo ? FontWeight.w700 : FontWeight.w500,
    );
    return Semantics(
      selected: activo,
      button: true,
      label: titulosDestinos[indice],
      // TalkBack lee el nombre completo y puede activar la pestaña.
      onTap: alPulsar,
      excludeSemantics: true,
      child: Tooltip(
        message: titulosDestinos[indice],
        excludeFromSemantics: true,
        child: InkWell(
          key: ValueKey('destino-$indice'),
          onTap: alPulsar,
          customBorder: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Medidas.radioTarjeta),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: Medidas.espacioXs),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedContainer(
                    key: ValueKey('pildora-$indice'),
                    duration: duracion,
                    curve: curva,
                    height: 32,
                    padding: EdgeInsets.symmetric(horizontal: activo ? 16 : 8),
                    decoration: BoxDecoration(
                      color: activo
                          ? ColoresEventa.secundario
                          : ColoresEventa.secundario.withValues(alpha: 0),
                      borderRadius: BorderRadius.circular(Medidas.radioTarjeta),
                    ),
                    child: AnimatedScale(
                      scale: activo ? 1.1 : 1,
                      duration: duracion,
                      curve: curva,
                      child: Icon(
                        activo ? iconosDestinosActivos[indice] : iconosDestinos[indice],
                        color: colorIcono,
                        size: 24,
                      ),
                    ),
                  ),
                  const SizedBox(height: Medidas.espacioXs),
                  // Etiqueta en una línea: se reduce si no cabe, nunca se corta.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: AnimatedDefaultTextStyle(
                      duration: duracion,
                      curve: curva,
                      style: estilo,
                      child: Text(
                        etiquetasDestinos[indice],
                        maxLines: 1,
                        softWrap: false,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
