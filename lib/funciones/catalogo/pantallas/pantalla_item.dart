// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/tema/colores.dart';
import '../../../core/tema/colores_contexto.dart';
import '../../../core/utilidades/dinero.dart';
import '../../../core/utilidades/errores.dart';
import '../../../datos/modelos/item_inventario.dart';
import '../../../datos/repositorios/catalogo_repositorio.dart';
import '../../../datos/repositorios/logo_repositorio.dart';
import '../../../logica/catalogo.dart';
import '../../../logica/logo_negocio.dart';
import '../../../logica/modalidad_cobro.dart';
import '../../../logica/perfil_rubro.dart';
import '../../../core/textos_app.dart';
import '../textos_catalogo.dart';
import '../../cotizador/textos_cotizador.dart';

/// Crear o editar un artículo/servicio. Devuelve un mensaje al cerrar.
class PantallaItem extends ConsumerStatefulWidget {
  const PantallaItem({
    super.key,
    required this.categorias,
    this.item,
    this.rubro = '',
  });
  final List<String> categorias;
  final ItemInventario? item;

  /// `Negocios/{uid}.rubro`: decide qué modalidades de cobro se ofrecen.
  final String rubro;

  @override
  ConsumerState<PantallaItem> createState() => _PantallaItemState();
}

class _PantallaItemState extends ConsumerState<PantallaItem> {
  final _formulario = GlobalKey<FormState>();
  late final _nombre = TextEditingController(text: widget.item?.nombre);
  late final _descripcion = TextEditingController(text: widget.item?.descripcion);
  late final _precio = TextEditingController(
    text: widget.item == null ? '' : Dinero.aTextoEditable(widget.item!.precioCentavos),
  );
  late final _stock = TextEditingController(
    text: widget.item?.stockTotal?.toString() ?? '',
  );
  late String? _categoria = widget.item?.categoria;
  late String _reglaCobro =
      widget.item?.reglaCobro ?? ModalidadCobro.porDefecto;
  late final PerfilCobro _perfil = ModalidadCobro.perfilDe(widget.rubro);
  late String _control = widget.item?.control ?? 'ninguno';
  late bool _activo = widget.item?.activo ?? true;
  late String _fotoPath = widget.item?.fotoPath ?? '';
  XFile? _fotoNueva;
  Uint8List? _bytesFoto;

  /// Fotos 2 y 3 de un Combo (v2.26): ya subidas (url) o nuevas (bytes).
  late final List<_FotoExtra> _extras = [
    for (final u in widget.item?.fotosExtra ?? const <String>[]) _FotoExtra(url: u),
  ];
  bool get _esCombo => Catalogo.esCombo(_categoria ?? '');
  bool get _hayPrincipal => _bytesFoto != null || _fotoPath.isNotEmpty;
  int get _totalFotos => (_hayPrincipal ? 1 : 0) + _extras.length;
  bool _guardando = false;
  String? _error;

  bool get _editando => widget.item != null;

  /// La categoría actual se conserva aunque ya no esté en el perfil.
  /// "Combos" está siempre disponible, en cualquier rubro (v2.26).
  List<String> get _opcionesCategoria => {
    ...widget.categorias,
    if (widget.item != null && widget.item!.categoria.isNotEmpty) widget.item!.categoria,
    if (!widget.categorias.any(Catalogo.esCombo)) 'Combos',
  }.toList();

