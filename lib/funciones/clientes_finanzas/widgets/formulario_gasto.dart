import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/utilidades/dinero.dart';
import '../../../core/utilidades/fechas.dart';
import '../../../datos/modelos/gasto.dart';
import '../../../logica/finanzas.dart';
import '../../../logica/perfil_rubro.dart';
import '../../../core/textos_app.dart';
import '../textos_clientes.dart';

const _iconos = <String, IconData>{
  TiposGasto.insumo: Icons.shopping_basket_outlined,
  TiposGasto.transporte: Icons.local_shipping_outlined,
  TiposGasto.dano: Icons.report_gmailerrorred_outlined,
  TiposGasto.otro: Icons.receipt_long_outlined,
  TiposGasto.ayudante: Icons.badge_outlined,
};

IconData iconoGasto(String tipo) => _iconos[tipo] ?? Icons.receipt_long_outlined;

/// Pide un gasto operativo o, con [ayudante], el pago a un ayudante (DERCAS 11).
/// Devuelve el gasto sin id (lo asigna quien lo guarda) o null si se cancela.
///
/// Las categorías del gasto operativo dependen del [rubro] (v2.18): cada una
/// se guarda sobre un `tipo` existente y su nombre va al inicio del concepto.
Future<Gasto?> pedirGasto(
  BuildContext context, {
  required bool ayudante,
  required String fechaEvento,
  String rubro = '',
}) =>
    showModalBottomSheet<Gasto>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _FormularioGasto(ayudante: ayudante, fechaEvento: fechaEvento, rubro: rubro),
    );

class _FormularioGasto extends StatefulWidget {
  const _FormularioGasto({required this.ayudante, required this.fechaEvento, required this.rubro});
  final bool ayudante;
  final String fechaEvento;
  final String rubro;

  @override
  State<_FormularioGasto> createState() => _FormularioGastoState();
}

class _FormularioGastoState extends State<_FormularioGasto> {
  final _form = GlobalKey<FormState>();
  final _concepto = TextEditingController();
  final _nombre = TextEditingController();
  final _monto = TextEditingController();
  late final List<CategoriaGasto> _categorias = PerfilRubro.categoriasGasto(widget.rubro);
  late CategoriaGasto _categoria = _categorias.first;

  /// Pago a ayudante desde su botón, o una categoría de personal del rubro.
  bool get _conNombre => widget.ayudante || _categoria.esPersonal;
  late String _fecha = widget.fechaEvento;

  @override
  void initState() {
    super.initState();
    if (widget.ayudante) _concepto.text = 'Pago a ayudante';
  }

  @override
  void dispose() {
    _concepto.dispose();
    _nombre.dispose();
    _monto.dispose();
    super.dispose();
  }

  Future<void> _elegirFecha() async {
    final p = _fecha.split('-').map(int.parse).toList();
    final elegida = await showDatePicker(
      context: context,
      initialDate: DateTime(p[0], p[1], p[2]),
      firstDate: DateTime(2020),
      lastDate: DateTime(DateTime.now().year + 3, 12, 31),
    );
    if (elegida != null) setState(() => _fecha = Fechas.claveDeDia(elegida));
  }

  void _guardar() {
    if (!_form.currentState!.validate()) return;
    final p = _fecha.split('-').map(int.parse).toList();
    Navigator.pop(
      context,
      Gasto(
        id: '',
        concepto: widget.ayudante ? _concepto.text.trim() : PerfilRubro.conceptoConCategoria(_categoria, _concepto.text),
        tipo: widget.ayudante ? TiposGasto.ayudante : _categoria.tipo,
        montoCentavos: Dinero.aCentavos(_monto.text)!,
        fecha: Timestamp.fromDate(Fechas.mediodiaEcuador(DateTime(p[0], p[1], p[2]))),
        nombreAyudante: _conNombre ? _nombre.text.trim() : '',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(widget.ayudante ? context.textos.pagoAyudante : context.textos.nuevoGasto, style: textos.titleLarge),
                const SizedBox(height: 4),
                Text(
                  widget.ayudante
                      ? context.textos.ayudaPagoAyudante
                      : context.textos.ayudaGasto,
                ),
                const SizedBox(height: 16),
                if (!widget.ayudante) ...[
                  // Categorías del rubro del negocio (v2.18).
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final (i, c) in _categorias.indexed)
                        ChoiceChip(
                          key: ValueKey('gasto-categoria-$i'),
                          avatar: Icon(iconoGasto(c.tipo), size: 18),
                          label: Text(categoriaGasto(context.textos, c.etiqueta)),
                          selected: _categoria == c,
                          onSelected: (_) => setState(() => _categoria = c),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
                if (_conNombre) ...[
                  TextFormField(
                    key: const ValueKey('gasto-nombre-ayudante'),
                    controller: _nombre,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(labelText: context.textos.nombreAyudante, prefixIcon: const Icon(Icons.badge_outlined)),
                    validator: (v) => validarNombreAyudante(context.textos, v ?? ''),
                  ),
                  const SizedBox(height: 12),
                ],
                TextFormField(
                  key: const ValueKey('gasto-concepto'),
                  controller: _concepto,
                  textCapitalization: TextCapitalization.sentences,
                  maxLength: ValidacionGasto.maxConcepto,
                  decoration: InputDecoration(
                    labelText: widget.ayudante ? context.textos.tareaConcepto : context.textos.conceptoEtiqueta,
                    hintText: widget.ayudante ? context.textos.tareaEjemplo : context.textos.conceptoEjemplo,
                  ),
                  validator: (v) => widget.ayudante
                      ? validarConceptoGasto(context.textos, v ?? '')
                      : validarConceptoConCategoria(context.textos, _categoria, v ?? ''),
                ),
                TextFormField(
                  key: const ValueKey('gasto-monto'),
                  controller: _monto,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(labelText: context.textos.montoEtiqueta, prefixText: '\$ '),
                  validator: (v) => validarMontoGasto(context.textos, Dinero.aCentavos(v ?? '')),
                ),
                const SizedBox(height: 8),
                ListTile(
                  key: const ValueKey('gasto-fecha'),
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.calendar_today_outlined),
                  title: Text(context.textos.fechaGasto),
                  subtitle: Text(Fechas.larga(_fecha)),
                  onTap: _elegirFecha,
                ),
                const SizedBox(height: 8),
                FilledButton.icon(
                  key: const ValueKey('gasto-guardar'),
                  onPressed: _guardar,
                  icon: const Icon(Icons.check),
                  label: Text(widget.ayudante ? context.textos.registrarPago : context.textos.registrarGasto),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
