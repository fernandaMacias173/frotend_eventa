// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart' show FirebaseException;

import '../../../core/utilidades/errores.dart';
import '../../../datos/modelos/negocio.dart';
import '../../../datos/repositorios/autenticacion_repositorio.dart';
import '../../../datos/repositorios/perfil_repositorio.dart';
import '../../../datos/servicios/resincronizacion_servicio.dart';
import '../../dashboard/pantallas/pantalla_principal.dart';
import '../../perfil/widgets/estado_perfil.dart';

/// No monta navegación ni perfil sin sesión y negocio activo verificado.
class AccesoNegocio extends ConsumerStatefulWidget {
  const AccesoNegocio({super.key, this.alPerderAcceso});

  /// App Web (v2.30): las reglas rechazan la lectura si se quitó el acceso web
  /// o se suspendió el negocio; la web cierra la sesión y explica el motivo.
  final VoidCallback? alPerderAcceso;

  @override
  ConsumerState<AccesoNegocio> createState() => _AccesoNegocioState();
}

class _AccesoNegocioState extends ConsumerState<AccesoNegocio> {
  late Stream<Negocio?> _negocio;

  /// Última orden de re-sincronización revisada (v2.27).
  int? _ordenVista;

  /// El acceso web perdido se avisa una sola vez.
  bool _accesoPerdido = false;

  /// Aplica la orden de soporte una sola vez y avisa al dueño.
  void _revisarOrden(Negocio? negocio) {
    final orden = negocio?.resincronizarEn;
    final ms = orden?.millisecondsSinceEpoch;
    if (ms == null || ms == _ordenVista) return;
    _ordenVista = ms;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        final aplicada = await ref.read(proveedorResincronizacion)(orden);
        if (aplicada && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Soporte reinició la sincronización de tus datos. '
                'La próxima vez que abras la app se limpiará su memoria temporal.'),
          ));
        }
      } catch (_) {
        // Sin red: se reintenta con el siguiente cambio del negocio.
        _ordenVista = null;
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _negocio = ref.read(proveedorPerfilRepositorio).observar();
  }

  Future<void> _salir() async {
    try {
      await ref.read(proveedorAutenticacionRepositorio).cerrarSesion();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(ErroresApp.mensajeFirebase(error))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<Negocio?>(
    stream: _negocio,
    builder: (context, estado) {
      if (!estado.hasError) _revisarOrden(estado.data);
      final error = estado.error;
      if (widget.alPerderAcceso != null && !_accesoPerdido &&
          error is FirebaseException && error.code == 'permission-denied') {
        _accesoPerdido = true;
        WidgetsBinding.instance.addPostFrameCallback((_) => widget.alPerderAcceso?.call());
      }
      if (!estado.hasError &&
          estado.connectionState != ConnectionState.waiting &&
          estado.data?.estado == 'activo') {
        return const PantallaPrincipal();
      }
      return Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _salir,
                  child: const Text('Cerrar sesión'),
                ),
              ),
              Expanded(
                child: estado.connectionState == ConnectionState.waiting
                    ? const Center(child: CircularProgressIndicator())
                    : EstadoPerfil(
                        mensaje: estado.hasError
                            ? ErroresApp.mensajeFirebase(estado.error!)
                            : estado.data == null
                            ? 'No encontramos el perfil de tu negocio.'
                            : 'Tu negocio está suspendido. No puedes acceder a sus datos.',
                        reintentar: () => setState(
                          () => _negocio = ref
                              .read(proveedorPerfilRepositorio)
                              .observar(),
                        ),
                      ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
