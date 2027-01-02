// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/tema/colores.dart';
import '../../../core/textos_app.dart';
import '../../../core/utilidades/dinero.dart';
import '../../../l10n/textos.dart';
import '../../../logica/maqueta/adorno_maqueta.dart';
import '../../../logica/maqueta/dibujo_sugerido.dart';
import '../maqueta_controlador.dart';
import 'dibujos_maqueta.dart';
import 'vista_articulo.dart';

/// Configuración elegida en el diálogo de un adorno rápido (12.7, v2.36).
typedef ConfigAdorno = ({
  TipoAdorno tipo,
  List<ColorAdorno> colores,
  ModoAdorno modo,
  String? inventarioId,
  int? precioCentavos,
  bool conLazo,
});

String nombreTipoAdorno(Textos t, TipoAdorno tipo) => switch (tipo) {
      TipoAdorno.ramo => t.adornoRamo,
      TipoAdorno.racimoGlobos => t.adornoRacimo,
      TipoAdorno.columnaGlobos => t.adornoColumna,
      TipoAdorno.guirnaldaGlobos => t.adornoGuirnalda,
      TipoAdorno.lazo => t.adornoLazo,
    };

String nombreColorAdorno(Textos t, ColorAdorno c) => switch (c) {
      ColorAdorno.azulNoche => t.colorAzulNoche,
      ColorAdorno.lila => t.colorLila,
      ColorAdorno.menta => t.colorMenta,
      ColorAdorno.ambar => t.colorAmbar,
      ColorAdorno.coral => t.colorCoral,
      ColorAdorno.blanco => t.colorBlanco,
    };

/// Hoja para elegir tipo, colores y cómo cuenta el adorno. Null si se cierra.
Future<ConfigAdorno?> pedirAdorno(BuildContext context, MaquetaControlador controlador) =>
    showModalBottomSheet<ConfigAdorno>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _DialogoAdorno(articulos: controlador.delCatalogo),
    );

class _DialogoAdorno extends StatefulWidget {
  const _DialogoAdorno({required this.articulos});
  final List<ArticuloMaqueta> articulos;

  @override
  State<_DialogoAdorno> createState() => _DialogoAdornoState();
}

class _DialogoAdornoState extends State<_DialogoAdorno> {
  var _tipo = TipoAdorno.racimoGlobos;
  var _colores = <ColorAdorno>[ColorAdorno.lila, ColorAdorno.blanco];
  var _modo = ModoAdorno.visual;
  var _conLazo = false;

