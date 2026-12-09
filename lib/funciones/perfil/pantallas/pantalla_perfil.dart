// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../datos/repositorios/catalogo_repositorio.dart';
import '../../../datos/repositorios/logo_repositorio.dart';
import '../../../datos/repositorios/perfil_repositorio.dart';
import '../../../logica/perfil_rubro.dart';
import '../../../logica/rubros.dart';
import '../../../logica/validacion_perfil.dart';
import '../controlador_perfil.dart';
import '../widgets/editor_categorias.dart';
import '../widgets/estado_perfil.dart';
import '../widgets/selector_rubro.dart';
import '../widgets/tarjeta_logo.dart';

class PantallaPerfil extends ConsumerStatefulWidget {
  const PantallaPerfil({super.key});

  @override
  ConsumerState<PantallaPerfil> createState() => _PantallaPerfilState();
}

class _PantallaPerfilState extends ConsumerState<PantallaPerfil> {
  late final ControladorPerfil _controlador;
  final _formulario = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _telefono = TextEditingController();
  final _limite = TextEditingController();
  final List<TextEditingController> _clausulas = [];
  final _rubroPersonalizado = TextEditingController();
  String? _rubro;
  final List<String> _categorias = [];

  @override
  void initState() {
    super.initState();
    _controlador = ControladorPerfil(
      ref.read(proveedorPerfilRepositorio),
      logos: ref.read(proveedorLogoRepositorio),
    );
    _cargar();
  }