  @override
  void dispose() {
    for (final c in [_nombre, _descripcion, _precio, _stock]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _elegirFoto() async {
    final sinGaleria = context.textos.noAbreGaleria;
    try {
      final archivo = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );
      if (archivo == null) return;
      final bytes = await archivo.readAsBytes();
      setState(() {
        _fotoNueva = archivo;
        _bytesFoto = bytes;
        _error = null;
      });
    } catch (_) {
      _mostrarError(sinGaleria);
    }
  }

  /// Combos: elige varias fotos a la vez hasta completar 3 (v2.26).
  Future<void> _elegirFotosCombo() async {
    final libres = Catalogo.maxFotosCombo - _totalFotos;
    if (libres <= 0) return;
    try {
      final archivos = libres == 1
          ? [?await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1024, maxHeight: 1024, imageQuality: 80)]
          : await ImagePicker().pickMultiImage(maxWidth: 1024, maxHeight: 1024, imageQuality: 80, limit: libres);
      if (archivos.isEmpty) return;
      final nuevas = <_FotoExtra>[
        for (final a in archivos.take(libres)) _FotoExtra(bytes: await a.readAsBytes(), nombre: a.name),
      ];
      if (!mounted) return;
      final quedan = libres - nuevas.length;
      setState(() {
        if (!_hayPrincipal) {
          final p = nuevas.removeAt(0);
          _bytesFoto = p.bytes;
          _fotoNueva = XFile.fromData(p.bytes!, name: p.nombre);
        }
        _extras.addAll(nuevas);
        _error = null;
      });
      if (archivos.length > libres) {
        _mostrarError(context.textos.comboMaxFotos('${Catalogo.maxFotosCombo}'));
      } else if (quedan > 0) {
        // Si la galería solo dejó elegir una, se pueden ir sumando de a una.
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(
            content: Text(quedan == 1 ? context.textos.fotoAgregadaUna : context.textos.fotoAgregadaVarias('$quedan')),
          ));
      }
    } catch (_) {
      _mostrarError(context.textos.noAbreGaleria);
    }
  }

  /// Quita la foto [indice] del collage (0 = principal; la siguiente ocupa su lugar).
  void _quitarFotoCombo(int indice) => setState(() {
    if (indice == 0 && _hayPrincipal) {
      _bytesFoto = null;
      _fotoNueva = null;
      _fotoPath = '';
      if (_extras.isNotEmpty) {
        final p = _extras.removeAt(0);
        _fotoPath = p.url;
        _bytesFoto = p.bytes;
        _fotoNueva = p.bytes == null ? null : XFile.fromData(p.bytes!, name: p.nombre);
      }
    } else {
      _extras.removeAt(_hayPrincipal ? indice - 1 : indice);
    }
  });

  /// Error visible en el formulario y en un SnackBar.
  void _mostrarError(String mensaje) {
    if (!mounted) return;
    setState(() => _error = mensaje);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(mensaje)));
  }

  Future<void> _guardar() async {
    if (!_formulario.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _guardando = true;
      _error = null;
    });
    final repositorio = ref.read(proveedorCatalogoRepositorio);
    try {
      var foto = _fotoPath;
      if (_bytesFoto != null) {
        // Subir la foto requiere conexión (DERCAS 16); si falla, no se guarda.
        foto = await ref.read(proveedorLogoRepositorio).subir(
          bytes: _bytesFoto!,
          nombre: _fotoNueva!.name,
          destino: LogoNegocio.catalogo,
        );
      }
      // Solo un Combo guarda fotos extra; si dejó de serlo, se quitan.
      final extras = <String>[];
      if (_esCombo) {
        for (final f in _extras.take(Catalogo.maxFotosCombo - 1)) {
          extras.add(f.bytes == null
              ? f.url
              : await ref.read(proveedorLogoRepositorio).subir(
                  bytes: f.bytes!,
                  nombre: f.nombre,
                  destino: LogoNegocio.catalogo,
                ));
        }
      }
      // Sin principal, la primera extra pasa a ser la principal.
      if (foto.isEmpty && extras.isNotEmpty) foto = extras.removeAt(0);
      final item = ItemInventario(
        id: widget.item?.id ?? repositorio.nuevoId(),
        nombre: _nombre.text,
        descripcion: _descripcion.text,
        categoria: _categoria!,
        precioCentavos: Dinero.aCentavos(_precio.text)!,
        reglaCobro: _reglaCobro,
        control: _control,
        stockTotal: _control == 'stock' ? int.parse(_stock.text.trim()) : null,
        descuentosVolumen: widget.item?.descuentosVolumen ?? const [],
        fotoPath: foto,
        fotosExtra: extras,
        activo: _activo,
      );
      final resultado = _editando
          ? await repositorio.actualizar(item)
          : await repositorio.crear(item);
      if (!mounted) return;
      Navigator.of(context).pop(
        resultado == ResultadoEscritura.pendiente
            ? context.textos.guardadoDispositivo
            : _editando
            ? context.textos.cambiosGuardados
            : context.textos.articuloCreado,
      );
    } on LogoException catch (fallo) {
      _mostrarError(fallo.mensaje);
    } catch (fallo) {
      _mostrarError(ErroresApp.mensajeFirebase(fallo));
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final espacio = const SizedBox(height: 16);
    return Scaffold(
      appBar: AppBar(
        title: Text(_editando ? context.textos.editarArticulo : context.textos.nuevoArticulo),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Form(
                key: _formulario,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_esCombo) ...[
                      _EditorCollage(
                        fotos: [
                          if (_hayPrincipal) _FotoExtra(url: _fotoPath, bytes: _bytesFoto),
                          ..._extras,
                        ],
                        habilitado: !_guardando,
                        alQuitar: _quitarFotoCombo,
                        alAgregar: _guardando || _totalFotos >= Catalogo.maxFotosCombo ? null : _elegirFotosCombo,
                      ),
                      const SizedBox(height: 8),
                      FilledButton.tonalIcon(
                        key: const ValueKey('item-fotos-combo'),
                        onPressed: _guardando || _totalFotos >= Catalogo.maxFotosCombo ? null : _elegirFotosCombo,
                        icon: const Icon(Icons.add_photo_alternate_outlined),
                        label: Text(_totalFotos == 0
                            ? context.textos.agregarFotosHasta('${Catalogo.maxFotosCombo}')
                            : _totalFotos >= Catalogo.maxFotosCombo
                                ? context.textos.comboCompleto('${Catalogo.maxFotosCombo}')
                                : context.textos.agregarOtraFoto('$_totalFotos', '${Catalogo.maxFotosCombo}')),
                      ),
                    ] else ...[
                    if (_extras.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          context.textos.soloCombosVariasFotos,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    _VistaFoto(bytes: _bytesFoto, url: _fotoPath),
                    TextButton.icon(
                      onPressed: _guardando ? null : _elegirFoto,
                      icon: const Icon(Icons.add_photo_alternate_outlined),
                      label: Text(
                        _bytesFoto != null || _fotoPath.isNotEmpty
                            ? context.textos.cambiarFoto
                            : context.textos.anadirFotoOpcional,
                      ),
                    ),
                    if (_bytesFoto != null || _fotoPath.isNotEmpty)
                      TextButton.icon(
                        onPressed: _guardando
                            ? null
                            : () => setState(() {
                                _bytesFoto = null;
                                _fotoNueva = null;
                                _fotoPath = '';
                              }),
                        icon: const Icon(Icons.hide_image_outlined),
                        label: Text(context.textos.quitarFoto),
                      ),
                    ],
                    espacio,
                    TextFormField(
                      key: const ValueKey('item-nombre'),
                      controller: _nombre,
                      enabled: !_guardando,
                      maxLength: Catalogo.maxNombre,
                      textCapitalization: TextCapitalization.sentences,
                      validator: (v) => validarNombreArticulo(context.textos, v),
                      decoration: InputDecoration(labelText: context.textos.nombreEtiqueta),
                    ),
                    espacio,
                    TextFormField(
                      key: const ValueKey('item-descripcion'),
                      controller: _descripcion,
                      enabled: !_guardando,
                      maxLength: Catalogo.maxDescripcion,
                      minLines: 2,
                      maxLines: 4,
                      textCapitalization: TextCapitalization.sentences,
                      validator: (v) => validarDescripcionArticulo(context.textos, v),
                      decoration: InputDecoration(
                        labelText: context.textos.descripcionOpcional,
                      ),
                    ),
                    espacio,
                    DropdownButtonFormField<String>(
                      key: const ValueKey('item-categoria'),
                      initialValue: _categoria,
                      isExpanded: true,
                      onChanged: _guardando ? null : (v) => setState(() => _categoria = v),
                      validator: (v) => v == null ? context.textos.eligeCategoria : null,
                      decoration: InputDecoration(labelText: context.textos.categoriaEtiqueta),
                      items: [
                        for (final c in _opcionesCategoria)
                          DropdownMenuItem(value: c, child: Text(c)),
                      ],
                    ),
                    espacio,
                    TextFormField(
                      key: const ValueKey('item-precio'),
                      controller: _precio,
                      enabled: !_guardando,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                      ],
                      validator: (v) => Dinero.aCentavos(v ?? '') == null
                          ? context.textos.precioInvalido
                          : null,
                      decoration: InputDecoration(
                        labelText: context.textos.precioUnitario,
                        prefixText: r'$ ',
                        helperText: context.textos.precioAyuda,
                      ),
                    ),
                    espacio,
                    _SelectorCobro(
                      perfil: _perfil,
                      rubro: widget.rubro,
                      valor: _reglaCobro,
                      habilitado: !_guardando,
                      alCambiar: (v) => setState(() => _reglaCobro = v),
                    ),
                    espacio,
                    _Lista(
                      clave: 'item-control',
                      etiqueta: context.textos.capacidadDisponible,
                      valor: _control,
                      opciones: {for (final k in Catalogo.controles.keys) k: controlCapacidad(context.textos, k)},
                      habilitado: !_guardando,
                      alCambiar: (v) => setState(() => _control = v),
                    ),
                    if (_control == 'stock') ...[
                      espacio,
                      TextFormField(
                        key: const ValueKey('item-stock'),
                        controller: _stock,
                        enabled: !_guardando,
                        keyboardType: TextInputType.number,
                        validator: (v) => validarStockArticulo(context.textos, v),
                        decoration: InputDecoration(
                          labelText: context.textos.unidadesStock,
                        ),
                      ),
                    ],
                    espacio,
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(context.textos.activo),
                      subtitle: Text(context.textos.inactivosAyuda),
                      value: _activo,
                      onChanged: _guardando ? null : (v) => setState(() => _activo = v),
                    ),
                    if (_error != null) ...[
                      espacio,
                      Semantics(liveRegion: true, child: Text(_error!)),
                    ],
                    espacio,
                    ElevatedButton(
                      key: const ValueKey('guardar-item'),
                      onPressed: _guardando ? null : _guardar,
                      child: Text(_guardando ? context.textos.perfilGuardando : context.textos.botonGuardar),
                    ),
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

/// Modalidad de cobro según el rubro (DERCAS v2.9): consumo ve solo
/// unidad/paquete; alquiler elige por evento, por día o por hora.
class _SelectorCobro extends StatelessWidget {
  const _SelectorCobro({
    required this.perfil,
    required this.rubro,
    required this.valor,
    required this.habilitado,
    required this.alCambiar,
  });
  final PerfilCobro perfil;

  /// Rubro del negocio: nombra las modalidades (v2.18).
  final String rubro;
  final String valor;
  final bool habilitado;
  final ValueChanged<String> alCambiar;

  static IconData _icono(String regla) => switch (regla) {
    'dia' => Icons.date_range_outlined,
    'hora' => Icons.schedule,
    'paquete' => Icons.inventory_2_outlined,
    _ => Icons.sell_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final ayuda = perfil == PerfilCobro.alquiler
        ? context.textos.ayudaCobroAlquiler
        : context.textos.ayudaCobroFijo;
    return Column(
      key: const ValueKey('item-regla'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.textos.comoCobras, style: textos.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final r in PerfilRubro.modalidades(rubro, actual: valor))
              ChoiceChip(
                key: ValueKey('regla-$r'),
                avatar: Icon(_icono(r), size: 18),
                showCheckmark: false,
                label: Text(modalidadRubro(context.textos, r, rubro)),
                selected: valor == r,
                onSelected: habilitado ? (_) => alCambiar(r) : null,
                selectedColor: ColoresEventa.secundario,
              ),
          ],
        ),
        const SizedBox(height: 6),
        Text(ayuda, style: textos.bodyMedium),
      ],
    );
  }
}

