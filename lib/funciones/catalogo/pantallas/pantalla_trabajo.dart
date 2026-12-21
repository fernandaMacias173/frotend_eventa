import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/escritorio.dart';
import '../../../core/plataforma.dart';
import '../../../core/tema/colores_contexto.dart';
import '../../../core/tema/medidas.dart';
import '../../../core/utilidades/fechas.dart';
import '../../../core/utilidades/foto_jpeg.dart';
import '../../../datos/repositorios/portafolio_repositorio.dart';
import '../../../datos/servicios/imagenes_privadas.dart' show ErrorImagenPrivada;
import '../../../logica/portafolio.dart';
import '../widgets/miniatura_trabajo.dart';

/// Alta o edición de un trabajo del portafolio (DERCAS 12.2, v2.15): foto,
/// título breve, categoría y fecha opcional. Sin precio.
class PantallaTrabajo extends ConsumerStatefulWidget {
  const PantallaTrabajo({super.key, required this.categorias, this.trabajo});

  /// Categorías del negocio, sugeridas como atajo.
  final List<String> categorias;
  final TrabajoPortafolio? trabajo;

  @override
  ConsumerState<PantallaTrabajo> createState() => _PantallaTrabajoState();
}

class _PantallaTrabajoState extends ConsumerState<PantallaTrabajo> {
  final _formulario = GlobalKey<FormState>();
  late final _titulo = TextEditingController(text: widget.trabajo?.titulo ?? '');
  late final _categoria = TextEditingController(text: widget.trabajo?.categoria ?? '');
  late String _fecha = widget.trabajo?.fechaClave ?? '';
  Uint8List? _fotoNueva;
  var _guardando = false;
  String? _error;

  bool get _editando => widget.trabajo != null;

  @override
  void dispose() {
    _titulo.dispose();
    _categoria.dispose();
    super.dispose();
  }

  Future<void> _elegirFoto() async {
    try {
      // Se comprime antes de guardar (máx. 1280 px, calidad 80).
      final archivo = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1280,
        maxHeight: 1280,
        imageQuality: 80,
      );
      if (archivo == null) return;
      final original = await archivo.readAsBytes();
      // En la web el selector conserva PNG/WebP: se convierte a JPEG (v2.31).
      final bytes = kIsWeb ? await fotoComoJpeg(original) : original;
      setState(() {
        _fotoNueva = bytes;
        _error = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = kIsWeb
          ? 'No se pudo abrir esa imagen. Prueba con una foto JPG o PNG.'
          : 'No se pudo abrir la galería.');
    }
  }

  Future<void> _elegirFecha() async {
    final hoy = DateTime.now();
    final inicial = _fecha.isEmpty ? hoy : DateTime.tryParse(_fecha) ?? hoy;
    final dia = await showDatePicker(
      context: context,
      initialDate: inicial,
      firstDate: DateTime(hoy.year - 15),
      lastDate: DateTime(hoy.year + 2),
      helpText: 'Fecha del evento',
    );
    if (dia != null) setState(() => _fecha = Fechas.claveDeDia(dia));
  }

