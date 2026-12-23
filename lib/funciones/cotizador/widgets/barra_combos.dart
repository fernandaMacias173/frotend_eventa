// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/tema/colores.dart';
import '../../../datos/modelos/item_inventario.dart';
import '../../../datos/servicios/combos_local.dart';
import '../../../logica/combos.dart';
import '../../../logica/cotizacion.dart';
import 'lista_articulos.dart';
import '../../../core/textos_app.dart';

/// Combos rápidos del Cotizador (DERCAS v2.17): un toque suma un paquete
/// guardado ("Combo Básico: 50 sillas + 5 mesas"); mantener presionado lo
/// elimina. Se guardan solo en este teléfono.
class BarraCombos extends ConsumerWidget {
  const BarraCombos({
    super.key,
    required this.uid,
    required this.items,
    required this.lineas,
    required this.alAplicar,
  });

  final String uid;

  /// Catálogo completo (se usan solo los ítems activos).
  final List<ItemInventario> items;

  /// Artículos ya elegidos en la cotización.
  final Map<String, LineaCotizacion> lineas;

  /// Carrito resultante tras sumar un combo.
  final ValueChanged<Map<String, LineaCotizacion>> alAplicar;

  void _avisar(BuildContext context, String texto) =>
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(texto)));

  void _aplicar(BuildContext context, Combo c) {
    final disponibles = {
      for (final i in items)
        if (i.activo) i.id: ListaArticulos.nueva(i),
    };
    final r = ReglasCombos.aplicar(c, lineas, disponibles);
    if (r.agregados == 0) {
      _avisar(
        context,
        context.textos.comboInactivo(c.nombre),
      );
      return;
    }
    alAplicar(r.lineas);
    _avisar(
      context,
      r.omitidos == 0
          ? context.textos.comboAgregado(c.nombre)
          : context.textos.comboAgregadoOmitidos(c.nombre, '${r.omitidos}'),
    );
  }

  Future<void> _guardar(
    BuildContext context,
    WidgetRef ref,
    List<Combo> combos,
  ) async {
    final nombre = await showDialog<String>(
      context: context,
      builder: (_) => _DialogoNombre(existentes: combos),
    );
    if (nombre == null || !context.mounted) return;
    final combo = ReglasCombos.desdeSeleccion(
      DateTime.now().microsecondsSinceEpoch.toString(),
      nombre,
      // Las piezas con precio propio no van a los combos: estos guardan
      // solo artículos del catálogo (v2.17).
      [
        for (final MapEntry(:key, :value) in lineas.entries)
          if (ClavesLinea.esPrincipal(key, value)) value,
      ],
    );
    final ok = await ref.read(proveedorCombos(uid).notifier).agregar(combo);
    if (context.mounted) {
      _avisar(
        context,
        ok
            ? context.textos.comboGuardado(combo.nombre)
            : context.textos.noGuardaTelefono,
      );
    }
  }

  Future<void> _eliminar(BuildContext context, WidgetRef ref, Combo c) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(d.textos.comboEliminarPregunta(c.nombre)),
        content: Text(
          d.textos.comboEliminarDetalle,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d, false),
            child: Text(d.textos.botonVolver),
          ),
          TextButton(
            onPressed: () => Navigator.pop(d, true),
            child: Text(d.textos.botonEliminar),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await ref.read(proveedorCombos(uid).notifier).eliminar(c.id);
      if (context.mounted) _avisar(context, context.textos.comboEliminado);
    }
  }

  static String _resumen(Combo c, Map<String, String> nombres, String retirado) => c.lineas
      .map(
        (l) =>
            '${l.cantidad} ${nombres[l.inventarioId] ?? retirado}',
      )
      .join(' + ');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final combos = ref.watch(proveedorCombos(uid));
    if (combos == null) return const SizedBox.shrink();
    final nombres = {for (final i in items) i.id: i.nombre};
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SingleChildScrollView(
        key: const ValueKey('barra-combos'),
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final c in combos)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Tooltip(
                  message:
                      '${_resumen(c, nombres, context.textos.articuloRetirado)}\n${context.textos.comboMantenPresionado}',
                  child: GestureDetector(
                    onLongPress: () => _eliminar(context, ref, c),
                    child: ActionChip(
                      key: ValueKey('combo-${c.id}'),
                      avatar: const Icon(
                        Icons.inventory_2_outlined,
                        size: 18,
                        color: ColoresEventa.primario,
                      ),
                      label: Text(c.nombre),
                      labelStyle: const TextStyle(
                        color: ColoresEventa.primario,
                        fontWeight: FontWeight.w600,
                      ),
                      backgroundColor: ColoresEventa.secundario,
                      onPressed: () => _aplicar(context, c),
                    ),
                  ),
                ),
              ),
            ActionChip(
              key: const ValueKey('guardar-combo'),
              avatar: const Icon(Icons.bookmark_add_outlined, size: 18),
              label: Text(
                combos.isEmpty ? context.textos.guardarSeleccionCombo : context.textos.nuevoCombo,
              ),
              onPressed: lineas.isEmpty
                  ? () => _avisar(
                      context,
                      context.textos.comboEligePrimero,
                    )
                  : () => _guardar(context, ref, combos),
            ),
          ],
        ),
      ),
    );
  }
}

class _DialogoNombre extends StatefulWidget {
  const _DialogoNombre({required this.existentes});
  final List<Combo> existentes;

  @override
  State<_DialogoNombre> createState() => _DialogoNombreState();
}

class _DialogoNombreState extends State<_DialogoNombre> {
  final _campo = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _campo.dispose();
    super.dispose();
  }

  void _aceptar() {
    final error = ReglasCombos.validarNombre(_campo.text, widget.existentes);
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.pop(context, _campo.text.trim());
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(context.textos.guardarComoCombo),
    content: TextField(
      key: const ValueKey('nombre-combo'),
      controller: _campo,
      autofocus: true,
      maxLength: ReglasCombos.maxNombre,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(
        labelText: context.textos.nombreCombo,
        hintText: context.textos.nombreComboEjemplo,
        helperText: context.textos.nombreComboAyuda,
        errorText: _error,
      ),
      onSubmitted: (_) => _aceptar(),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(context.textos.botonCancelar),
      ),
      TextButton(
        key: const ValueKey('confirmar-combo'),
        onPressed: _aceptar,
        child: Text(context.textos.botonGuardar),
      ),
    ],
  );
}
