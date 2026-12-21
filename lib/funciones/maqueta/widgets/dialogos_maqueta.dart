// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/tema/colores.dart';
import '../../../core/tema/colores_contexto.dart';
import '../../../core/utilidades/dinero.dart';
import '../../../logica/maqueta/plantilla_maqueta.dart';
import '../../../logica/maqueta/presupuesto_maqueta.dart';
import '../maqueta_controlador.dart';
import 'vista_articulo.dart';

/// Hoja para fijar el presupuesto del cliente y la reserva de envío/montaje.
class PanelPresupuesto extends StatefulWidget {
  const PanelPresupuesto({super.key, required this.controlador});
  final MaquetaControlador controlador;

  @override
  State<PanelPresupuesto> createState() => _PanelPresupuestoState();
}

class _PanelPresupuestoState extends State<PanelPresupuesto> {
  late final _presupuesto = TextEditingController(text: Dinero.aTextoEditable(widget.controlador.presupuesto));
  late final _envio = TextEditingController(text: Dinero.aTextoEditable(widget.controlador.envio));

  @override
  void dispose() {
    _presupuesto.dispose();
    _envio.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = Dinero.aCentavos(_presupuesto.text), e = Dinero.aCentavos(_envio.text);
    final error = p == null || p == 0
        ? 'Escribe el presupuesto total del cliente.'
        : e == null
            ? 'Escribe el costo de envío y montaje (puede ser 0).'
            : e >= p
                ? 'El envío y montaje debe ser menor que el presupuesto.'
                : null;
    final resumen = error == null
        ? ResumenPresupuesto(presupuesto: p!, envio: e!, materiales: widget.controlador.resumen.materiales)
        : null;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 8, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('Presupuesto del cliente', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: context.colorTexto)),
        const SizedBox(height: 4),
        Text('Reserva primero el envío y el montaje; lo que queda es tu tope para materiales.',
            style: TextStyle(fontSize: 13, color: context.colorTexto.withValues(alpha: .7), height: 1.4)),
        const SizedBox(height: 16),
        TextField(
          key: const ValueKey('maqueta-campo-presupuesto'),
          controller: _presupuesto,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'Presupuesto total del cliente', prefixText: r'$ '),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const ValueKey('maqueta-campo-envio'),
          controller: _envio,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'Envío / transporte y mano de obra / montaje', prefixText: r'$ '),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 14),
        if (resumen != null)
          Container(
            key: const ValueKey('maqueta-tope-materiales'),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: coloresSemaforo(resumen.estado).fondo,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: coloresSemaforo(resumen.estado).borde),
            ),
            child: Text(
              'Tope disponible para materiales: ${Dinero.formatear(resumen.tope)}\n'
              'Ya usas ${Dinero.formatear(resumen.materiales)} en el lienzo.',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: ColoresEventa.primario, height: 1.5),
            ),
          )
        else
          Container(
            key: const ValueKey('maqueta-error-presupuesto'),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: ColoresEventa.coral, borderRadius: BorderRadius.circular(10)),
            child: Text(error!, style: const TextStyle(fontSize: 13, color: ColoresEventa.primario, fontWeight: FontWeight.w600)),
          ),
        const SizedBox(height: 16),
        FilledButton(
          key: const ValueKey('maqueta-guardar-presupuesto'),
          onPressed: resumen == null
              ? null
              : () {
                  widget.controlador.fijarPresupuesto(presupuesto: resumen.presupuesto, envio: resumen.envio);
                  Navigator.pop(context);
                },
          child: const Text('Guardar presupuesto'),
        ),
      ]),
    );
  }
}

/// Nombre para "Guardar Plantilla", con el desglose a la vista.
class DialogoGuardar extends StatefulWidget {
  const DialogoGuardar({super.key, required this.controlador, this.sincronizada = false});
  final MaquetaControlador controlador;

  /// v2.31: con la sincronización encendida la plantilla queda en la cuenta.
  final bool sincronizada;

  @override
  State<DialogoGuardar> createState() => _DialogoGuardarState();
}

class _DialogoGuardarState extends State<DialogoGuardar> {
  late final _nombre = TextEditingController(text: 'Maqueta ${widget.controlador.plantillas.length + 1}');

  @override
  void dispose() {
    _nombre.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.controlador.resumen;
    final valido = _nombre.text.trim().isNotEmpty;
    return AlertDialog(
      title: const Text('Guardar plantilla'),
      content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        TextField(
          key: const ValueKey('maqueta-nombre-plantilla'),
          controller: _nombre,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          maxLength: maxNombrePlantilla,
          decoration: const InputDecoration(labelText: 'Nombre'),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 14),
        _fila('Materiales (${widget.controlador.elementos.length})', r.materiales),
        _fila('Envío y montaje', r.envio),
        _fila('Total todo incluido', r.total, fuerte: true),
        const SizedBox(height: 8),
        Text(
            widget.sincronizada
                ? 'Se guarda en tu cuenta: la reutilizas en otras maquetas, en el teléfono y en la computadora.'
                : 'Se guarda solo en este teléfono, para reutilizarla en otras maquetas.',
            style: TextStyle(fontSize: 12, color: context.colorTexto.withValues(alpha: .7))),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        FilledButton(
          key: const ValueKey('maqueta-confirmar-guardar'),
          onPressed: valido ? () => Navigator.pop(context, nombrePlantillaValido(_nombre.text)) : null,
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}

Widget _fila(String texto, int centavos, {bool fuerte = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(children: [
        Expanded(child: Text(texto, style: TextStyle(fontSize: 13, fontWeight: fuerte ? FontWeight.w700 : FontWeight.w500))),
        Text(Dinero.formatear(centavos), style: TextStyle(fontSize: 13, fontWeight: fuerte ? FontWeight.w700 : FontWeight.w600)),
      ]),
    );