class _Lista extends StatelessWidget {
  const _Lista({
    required this.clave,
    required this.etiqueta,
    required this.valor,
    required this.opciones,
    required this.habilitado,
    required this.alCambiar,
  });
  final String clave;
  final String etiqueta;
  final String valor;
  final Map<String, String> opciones;
  final bool habilitado;
  final ValueChanged<String> alCambiar;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<String>(
    key: ValueKey(clave),
    initialValue: valor,
    isExpanded: true,
    onChanged: habilitado ? (v) => alCambiar(v!) : null,
    decoration: InputDecoration(labelText: etiqueta),
    items: [
      for (final e in opciones.entries)
        DropdownMenuItem(value: e.key, child: Text(e.value)),
    ],
  );
}

class _VistaFoto extends StatelessWidget {
  const _VistaFoto({required this.bytes, required this.url});
  final Uint8List? bytes;
  final String url;

  @override
  Widget build(BuildContext context) {
    final icono = Icon(Icons.inventory_2_outlined, size: 48, color: context.colorTexto);
    return Center(
      child: Container(
        width: 160,
        height: 160,
        decoration: BoxDecoration(
          color: context.colorSuave,
          borderRadius: BorderRadius.circular(16),
        ),
        clipBehavior: Clip.antiAlias,
        child: bytes != null
            ? Image.memory(bytes!, fit: BoxFit.cover)
            : url.startsWith('https://')
            ? Image.network(url, fit: BoxFit.cover, errorBuilder: (_, _, _) => icono)
            : icono,
      ),
    );
  }
}

