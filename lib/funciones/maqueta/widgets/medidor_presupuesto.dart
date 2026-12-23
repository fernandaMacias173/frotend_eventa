// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/textos_app.dart';
import '../../../core/tema/colores.dart';
import '../../../core/utilidades/dinero.dart';
import '../../../logica/maqueta/presupuesto_maqueta.dart';
import 'vista_articulo.dart';

/// Píldora de presupuesto en vivo (esquina superior derecha del lienzo).
class MedidorPresupuesto extends StatelessWidget {
  const MedidorPresupuesto({super.key, required this.resumen, required this.alTocar});
  final ResumenPresupuesto resumen;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final r = resumen;
    final col = coloresSemaforo(r.estado);
    const texto = ColoresEventa.primario;
    String f(int c) => Dinero.formatear(c);
    const fuerte = TextStyle(fontWeight: FontWeight.w700, color: texto);
    final aviso = switch (r.estado) {
      EstadoPresupuesto.excedido when r.tope <= 0 => context.textos.maquetaEnvioCubreTodo,
      EstadoPresupuesto.excedido => context.textos.maquetaTePasas(f(-r.disponible)),
      EstadoPresupuesto.cerca => context.textos.maquetaQuedanMonto(f(r.disponible)),
      EstadoPresupuesto.dentro => context.textos.maquetaQuedanMonto(f(r.disponible)),
    };
    return Semantics(
      button: true,
      label: context.textos.maquetaMedidorSemantica(f(r.materiales), f(r.tope), f(r.total), f(r.presupuesto)),
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        decoration: BoxDecoration(
          color: col.fondo.withValues(alpha: 0.96),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: col.borde, width: 1.4),
          boxShadow: [BoxShadow(color: ColoresEventa.primario.withValues(alpha: .1), blurRadius: 10, offset: const Offset(0, 3))],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            key: const ValueKey('medidor'),
            borderRadius: BorderRadius.circular(14),
            onTap: alTocar,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 7, 8, 7),
              child: DefaultTextStyle(
                style: const TextStyle(fontSize: 12, height: 1.4, color: texto, fontWeight: FontWeight.w500),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.monetization_on_outlined, size: 15, color: texto),
                      const SizedBox(width: 4),
                      Text.rich(
                        key: const ValueKey('medidor-material'),
                        TextSpan(children: [
                          TextSpan(text: context.textos.maquetaMaterial),
                          TextSpan(text: f(r.materiales), style: fuerte),
                          TextSpan(text: ' / ${f(r.tope)}'),
                        ]),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.settings_outlined, size: 15, color: texto),
                    ]),
                    Text(context.textos.maquetaEnvioMontajeMedidor(f(r.envio))),
                    Text.rich(
                      key: const ValueKey('medidor-total'),
                      TextSpan(style: const TextStyle(fontWeight: FontWeight.w700), children: [
                        TextSpan(text: context.textos.maquetaTotalMayus),
                        TextSpan(text: f(r.total)),
                        TextSpan(text: ' / ${f(r.presupuesto)}'),
                      ]),
                    ),
                    Text(aviso, key: const ValueKey('medidor-aviso'), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: texto)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