  Future<void> _guardar() async {
    if (!_formulario.currentState!.validate()) return;
    if (!_editando && _fotoNueva == null) {
      setState(() => _error = 'Elige la foto del trabajo.');
      return;
    }
    setState(() {
      _guardando = true;
      _error = null;
    });
    final repo = ref.read(proveedorPortafolioRepositorio);
    try {
      if (_editando) {
        await repo.actualizar(
          widget.trabajo!.copiar(titulo: _titulo.text, categoria: _categoria.text, fechaClave: _fecha),
          foto: _fotoNueva,
        );
      } else {
        await repo.agregar(foto: _fotoNueva!, titulo: _titulo.text, categoria: _categoria.text, fechaClave: _fecha);
      }
      if (mounted) Navigator.of(context).pop(_editando ? 'Trabajo actualizado.' : 'Trabajo guardado en tu portafolio.');
    } on ErrorImagenPrivada catch (e) {
      if (mounted) setState(() => _error = e.mensaje);
    } on StateError catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = ref.read(proveedorCapacidades).sincronizacion
            ? 'No se pudo guardar el trabajo. Revisa tu conexión e inténtalo de nuevo.'
            : 'No se pudo guardar en este teléfono. Revisa el espacio disponible.');
      }
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final escritorio = Escritorio.activo(context);
    final foto = _Foto(
      bytes: _fotoNueva,
      trabajo: widget.trabajo,
      alTocar: _guardando ? null : _elegirFoto,
      // En computadora la foto se ve completa, sin recortes.
      completa: escritorio,
    );
    final campos = <Widget>[
            TextFormField(
              key: const ValueKey('titulo-trabajo'),
              controller: _titulo,
              maxLength: PortafolioReglas.maxTitulo,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Título breve', hintText: 'Ej.: Boda en jardín, 120 invitados'),
              validator: PortafolioReglas.validarTitulo,
            ),
            const SizedBox(height: Medidas.espacioS),
            TextFormField(
              key: const ValueKey('categoria-trabajo'),
              controller: _categoria,
              maxLength: PortafolioReglas.maxCategoria,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Categoría', hintText: 'Ej.: Bodas'),
              validator: PortafolioReglas.validarCategoria,
            ),
            if (widget.categorias.isNotEmpty)
              Wrap(spacing: Medidas.espacioS, runSpacing: Medidas.espacioXs, children: [
                for (final c in widget.categorias)
                  ActionChip(label: Text(c), onPressed: () => setState(() => _categoria.text = c)),
              ]),
            const SizedBox(height: Medidas.espacioM),
            Text('Fecha del evento (opcional)', style: textos.titleSmall),
            const SizedBox(height: Medidas.espacioXs),
            Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  key: const ValueKey('fecha-trabajo'),
                  onPressed: _elegirFecha,
                  icon: const Icon(Icons.event_outlined),
                  label: Text(_fecha.isEmpty ? 'Elegir fecha' : Fechas.larga(_fecha)),
                ),
              ),
              if (_fecha.isNotEmpty)
                IconButton(
                  tooltip: 'Quitar fecha',
                  onPressed: () => setState(() => _fecha = ''),
                  icon: const Icon(Icons.close),
                ),
            ]),
            if (_error != null) ...[
              const SizedBox(height: Medidas.espacioM),
              Text(_error!, key: const ValueKey('error-trabajo'), style: textos.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.error)),
            ],
    ];
    return Scaffold(
      appBar: AppBar(title: Text(_editando ? 'Editar trabajo' : 'Nuevo trabajo')),
      body: Form(
        key: _formulario,
        child: escritorio
            // Computadora: foto a la izquierda en un recuadro equilibrado y
            // el formulario a la derecha.
            ? Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: Escritorio.anchoFormularioTrabajo),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Padding(
                      padding: const EdgeInsets.all(Medidas.espacioL),
                      child: SizedBox(
                        key: const ValueKey('trabajo-columna-foto'),
                        width: Escritorio.anchoFotoTrabajo,
                        child: foto,
                      ),
                    ),
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(0, Medidas.espacioL, Medidas.espacioL, Medidas.espacioL),
                        children: campos,
                      ),
                    ),
                  ]),
                ),
              )
            : ListView(
                padding: const EdgeInsets.all(Medidas.espacioM),
                children: [foto, const SizedBox(height: Medidas.espacioL), ...campos],
              ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Medidas.espacioM, Medidas.espacioS, Medidas.espacioM, Medidas.espacioM),
          child: FilledButton.icon(
            key: const ValueKey('guardar-trabajo'),
            onPressed: _guardando ? null : _guardar,
            icon: _guardando
                ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.save_outlined),
            label: const Text('Guardar'),
          ),
        ),
      ),
    );
  }
}

class _Foto extends StatelessWidget {
  const _Foto({required this.bytes, required this.trabajo, required this.alTocar, this.completa = false});

  /// Computadora: la foto se muestra entera (contain) en lugar de recortada.
  final bool completa;
  final Uint8List? bytes;
  final TrabajoPortafolio? trabajo;
  final VoidCallback? alTocar;

  @override
  Widget build(BuildContext context) {
    final Widget contenido;
    if (bytes != null) {
      contenido = Image.memory(bytes!, key: const ValueKey('foto-trabajo-elegida'), fit: completa ? BoxFit.contain : BoxFit.cover);
    } else if (trabajo != null) {
      contenido = LayoutBuilder(builder: (_, c) => MiniaturaTrabajo(trabajo: trabajo!, tam: c.maxWidth));
    } else {
      contenido = Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.add_photo_alternate_outlined, size: 40, color: context.colorTexto),
        const SizedBox(height: Medidas.espacioS),
        Text('Elegir foto del evento', style: Theme.of(context).textTheme.titleSmall),
      ]);
    }
    return Semantics(
      button: true,
      label: 'Elegir foto del trabajo',
      child: Material(
        color: context.colorSuave,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Medidas.radioTarjeta)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: const ValueKey('elegir-foto-trabajo'),
          onTap: alTocar,
          child: AspectRatio(aspectRatio: 4 / 3, child: contenido),
        ),
      ),
    );
  }
}
