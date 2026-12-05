// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/tema/colores.dart';
import '../../../core/utilidades/dinero.dart';
import '../../../core/utilidades/errores.dart';
import '../../../datos/modelos/item_inventario.dart';
import '../../../datos/repositorios/catalogo_repositorio.dart';
import '../../../datos/repositorios/logo_repositorio.dart';
import '../../../logica/catalogo.dart';
import '../../../logica/logo_negocio.dart';

/// Crear o editar un artículo/servicio. Devuelve un mensaje al cerrar.
class PantallaItem extends ConsumerStatefulWidget {
  const PantallaItem({super.key, required this.categorias, this.item});
  final List<String> categorias;
  final ItemInventario? item;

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
  late String _reglaCobro = widget.item?.reglaCobro ?? 'unidad';
  late String _control = widget.item?.control ?? 'ninguno';
  late bool _activo = widget.item?.activo ?? true;
  late String _fotoPath = widget.item?.fotoPath ?? '';
  XFile? _fotoNueva;
  Uint8List? _bytesFoto;
  bool _guardando = false;
  String? _error;

  bool get _editando => widget.item != null;

  /// La categoría actual se conserva aunque ya no esté en el perfil.
  List<String> get _opcionesCategoria => {
    ...widget.categorias,
    if (widget.item != null && widget.item!.categoria.isNotEmpty) widget.item!.categoria,
  }.toList();

  @override
  void dispose() {
    for (final c in [_nombre, _descripcion, _precio, _stock]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _elegirFoto() async {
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
      _mostrarError('No se pudo abrir la galería.');
    }
  }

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
        activo: _activo,
      );
      final resultado = _editando
          ? await repositorio.actualizar(item)
          : await repositorio.crear(item);
      if (!mounted) return;
      Navigator.of(context).pop(
        resultado == ResultadoEscritura.pendiente
            ? 'Guardado en el dispositivo. Se sincronizará al volver la conexión.'
            : _editando
            ? 'Cambios guardados.'
            : 'Artículo creado.',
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
        title: Text(_editando ? 'Editar artículo' : 'Nuevo artículo'),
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
                    _VistaFoto(bytes: _bytesFoto, url: _fotoPath),
                    TextButton.icon(
                      onPressed: _guardando ? null : _elegirFoto,
                      icon: const Icon(Icons.add_photo_alternate_outlined),
                      label: Text(
                        _bytesFoto != null || _fotoPath.isNotEmpty
                            ? 'Cambiar foto'
                            : 'Añadir foto (opcional)',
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
                        label: const Text('Quitar foto'),
                      ),
                    espacio,
                    TextFormField(
                      key: const ValueKey('item-nombre'),
                      controller: _nombre,
                      enabled: !_guardando,
                      maxLength: Catalogo.maxNombre,
                      textCapitalization: TextCapitalization.sentences,
                      validator: Catalogo.validarNombre,
                      decoration: const InputDecoration(labelText: 'Nombre'),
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
                      validator: Catalogo.validarDescripcion,
                      decoration: const InputDecoration(
                        labelText: 'Descripción (opcional)',
                      ),
                    ),
                    espacio,
                    DropdownButtonFormField<String>(
                      key: const ValueKey('item-categoria'),
                      initialValue: _categoria,
                      isExpanded: true,
                      onChanged: _guardando ? null : (v) => setState(() => _categoria = v),
                      validator: (v) => v == null ? 'Elige una categoría.' : null,
                      decoration: const InputDecoration(labelText: 'Categoría'),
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
                          ? 'Escribe un precio válido, por ejemplo 1.234,56'
                          : null,
                      decoration: const InputDecoration(
                        labelText: 'Precio unitario',
                        prefixText: r'$ ',
                        helperText: 'Usa coma para los centavos: 25,50',
                      ),
                    ),
                    espacio,
                    _Lista(
                      clave: 'item-regla',
                      etiqueta: 'Regla de cobro',
                      valor: _reglaCobro,
                      opciones: Catalogo.reglasCobro,
                      habilitado: !_guardando,
                      alCambiar: (v) => setState(() => _reglaCobro = v),
                    ),
                    espacio,
                    _Lista(
                      clave: 'item-control',
                      etiqueta: 'Capacidad disponible',
                      valor: _control,
                      opciones: Catalogo.controles,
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
                        validator: Catalogo.validarStock,
                        decoration: const InputDecoration(
                          labelText: 'Unidades en stock',
                        ),
                      ),
                    ],
                    espacio,
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Activo'),
                      subtitle: const Text('Los inactivos no aparecen en el cotizador.'),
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
                      child: Text(_guardando ? 'Guardando…' : 'Guardar'),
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
    const icono = Icon(Icons.inventory_2_outlined, size: 48, color: ColoresEventa.primario);
    return Center(
      child: Container(
        width: 160,
        height: 160,
        decoration: BoxDecoration(
          color: ColoresEventa.fondo,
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