/// Foto de un Combo en edición: ya guardada ([url]) o recién elegida ([bytes]).
class _FotoExtra {
  const _FotoExtra({this.url = '', this.bytes, this.nombre = 'foto.jpg'});
  final String url;
  final Uint8List? bytes;
  final String nombre;
}

/// Collage editable de un Combo: hasta 3 miniaturas, cada una con "quitar".
class _EditorCollage extends StatelessWidget {
  const _EditorCollage({required this.fotos, required this.habilitado, required this.alQuitar, this.alAgregar});
  final List<_FotoExtra> fotos;
  final bool habilitado;
  final ValueChanged<int> alQuitar;

  /// Toque en un hueco libre: agrega fotos (null si ya hay 3).
  final VoidCallback? alAgregar;

  /// Hueco libre con "+": se puede tocar para sumar otra foto.
  Widget _hueco(BuildContext context, int i) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: AspectRatio(
          aspectRatio: 1,
          child: Material(
            color: context.colorSuave,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              key: ValueKey('hueco-foto-$i'),
              borderRadius: BorderRadius.circular(12),
              onTap: alAgregar,
              child: Icon(Icons.add_photo_alternate_outlined, color: context.colorTexto),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Row(
      key: const ValueKey('item-collage'),
      children: [
        for (var i = 0; i < fotos.length; i++)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: AspectRatio(
                aspectRatio: 1,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: fotos[i].bytes != null
                          ? Image.memory(fotos[i].bytes!, fit: BoxFit.cover)
                          : Image.network(fotos[i].url, fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => ColoredBox(color: context.colorSuave)),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: IconButton.filledTonal(
                        key: ValueKey('quitar-foto-$i'),
                        tooltip: context.textos.quitarFoto,
                        visualDensity: VisualDensity.compact,
                        onPressed: habilitado ? () => alQuitar(i) : null,
                        icon: const Icon(Icons.close, size: 18),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        for (var i = fotos.length; i < Catalogo.maxFotosCombo; i++) Expanded(child: _hueco(context, i)),
      ],
    );
  }
}
