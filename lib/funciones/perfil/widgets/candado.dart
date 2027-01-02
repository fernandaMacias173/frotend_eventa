// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/tema/colores.dart';
import '../../../core/tema/colores_contexto.dart';
import '../../../core/tema/medidas.dart';
import '../../../core/utilidades/errores.dart';
import '../../../datos/repositorios/autenticacion_repositorio.dart';
import '../../../datos/servicios/operacion_local.dart';
import '../../../datos/servicios/seguridad_servicio.dart';
import '../../../core/textos_app.dart';

/// Bloqueo opcional de toda la app con huella o PIN (DERCAS 24.1, v2.16).
/// Si el dueño no lo activó, muestra [child] sin pedir nada. Tras pasar
/// [espera] en segundo plano, vuelve a pedir la huella o el PIN.
class CandadoApp extends ConsumerStatefulWidget {
  const CandadoApp({super.key, required this.child, this.espera = const Duration(minutes: 2)});

  final Widget child;
  final Duration espera;

  @override
  ConsumerState<CandadoApp> createState() => _CandadoAppState();
}

class _CandadoAppState extends ConsumerState<CandadoApp> with WidgetsBindingObserver {
  DateTime? _salio;
  bool _pidiendo = false;
  bool _pidioAlAbrir = false;
  String? _mensaje;

  String get _uid => uidSesion(ref) ?? '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState estado) {
    // El propio diálogo de huella o PIN manda la app a segundo plano: se ignora.
    if (_pidiendo) return;
    if (estado == AppLifecycleState.paused || estado == AppLifecycleState.hidden) {
      _salio ??= DateTime.now();
    } else if (estado == AppLifecycleState.resumed) {
      final salio = _salio;
      _salio = null;
      if (salio != null && DateTime.now().difference(salio) >= widget.espera) {
        ref.read(proveedorSeguridad(_uid).notifier).cerrar();
        _pidioAlAbrir = false;
      }
    }
  }

  Future<void> _desbloquear() async {
    if (_pidiendo) return;
    setState(() {
      _pidiendo = true;
      _mensaje = null;
    });
    final error = await ref.read(proveedorSeguridad(_uid).notifier).desbloquear(finanzas: false);
    if (!mounted) return;
    setState(() {
      _pidiendo = false;
      _mensaje = error;
    });
  }

  Future<void> _salir() async {
    try {
      final candado = ref.read(proveedorSeguridad(_uid).notifier);
      await ref.read(proveedorAutenticacionRepositorio).cerrarSesion();
      candado.abrirPorContrasena();
    } catch (e) {
      if (mounted) setState(() => _mensaje = ErroresApp.mensajeFirebase(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final estado = ref.watch(proveedorSeguridad(_uid));
    if (!estado.appBloqueada) return widget.child;
    if (!estado.cargado) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    // La primera vez se pide la huella sin que el dueño tenga que tocar nada.
    if (!_pidioAlAbrir) {
      _pidioAlAbrir = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _desbloquear());
    }
    final textos = Theme.of(context).textTheme;
    return Scaffold(
      key: const ValueKey('candado-app'),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(Medidas.espacioL),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: ColoresEventa.superficie,
                    borderRadius: BorderRadius.circular(Medidas.radioHoja),
                  ),
                  child: SvgPicture.asset('assets/logo/logo_eventaflex.svg', width: 88, height: 76, semanticsLabel: 'EventaFlex'),
                ),
                const SizedBox(height: Medidas.espacioL),
                Icon(Icons.lock_outline, size: 40, color: context.colorTexto),
                const SizedBox(height: Medidas.espacioS),
                Text(context.textos.candadoTitulo, style: textos.titleLarge, textAlign: TextAlign.center),
                const SizedBox(height: Medidas.espacioS),
                Text(context.textos.candadoAyuda, textAlign: TextAlign.center),
                if (_mensaje != null) ...[
                  const SizedBox(height: Medidas.espacioM),
                  Semantics(liveRegion: true, child: Text(_mensaje!, textAlign: TextAlign.center)),
                ],
                const SizedBox(height: Medidas.espacioL),
                FilledButton.icon(
                  key: const ValueKey('candado-desbloquear'),
                  onPressed: _pidiendo ? null : _desbloquear,
                  icon: const Icon(Icons.fingerprint),
                  label: Text(context.textos.candadoDesbloquear),
                ),
                const SizedBox(height: Medidas.espacioS),
                // Salida segura si el sensor falla: se vuelve a entrar con la contraseña.
                TextButton(
                  key: const ValueKey('candado-salir'),
                  onPressed: _pidiendo ? null : _salir,
                  child: Text(context.textos.candadoSalir),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// True si "Proteger Finanzas" (DERCAS 24.1) oculta ahora las cifras. Para
/// cifras sueltas fuera de [CandadoFinanzas], como "Por cobrar" del Dashboard.
bool finanzasOcultas(WidgetRef ref) => ref.watch(proveedorSeguridad(uidSesion(ref) ?? '')).finanzasBloqueadas;

/// Ejecuta [accion] con las finanzas visibles: si están ocultas, pide antes
/// la huella o el PIN y no hace nada si el dueño no se identifica (v2.35).
Future<void> conFinanzasAbiertas(BuildContext context, WidgetRef ref, VoidCallback accion) async {
  final uid = uidSesion(ref) ?? '';
  if (ref.read(proveedorSeguridad(uid)).finanzasBloqueadas) {
    final error = await ref.read(proveedorSeguridad(uid).notifier).desbloquear(finanzas: true);
    if (!context.mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
      return;
    }
  }
  accion();
}

/// Oculta las cifras de finanzas hasta confirmar huella o PIN, si el dueño
/// activó "Proteger Finanzas" (DERCAS 24.1, v2.16).
class CandadoFinanzas extends ConsumerStatefulWidget {
  const CandadoFinanzas({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<CandadoFinanzas> createState() => _CandadoFinanzasState();
}

class _CandadoFinanzasState extends ConsumerState<CandadoFinanzas> {
  bool _pidiendo = false;
  String? _mensaje;

  Future<void> _desbloquear(String uid) async {
    setState(() {
      _pidiendo = true;
      _mensaje = null;
    });
    final error = await ref.read(proveedorSeguridad(uid).notifier).desbloquear(finanzas: true);
    if (!mounted) return;
    setState(() {
      _pidiendo = false;
      _mensaje = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final uid = uidSesion(ref) ?? '';
    final estado = ref.watch(proveedorSeguridad(uid));
    if (!estado.finanzasBloqueadas) return widget.child;
    final textos = Theme.of(context).textTheme;
    return Card(
      key: const ValueKey('candado-finanzas'),
      child: Padding(
        padding: const EdgeInsets.all(Medidas.espacioM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              Icon(Icons.lock_outline, color: context.colorTexto),
              const SizedBox(width: 8),
              Expanded(child: Text(context.textos.candadoFinanzas, style: textos.titleMedium)),
            ]),
            const SizedBox(height: 8),
            Text(context.textos.candadoFinanzasAyuda),
            if (_mensaje != null) ...[
              const SizedBox(height: 8),
              Semantics(liveRegion: true, child: Text(_mensaje!, style: textos.bodySmall)),
            ],
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.icon(
                key: const ValueKey('candado-finanzas-abrir'),
                onPressed: _pidiendo ? null : () => _desbloquear(uid),
                icon: const Icon(Icons.fingerprint),
                label: Text(context.textos.candadoVerFinanzas),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
