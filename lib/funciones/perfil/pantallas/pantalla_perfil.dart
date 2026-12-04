// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../logica/validacion_perfil.dart';
import '../../../datos/repositorios/perfil_repositorio.dart';
import '../controlador_perfil.dart';
import '../widgets/estado_perfil.dart';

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

  @override
  void initState() {
    super.initState();
    _controlador = ControladorPerfil(ref.read(proveedorPerfilRepositorio));
    _cargar();
  }

  Future<void> _cargar() async {
    await _controlador.cargar();
    if (!mounted) return;
    final negocio = _controlador.negocio;
    if (negocio != null && _controlador.error == null) {
      _nombre.text = negocio.nombre;
      _telefono.text = negocio.telefono;
      _limite.text = negocio.limiteProduccionDiario.toString();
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
    for (final campo in [_nombre, _telefono, _limite, ..._clausulas]) {
      campo.dispose();
    }
    super.dispose();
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
                  // No se lee ni sobrescribe logoPath: la subida y el recorte
                  // dependen del Worker de imágenes (B3), aún sin desplegar.
                  Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      leading: const Icon(Icons.image_outlined, size: 40),
                      title: Text(
                        negocio.logoPath.isEmpty
                            ? 'Sin logo comercial.'
                            : 'Logo comercial conservado.',
                      ),
                      subtitle: const Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: Text(
                          'Podrás subir y recortar tu logo cuando se active el '
                          'servicio de imágenes. Mientras tanto, tus proformas '
                          'mostrarán el nombre de tu negocio.',
                        ),
                      ),
                    ),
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
                  TextFormField(
                    key: const ValueKey('perfil-limite'),
                    controller: _limite,
                    enabled: !_controlador.guardando,
                    validator: ValidacionPerfil.limite,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Límite de producción diario',
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text('0 si no aplica un límite de producción.'),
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
