// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/tema/colores.dart';
import '../../../core/tema/colores_contexto.dart';
import '../../../core/tema/medidas.dart';
import '../../../logica/cotizacion.dart';
import '../../../logica/etiqueta_dia.dart';
import '../../../core/textos_app.dart';
import '../textos_agenda.dart';

/// Píldora compacta bajo el número del día ("Boda +1"), v2.17. Una sola
/// línea con puntos suspensivos para no desbordar celdas de 360 dp.
///
/// El tono sigue el estado del evento principal, solo con la paleta 19.3:
/// Confirmado → Menta, Reserva parcial → Lila, Finalizado → Azul noche
/// (Blanco en modo oscuro), Borrador/Enviada → neutro. Ámbar y Coral no se
/// usan: están reservados para el semáforo del calendario.
class PildoraDia extends StatelessWidget {
  const PildoraDia({
    super.key,
    required this.etiqueta,
    this.sobreElegido = false,
  });

  final EtiquetaDia etiqueta;

  /// La celda está seleccionada (fondo Azul noche, o Lila en modo oscuro).
  final bool sobreElegido;

  /// Alto que suma a cada fila del calendario.
  static const double alto = 16;

  static const _tamanoTexto = 9.5;

  @override
  Widget build(BuildContext context) {
    final oscuro = context.modoOscuro;
    final (fondo, texto) = switch (etiqueta.estado) {
      EstadosEvento.confirmado => (
        ColoresEventa.terciario,
        ColoresEventa.primario,
      ),
      EstadosEvento.reservaParcial => (
        ColoresEventa.secundario,
        ColoresEventa.primario,
      ),
      EstadosEvento.finalizado =>
        oscuro
            ? (ColoresEventa.superficie, ColoresEventa.primario)
            : (ColoresEventa.primario, ColoresEventa.superficie),
      _ =>
        oscuro
            ? (
                ColoresEventa.secundario.withValues(alpha: 0.28),
                ColoresEventa.superficie,
              )
            : (ColoresEventa.fondo, ColoresEventa.primario),
    };
    // Borde fino para separar la píldora del fondo de la celda elegida.
    final borde = sobreElegido
        ? (oscuro ? ColoresEventa.primario : ColoresEventa.superficie)
        : (etiqueta.estado == EstadosEvento.borrador ||
              etiqueta.estado == EstadosEvento.enviado)
        ? ColoresEventa.secundario.withValues(alpha: 0.6)
        : null;
    return Container(
      key: ValueKey('etiqueta-${etiqueta.visible}'),
      height: alto - 3,
      width: double.infinity,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 1),
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(Medidas.radioChip),
        border: borde == null ? null : Border.all(color: borde, width: 0.8),
      ),
      child: Text(
        etiquetaDia(context.textos, etiqueta),
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        // Alto fijo: el tamaño no crece con el texto del sistema (el día
        // completo se lee en la ficha y en la etiqueta semántica).
        textScaler: TextScaler.noScaling,
        style: TextStyle(
          fontSize: _tamanoTexto,
          height: 1.1,
          letterSpacing: -0.3,
          fontWeight: FontWeight.w600,
          color: texto,
        ),
      ),
    );
  }
}