  bool get _admiteLazo => tiposConLazo.contains(_tipo);
  String? _articulo;
  final _precio = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _precio.dispose();
    super.dispose();
  }

  void _alternarColor(ColorAdorno c) => setState(() {
        _error = null;
        if (_colores.contains(c)) {
          _colores = [for (final o in _colores) if (o != c) o];
        } else {
          // Máximo dos: el más antiguo sale.
          _colores = [..._colores.length == 2 ? _colores.sublist(1) : _colores, c];
        }
      });

  void _colocar(Textos t) {
    final precio = _modo == ModoAdorno.estimado ? Dinero.aCentavos(_precio.text) : null;
    final falta = AdornoMaqueta.validar(colores: _colores, modo: _modo, inventarioId: _articulo, precioCentavos: precio);
    if (falta != null) {
      setState(() => _error = switch (falta) {
            'colores' => t.adornoFaltaColor,
            'articulo' => t.adornoFaltaArticulo,
            _ => t.adornoFaltaPrecio,
          });
      return;
    }
    Navigator.pop<ConfigAdorno>(context, (
      tipo: _tipo,
      colores: _colores,
      modo: _modo,
      inventarioId: _modo == ModoAdorno.enlazado ? _articulo : null,
      precioCentavos: precio,
      conLazo: _conLazo && _admiteLazo,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.textos;
    final estilo = Theme.of(context).textTheme;
    final dibujo = dibujoDeAdorno[_tipo]!;
    Widget titulo(String texto) => Padding(
          padding: const EdgeInsets.only(top: 14, bottom: 6),
          child: Text(texto, style: estilo.titleSmall),
        );
    return SafeArea(
      child: SingleChildScrollView(
        key: const ValueKey('hoja-adorno'),
        padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(t.adornoNuevo, style: estilo.titleLarge),
          const SizedBox(height: 8),
          // Vista previa con los colores elegidos.
          Center(
            child: SizedBox(
              height: 96,
              child: AspectRatio(
                aspectRatio: proporcionDibujo[dibujo] ?? 1,
                child: CustomPaint(
                  key: const ValueKey('adorno-vista'),
                  painter: PintorElemento(dibujo,
                      tonos: [for (final c in _colores) colorDeAdorno(c)], conLazo: _conLazo && _admiteLazo),
                ),
              ),
            ),
          ),
          titulo(t.adornoTipo),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final tipo in TipoAdorno.values)
              ChoiceChip(
                key: ValueKey('adorno-tipo-${tipo.name}'),
                label: Text(nombreTipoAdorno(t, tipo)),
                selected: _tipo == tipo,
                selectedColor: ColoresEventa.secundario,
                onSelected: (_) => setState(() => _tipo = tipo),
              ),
          ]),
          // Adorno armado (v2.37): ramo con lazo, o globos con lazo.
          if (_admiteLazo)
            CheckboxListTile(
              key: const ValueKey('adorno-con-lazo'),
              contentPadding: EdgeInsets.zero,
              value: _conLazo,
              onChanged: (v) => setState(() => _conLazo = v ?? false),
              title: Text(t.adornoConLazo),
              subtitle: Text(t.adornoConLazoAyuda),
            ),
          titulo(t.adornoColores),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final c in ColorAdorno.values)
              FilterChip(
                key: ValueKey('adorno-color-${c.name}'),
                avatar: CircleAvatar(
                  backgroundColor: colorDeAdorno(c),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: ColoresEventa.primario.withValues(alpha: .3)),
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
                label: Text(nombreColorAdorno(t, c)),
                selected: _colores.contains(c),
                selectedColor: ColoresEventa.secundario,
                checkmarkColor: ColoresEventa.primario,
                onSelected: (_) => _alternarColor(c),
              ),
          ]),
          titulo(t.adornoModo),
          for (final (modo, nombre, ayuda) in [
            (ModoAdorno.visual, t.adornoModoVisual, t.adornoModoVisualAyuda),
            (ModoAdorno.enlazado, t.adornoModoEnlazado, t.adornoModoEnlazadoAyuda),
            (ModoAdorno.estimado, t.adornoModoEstimado, t.adornoModoEstimadoAyuda),
          ])
            ListTile(
              key: ValueKey('adorno-modo-${modo.name}'),
              contentPadding: EdgeInsets.zero,
              selected: _modo == modo,
              leading: Icon(_modo == modo ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                  color: ColoresEventa.primario),
              onTap: () => setState(() {
                _modo = modo;
                _error = null;
              }),
              title: Text(nombre),
              subtitle: Text(ayuda),
            ),
          if (_modo == ModoAdorno.enlazado)
            widget.articulos.isEmpty
                ? Text(t.adornoSinArticulos, style: estilo.bodySmall)
                : DropdownButtonFormField<String>(
                    key: const ValueKey('adorno-articulo'),
                    initialValue: _articulo,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: t.adornoArticulo),
                    items: [
                      for (final a in widget.articulos)
                        DropdownMenuItem(
                          value: a.item.id,
                          child: Text('${a.item.nombre} · ${Dinero.formatear(a.item.precioCentavos)}', overflow: TextOverflow.ellipsis),
                        ),
                    ],
                    onChanged: (v) => setState(() {
                      _articulo = v;
                      _error = null;
                    }),
                  ),
          if (_modo == ModoAdorno.estimado)
            TextField(
              key: const ValueKey('adorno-precio'),
              controller: _precio,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: t.adornoPrecio, prefixText: r'$ '),
              onChanged: (_) => setState(() => _error = null),
            ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Semantics(
                liveRegion: true,
                child: Text(_error!, key: const ValueKey('adorno-error'), style: estilo.bodySmall?.copyWith(color: ColoresEventa.coral)),
              ),
            ),
          const SizedBox(height: 16),
          FilledButton.icon(
            key: const ValueKey('adorno-colocar'),
            onPressed: () => _colocar(t),
            icon: const Icon(Icons.add),
            label: Text(t.adornoColocar),
          ),
        ]),
      ),
    );
  }
}
