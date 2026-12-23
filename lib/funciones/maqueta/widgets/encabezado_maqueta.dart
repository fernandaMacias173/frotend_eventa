// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/textos_app.dart';
import '../../../core/tema/colores.dart';
import '../../../core/tema/colores_contexto.dart';
import '../../../core/utilidades/fechas.dart';
import '../maqueta_controlador.dart';

/// "Mi espacio" / "Mis plantillas".
class SelectorModo extends StatelessWidget {
  const SelectorModo({super.key, required this.controlador});
  final MaquetaControlador controlador;

  @override
  Widget build(BuildContext context) {
    final c = controlador;
    Widget opcion(ModoMaqueta modo, String texto, String clave) {
      final activa = c.modo == modo;
      return Expanded(
        child: Semantics(
          selected: activa,
          button: true,
          child: GestureDetector(
            key: ValueKey(clave),
            onTap: () => c.cambiarModo(modo),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: activa ? ColoresEventa.superficie : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                boxShadow: activa
                    ? [BoxShadow(color: ColoresEventa.primario.withValues(alpha: .1), blurRadius: 6, offset: const Offset(0, 2))]
                    : null,
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                if (activa) ...[const Icon(Icons.check, size: 17, color: ColoresEventa.primario), const SizedBox(width: 6)],
                Flexible(
                  child: Text(texto,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 14, fontWeight: activa ? FontWeight.w700 : FontWeight.w500, color: ColoresEventa.primario)),
                ),
              ]),
            ),
          ),
        ),
      );
    }

    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: ColoresEventa.secundario, borderRadius: BorderRadius.circular(13)),
      child: Row(children: [
        opcion(ModoMaqueta.miEspacio, context.textos.maquetaMiEspacio, 'maqueta-modo-espacio'),
        opcion(ModoMaqueta.plantillas, context.textos.maquetaMisPlantillas('${c.plantillas.length}'), 'maqueta-modo-plantillas'),
      ]),
    );
  }
}

/// Fecha del evento: con ella se mide el stock libre de ese día (DERCAS 14).
class BarraFecha extends StatelessWidget {
  const BarraFecha({super.key, required this.controlador, required this.alElegir});
  final MaquetaControlador controlador;
  final VoidCallback alElegir;

  @override
  Widget build(BuildContext context) {
    final c = controlador;
    final fecha = c.fechaClave;
    final lleno = fecha != null && c.limiteProduccion > 0 && c.pedidosProduccion >= c.limiteProduccion;
    return Row(children: [
      Flexible(
        child: ActionChip(
          key: const ValueKey('maqueta-fecha'),
          avatar: Icon(fecha == null ? Icons.event_busy_outlined : Icons.event_outlined, size: 18, color: ColoresEventa.primario),
          backgroundColor: fecha == null ? ColoresEventa.ambar : null,
          label: Text(
            fecha == null ? context.textos.maquetaSinFecha : Fechas.larga(fecha),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12.5, color: fecha == null ? ColoresEventa.primario : context.colorTexto),
          ),
          tooltip: context.textos.maquetaElegirFecha,
          onPressed: alElegir,
        ),
      ),
      if (lleno) ...[
        const SizedBox(width: 6),
        Tooltip(
          message: context.textos.maquetaProduccionDia('${c.pedidosProduccion}', '${c.limiteProduccion}'),
          child: Container(
            key: const ValueKey('maqueta-produccion-llena'),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: ColoresEventa.coral, borderRadius: BorderRadius.circular(8)),
            child: Text(context.textos.maquetaProduccionLlenaChip, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: ColoresEventa.primario)),
          ),
        ),
      ],
    ]);
  }
}