  Future<void> _elegirLogo() async {
    try {
      // Redimensionado en el dispositivo para respetar el límite de 500 KB.
      final archivo = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );
      if (archivo == null) return;
      final bytes = await archivo.readAsBytes();
      final correcto = await _controlador.subirLogo(bytes, archivo.name);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            correcto
                ? 'Logo actualizado.'
                : _controlador.errorLogo ?? 'No se pudo actualizar el logo.',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo abrir la galería.')),
      );
    }
  }

  Future<void> _cargar() async {
    await _controlador.cargar();
    if (!mounted) return;
    final negocio = _controlador.negocio;
    if (negocio != null && _controlador.error == null) {
      _nombre.text = negocio.nombre;
      _telefono.text = negocio.telefono;
      _limite.text = negocio.limiteProduccionDiario.toString();
      _rubro = Rubros.opcionDe(negocio.rubro);
      _rubroPersonalizado.text = _rubro == Rubros.otro ? negocio.rubro : '';
      _categorias
        ..clear()
        ..addAll(negocio.categorias);
      for (final campo in _clausulas) {
        campo.dispose();
      }
      _clausulas.clear();
      _clausulas.addAll(
        negocio.clausulas.map((texto) => TextEditingController(text: texto)),
      );
    }
    setState(() {});
  }

  @override
  void dispose() {
    _controlador.dispose();
    _rubroPersonalizado.dispose();
    for (final campo in [_nombre, _telefono, _limite, ..._clausulas]) {
      campo.dispose();
    }
    super.dispose();
  }

  /// Categorías que usan los artículos del catálogo. Si no se pueden leer,
  /// se tratan todas las actuales como usadas: así no se quita ninguna.
  Future<Set<String>> _categoriasEnUso() async {
    try {
      final items = await ref.read(proveedorCatalogoRepositorio).observar().first.timeout(const Duration(seconds: 4));
      return {for (final i in items) i.categoria};
    } catch (_) {
      return _categorias.toSet();
    }
  }

  /// Al elegir otro rubro se aplican sus categorías sugeridas (v2.18). Se
  /// guardan con el botón "Guardar", junto con el rubro.
  Future<void> _cambiarRubro(String? valor) async {
    if (valor == _rubro) return;
    setState(() => _rubro = valor);
    if (valor == null) return;
    final enUso = await _categoriasEnUso();
    if (!mounted || _rubro != valor) return;
    final nuevas = Rubros.alCambiarRubro(
      _categorias,
      SelectorRubro.resolver(valor, _rubroPersonalizado),
      enUso: enUso,
    );
    setState(() => _categorias
      ..clear()
      ..addAll(nuevas));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(
        content: Text('Categorías del rubro aplicadas. Revísalas y toca Guardar.'),
      ));
  }

  Future<void> _guardar() async {
    if (!_formulario.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final correcto = await _controlador.guardar(
      CambiosPerfil(
        nombre: _nombre.text,
        telefono: _telefono.text,
        clausulas: _clausulas.map((campo) => campo.text).toList(),
        limiteProduccionDiario: int.parse(_limite.text.trim()),
        rubro: SelectorRubro.resolver(_rubro, _rubroPersonalizado),
        categorias: _categorias,
      ),
    );
    if (!mounted || !correcto) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Perfil guardado.')));
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _controlador,
    builder: (context, _) {
      if (_controlador.cargando) {
        return const Center(child: CircularProgressIndicator());
      }
      final negocio = _controlador.negocio;
      if (negocio == null) {
        return EstadoPerfil(
          mensaje: _controlador.error ?? 'No encontramos el perfil de tu negocio. No se creará uno automáticamente.',
          reintentar: _cargar,
        );
      }
      if (negocio.estado != 'activo') {
        return const EstadoPerfil(
          mensaje: 'Tu negocio está suspendido. No puedes editar el perfil.',
        );
      }
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Form(
              key: _formulario,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Perfil del negocio',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Actualiza tus datos y las condiciones de tus servicios.',
                  ),
                  const SizedBox(height: 24),
                  // Logo comercial del negocio (marca blanca); el logo de
                  // EventaFlex de la cabecera no cambia nunca.
                  TarjetaLogo(
                    logoPath: negocio.logoPath,
                    subiendo: _controlador.subiendoLogo,
                    error: _controlador.errorLogo,
                    alElegir: _controlador.guardando ? null : _elegirLogo,
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    key: const ValueKey('perfil-nombre'),
                    controller: _nombre,
                    enabled: !_controlador.guardando,
                    validator: ValidacionPerfil.obligatorio,
                    decoration: const InputDecoration(
                      labelText: 'Nombre del negocio',
                    ),
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    key: const ValueKey('perfil-telefono'),
                    controller: _telefono,
                    enabled: !_controlador.guardando,
                    validator: ValidacionPerfil.obligatorio,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Teléfono del negocio',
                    ),
                  ),
                  const SizedBox(height: 24),
                  SelectorRubro(
                    opcion: _rubro,
                    personalizado: _rubroPersonalizado,
                    habilitado: !_controlador.guardando,
                    alCambiar: _cambiarRubro,
                  ),
                  const SizedBox(height: 24),
                  // El nombre del límite cambia al instante con el rubro elegido.
                  Builder(builder: (context) {
                    final limite = PerfilRubro.limiteProduccion(
                      SelectorRubro.resolver(_rubro, _rubroPersonalizado),
                    );
                    return TextFormField(
                      key: const ValueKey('perfil-limite'),
                      controller: _limite,
                      enabled: !_controlador.guardando,
                      validator: ValidacionPerfil.limite,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: limite.etiqueta,
                        helperText: '${limite.ayuda} 0 si no aplica un límite.',
                        helperMaxLines: 3,
                      ),
                    );
                  }),
                  const SizedBox(height: 24),
                  EditorCategorias(
                    categorias: _categorias,
                    rubro: SelectorRubro.resolver(_rubro, _rubroPersonalizado),
                    habilitado: !_controlador.guardando,
                    alCambiar: () => setState(() {}),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Cláusulas de garantía',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  if (_clausulas.isEmpty)
                    const Text('Aún no has añadido cláusulas.'),
                  for (var i = 0; i < _clausulas.length; i++) ...[
                    const SizedBox(height: 16),
                    TextFormField(
                      key: ObjectKey(_clausulas[i]),
                      controller: _clausulas[i],
                      enabled: !_controlador.guardando,
                      validator: ValidacionPerfil.obligatorio,
                      minLines: 2,
                      maxLines: null,
                      decoration: InputDecoration(
                        labelText: 'Cláusula ${i + 1}',
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: _controlador.guardando
                            ? null
                            : () {
                                final campo = _clausulas[i];
                                setState(() => _clausulas.remove(campo));
                                // El campo saliente debe desmontarse antes de disponerlo.
                                WidgetsBinding.instance.addPostFrameCallback(
                                  (_) => campo.dispose(),
                                );
                              },
                        icon: const Icon(Icons.remove_circle_outline),
                        label: Text('Quitar cláusula ${i + 1}'),
                      ),
                    ),
                  ],
                  TextButton.icon(
                    onPressed: _controlador.guardando
                        ? null
                        : () => setState(
                            () => _clausulas.add(TextEditingController()),
                          ),
                    icon: const Icon(Icons.add),
                    label: const Text('Añadir cláusula'),
                  ),
                  if (_controlador.error != null) ...[
                    const SizedBox(height: 16),
                    Semantics(
                      liveRegion: true,
                      child: Text(_controlador.error!),
                    ),
                  ],
                  const SizedBox(height: 24),
                  ElevatedButton(
                    key: const ValueKey('guardar-perfil'),
                    onPressed: _controlador.guardando ? null : _guardar,
                    child: Text(
                      _controlador.guardando ? 'Guardando…' : 'Guardar cambios',
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
