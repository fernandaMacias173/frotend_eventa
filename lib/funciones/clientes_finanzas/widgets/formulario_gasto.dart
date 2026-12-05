import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/tema/colores.dart';
import '../../../core/utilidades/dinero.dart';
import '../../../core/utilidades/fechas.dart';
import '../../../datos/modelos/gasto.dart';
import '../../../logica/finanzas.dart';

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
Future<Gasto?> pedirGasto(BuildContext context, {required bool ayudante, required String fechaEvento}) =>
    showModalBottomSheet<Gasto>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _FormularioGasto(ayudante: ayudante, fechaEvento: fechaEvento),
    );

class _FormularioGasto extends StatefulWidget {
  const _FormularioGasto({required this.ayudante, required this.fechaEvento});
  final bool ayudante;
  final String fechaEvento;

  @override
  State<_FormularioGasto> createState() => _FormularioGastoState();
}

class _FormularioGastoState extends State<_FormularioGasto> {
  final _form = GlobalKey<FormState>();
  final _concepto = TextEditingController();
  final _nombre = TextEditingController();
  final _monto = TextEditingController();
  late String _tipo = widget.ayudante ? TiposGasto.ayudante : TiposGasto.insumo;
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
        concepto: _concepto.text.trim(),
        tipo: _tipo,
        montoCentavos: Dinero.aCentavos(_monto.text)!,
        fecha: Timestamp.fromDate(Fechas.mediodiaEcuador(DateTime(p[0], p[1], p[2]))),
        nombreAyudante: widget.ayudante ? _nombre.text.trim() : '',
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
                Text(widget.ayudante ? 'Pago a ayudante' : 'Nuevo gasto', style: textos.titleLarge),
                const SizedBox(height: 4),
                Text(
                  widget.ayudante
                      ? 'Personal de apoyo para este evento. Se resta de la ganancia.'
                      : 'Insumos, transporte o daños de este evento. Se resta de la ganancia.',
                ),
                const SizedBox(height: 16),
                if (widget.ayudante) ...[
                  TextFormField(
                    key: const ValueKey('gasto-nombre-ayudante'),
                    controller: _nombre,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'Nombre del ayudante', prefixIcon: Icon(Icons.badge_outlined)),
                    validator: (v) => ValidacionGasto.nombreAyudante(v ?? ''),
                  ),
                  const SizedBox(height: 12),
                ] else ...[
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final t in TiposGasto.operativos)
                        ChoiceChip(
                          key: ValueKey('gasto-tipo-$t'),
                          avatar: Icon(iconoGasto(t), size: 18, color: ColoresEventa.primario),
                          label: Text(TiposGasto.etiquetas[t]!),
                          selected: _tipo == t,
                          onSelected: (_) => setState(() => _tipo = t),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
                TextFormField(
                  key: const ValueKey('gasto-concepto'),
                  controller: _concepto,
                  textCapitalization: TextCapitalization.sentences,
                  maxLength: ValidacionGasto.maxConcepto,
                  decoration: InputDecoration(
                    labelText: widget.ayudante ? 'Tarea o concepto' : 'Concepto',
                    hintText: widget.ayudante ? 'Mesero, montaje…' : 'Harina y fondant, flete…',
                  ),
                  validator: (v) => ValidacionGasto.concepto(v ?? ''),
                ),
                TextFormField(
                  key: const ValueKey('gasto-monto'),
                  controller: _monto,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Monto', prefixText: '\$ '),
                  validator: (v) => ValidacionGasto.monto(Dinero.aCentavos(v ?? '')),
                ),
                const SizedBox(height: 8),
                ListTile(
                  key: const ValueKey('gasto-fecha'),
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.calendar_today_outlined),
                  title: const Text('Fecha del gasto'),
                  subtitle: Text(Fechas.larga(_fecha)),
                  onTap: _elegirFecha,
                ),
                const SizedBox(height: 8),
                FilledButton.icon(
                  key: const ValueKey('gasto-guardar'),
                  onPressed: _guardar,
                  icon: const Icon(Icons.check),
                  label: Text(widget.ayudante ? 'Registrar pago' : 'Registrar gasto'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
