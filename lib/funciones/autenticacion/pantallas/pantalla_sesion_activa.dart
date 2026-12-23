// Compatibilidad con F0: material_ui aun no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/textos_app.dart';
import '../../../core/tema/colores.dart';
import '../../../datos/repositorios/autenticacion_repositorio.dart';

/// Pantalla minima posterior al inicio de sesion (F1).
/// La navegacion completa (F2) reemplazara esta vista.
class PantallaSesionActiva extends ConsumerStatefulWidget {
  const PantallaSesionActiva({super.key});

  @override
  ConsumerState<PantallaSesionActiva> createState() =>
      _PantallaSesionActivaState();
}

class _PantallaSesionActivaState extends ConsumerState<PantallaSesionActiva> {
  bool _cerrando = false;

  Future<void> _cerrarSesion() async {
    setState(() => _cerrando = true);
    try {
      await ref.read(proveedorAutenticacionRepositorio).cerrarSesion();
    } finally {
      if (mounted) setState(() => _cerrando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final usuario = ref.read(proveedorAutenticacionRepositorio).usuarioActual;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle_outline,
                    size: 64, color: ColoresEventa.terciario),
                const SizedBox(height: 16),
                Text(
                  context.textos.authSesionIniciada,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  usuario?.email ?? context.textos.authCuentaActiva,
                  style: Theme.of(context).textTheme.bodyLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _cerrando ? null : _cerrarSesion,
                  child: _cerrando
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(context.textos.menuCerrarSesion),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
