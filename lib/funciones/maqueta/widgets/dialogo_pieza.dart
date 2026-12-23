import 'dart:typed_data';

// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/textos_app.dart';
import '../../../core/tema/colores.dart';
import '../../../core/tema/colores_contexto.dart';
import '../../../core/utilidades/dinero.dart';
import '../../../logica/maqueta/pieza_maqueta.dart';
import '../maqueta_controlador.dart';
import '../textos_maqueta.dart';

/// Lo que el dueño eligió para la pieza.
typedef DatosPieza = ({String? inventarioId, String categoria, String nombre, int precioCentavos, int? tope});

/// Guardar una foto recortada como pieza (DERCAS 12.7, v2.29), con dos
/// opciones: **pieza nueva** por categoría (aún no está en el Inventario; no
/// controla stock) o **basada en un artículo** del Inventario (descuenta su
/// stock). En las dos el precio es libre y solo vale para la cotización: el
/// Inventario no cambia.
class DialogoPieza extends StatefulWidget {
  const DialogoPieza({super.key, required this.categorias, required this.articulos, this.png, this.pieza});

  /// Categorías del negocio para una pieza nueva.
  final List<String> categorias;

  /// Artículos activos del Inventario (sin piezas).
  final List<ArticuloMaqueta> articulos;

  /// Recorte nuevo (al crear) para la vista previa.
  /// Vista previa del recorte nuevo (v2.31: en memoria).
  final Uint8List? png;

  /// Pieza existente (al editar).
  final PiezaMaqueta? pieza;

  @override
  State<DialogoPieza> createState() => _DialogoPiezaState();
}

class _DialogoPiezaState extends State<DialogoPieza> {
  late bool _libre = widget.pieza?.esLibre ?? true;
  late String? _categoria = widget.pieza?.categoria.isNotEmpty == true
      ? widget.pieza!.categoria
      : (widget.categorias.isEmpty ? null : widget.categorias.first);
  late ArticuloMaqueta? _articulo = _buscarArticulo(widget.pieza?.inventarioId);
  late final _nombre = TextEditingController(text: widget.pieza?.nombre ?? '');
  late final _precio = TextEditingController(
    text: widget.pieza == null ? '' : Dinero.aTextoEditable(widget.pieza!.precioCentavos),
  );
  late final _tope = TextEditingController(text: widget.pieza?.tope?.toString() ?? '');
  final _focoPrecio = FocusNode();
  bool _intentado = false;

  ArticuloMaqueta? _buscarArticulo(String? id) {
    for (final a in widget.articulos) {
      if (a.item.id == id) return a;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    // Al tocar el precio se selecciona todo: se escribe encima sin borrar.
    _focoPrecio.addListener(() {
      if (_focoPrecio.hasFocus) _precio.selection = TextSelection(baseOffset: 0, extentOffset: _precio.text.length);
    });
  }

  @override
  void dispose() {
    _nombre.dispose();
    _precio.dispose();
    _tope.dispose();
    _focoPrecio.dispose();
    super.dispose();
  }

  /// Basada en un artículo: sin nombre se usa el del artículo.
  String get _nombreFinal {
    final n = _nombre.text.trim();
    return n.isEmpty && !_libre ? (_articulo?.item.nombre ?? '') : n;
  }

  String? get _errorTipo => _libre
      ? validarCategoriaPiezaTraducido(context.textos, _categoria ?? '')
      : (_articulo == null ? context.textos.maquetaElegirArticulo : null);

  void _guardar() {
    setState(() => _intentado = true);
    final centavos = Dinero.aCentavos(_precio.text);
    final tope = leerTopePieza(_libre ? _tope.text : '');
    if (_errorTipo != null ||
        validarNombrePieza(_nombreFinal) != null ||
        validarPrecioPieza(centavos) != null ||
        tope.error != null) {
      return;
    }
    Navigator.pop<DatosPieza>(context, (
      inventarioId: _libre ? null : _articulo!.item.id,
      categoria: _libre ? _categoria! : _articulo!.item.categoria,
      nombre: _nombreFinal,
      precioCentavos: centavos!,
      tope: tope.tope,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final errorNombre = _intentado ? validarNombrePiezaTraducido(context.textos, _nombreFinal) : null;
    final errorPrecio = _intentado ? validarPrecioPiezaTraducido(context.textos, Dinero.aCentavos(_precio.text)) : null;
    final errorTipo = _intentado ? _errorTipo : null;
    final errorTope = _intentado && _libre ? errorTopePieza(context.textos, _tope.text) : null;
    final suave = TextStyle(fontSize: 12, color: context.colorTexto.withValues(alpha: .7), height: 1.35);
    final base = _articulo?.item;
    return AlertDialog(
      title: Text(widget.pieza == null ? context.textos.maquetaGuardarPieza : context.textos.maquetaEditarPiezaTitulo),
      content: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (widget.png != null)
            Container(
              height: 100,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(color: ColoresEventa.fondo, borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.all(6),
              child: Image.memory(widget.png!, fit: BoxFit.contain),
            ),
          SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: true,
                icon: const Icon(Icons.add_box_outlined, size: 18),
                label: Text(context.textos.maquetaPiezaNueva, key: const ValueKey('maqueta-pieza-tipo-nueva')),
              ),
              ButtonSegment(
                value: false,
                enabled: widget.articulos.isNotEmpty,
                icon: const Icon(Icons.inventory_2_outlined, size: 18),
                label: Text(context.textos.maquetaBasarArticulo, key: const ValueKey('maqueta-pieza-tipo-articulo')),
              ),
            ],
            selected: {_libre},
            onSelectionChanged: (v) => setState(() => _libre = v.first),
          ),
          const SizedBox(height: 6),
          Text(
            _libre
                ? context.textos.maquetaPiezaNuevaAyuda
                : context.textos.maquetaBasadaAyuda,
            style: suave,
          ),
          const SizedBox(height: 12),
          if (_libre)
            DropdownButtonFormField<String>(
              key: const ValueKey('maqueta-pieza-categoria'),
              initialValue: _categoria,
              isExpanded: true,
              decoration: InputDecoration(labelText: context.textos.maquetaCategoria, errorText: errorTipo),
              items: [for (final c in widget.categorias) DropdownMenuItem(value: c, child: Text(c, overflow: TextOverflow.ellipsis))],
              onChanged: (v) => setState(() => _categoria = v),
            )
          else
            DropdownButtonFormField<String>(
              key: const ValueKey('maqueta-pieza-articulo'),
              initialValue: base?.id,
              isExpanded: true,
              decoration: InputDecoration(labelText: context.textos.maquetaArticuloInventario, errorText: errorTipo),
              items: [
                for (final a in widget.articulos)
                  DropdownMenuItem(
                    value: a.item.id,
                    child: Text('${a.item.nombre} · ${Dinero.formatear(a.item.precioCentavos)}', overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (v) => setState(() => _articulo = _buscarArticulo(v)),
            ),
          const SizedBox(height: 10),
          TextField(
            key: const ValueKey('maqueta-pieza-nombre'),
            controller: _nombre,
            maxLength: maxNombrePieza,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: _libre ? context.textos.maquetaNombre : context.textos.maquetaNombreOpcional,
              hintText: _libre ? context.textos.maquetaEjemploNombre : base?.nombre,
              errorText: errorNombre,
            ),
            onChanged: (_) => setState(() {}),
          ),
          TextField(
            key: const ValueKey('maqueta-pieza-precio'),
            controller: _precio,
            focusNode: _focoPrecio,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: context.textos.maquetaPrecioCotizacion,
              prefixText: r'$ ',
              hintText: '0,00',
              errorText: errorPrecio,
              suffixIcon: _precio.text.isEmpty
                  ? null
                  : IconButton(
                      key: const ValueKey('maqueta-pieza-limpiar-precio'),
                      tooltip: context.textos.maquetaBorrarPrecio,
                      icon: const Icon(Icons.clear),
                      onPressed: () => setState(_precio.clear),
                    ),
            ),
            onChanged: (_) => setState(() {}),
          ),
          if (_libre)
            TextField(
              key: const ValueKey('maqueta-pieza-tope'),
              controller: _tope,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: context.textos.maquetaTope,
                hintText: context.textos.maquetaTopeVacio,
                helperText: context.textos.maquetaTopeAyuda,
                errorText: errorTope,
              ),
              onChanged: (_) => setState(() {}),
            ),
          if (!_libre && base != null)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                key: const ValueKey('maqueta-pieza-usar-precio-catalogo'),
                onPressed: () => setState(() => _precio.text = Dinero.aTextoEditable(base.precioCentavos)),
                icon: const Icon(Icons.content_copy, size: 16),
                label: Text(context.textos.maquetaUsarPrecioCatalogo(Dinero.formatear(base.precioCentavos))),
              ),
            ),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(context.textos.botonCancelar)),
        FilledButton(
          key: const ValueKey('maqueta-pieza-guardar'),
          onPressed: _guardar,
          child: Text(context.textos.maquetaGuardarPieza),
        ),
      ],
    );
  }
}
