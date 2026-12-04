// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/utilidades/errores.dart';
import '../../../datos/repositorios/autenticacion_repositorio.dart';
import '../../../core/tema/colores.dart';
import '../../catalogo/pantallas/pantalla_catalogo.dart';
import '../../clientes_finanzas/pantallas/pantalla_clientes.dart';
import '../../cotizador/cotizacion_pendiente.dart';
import '../../perfil/pantallas/pantalla_perfil.dart';
import '../widgets/barra_destinos.dart';
import '../widgets/estado_modulo.dart';

class PantallaPrincipal extends ConsumerStatefulWidget {
  const PantallaPrincipal({super.key});

  @override
  ConsumerState<PantallaPrincipal> createState() => _PantallaPrincipalState();
}

class _PantallaPrincipalState extends ConsumerState<PantallaPrincipal> {
  int _indice = 0;
  bool _perfil = false;
  bool _cerrando = false;

  Future<void> _menu(String opcion) async {
    if (opcion == 'perfil') {
      setState(() => _perfil = true);
      return;
    }
    setState(() => _cerrando = true);
    try {
      await ref.read(proveedorAutenticacionRepositorio).cerrarSesion();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(ErroresApp.mensajeFirebase(error))),
        );
      }
    } finally {
      if (mounted) setState(() => _cerrando = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    bottomNavigationBar: SafeArea(
      top: false,
      child: BarraDestinos(
        indice: _indice,
        seleccionar: (indice) => setState(() {
          _indice = indice;
          _perfil = false;
        }),
      ),
    ),
    body: SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                if (_perfil)
                  IconButton(
                    tooltip: 'Volver a ${titulosDestinos[_indice]}',
                    onPressed: () => setState(() => _perfil = false),
                    icon: const Icon(Icons.arrow_back),
                  ),
                SvgPicture.asset(
                  'assets/logo/logo_eventaflex.svg',
                  width: 48,
                  height: 48,
                  semanticsLabel: 'EventaFlex',
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      _perfil ? 'Perfil del negocio' : titulosDestinos[_indice],
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Menú de perfil',
                  enabled: !_cerrando,
                  onSelected: _menu,
                  icon: const Icon(Icons.account_circle_outlined),
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'perfil',
                      child: Text('Perfil del negocio'),
                    ),
                    const PopupMenuItem(
                      value: 'salir',
                      child: Text('Cerrar sesión'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: _perfil ? const PantallaPerfil() : _contenido(context),
          ),
        ],
      ),
    ),
  );

  Widget _contenido(BuildContext context) => switch (_indice) {
    3 => PantallaCatalogo(
      key: const ValueKey('modulo-3'),
      alAbrirPerfil: () => setState(() => _perfil = true),
    ),
    4 => PantallaClientes(
      key: const ValueKey('modulo-4'),
      // Puente al Cotizador (Módulo 4): deja el cliente preseleccionado.
      alCotizar: (cliente) {
        ref
            .read(proveedorCotizacionPendiente.notifier)
            .preseleccionar(ClienteCotizacion(id: cliente.id, nombre: cliente.nombre));
        setState(() => _indice = 2);
      },
    ),
    _ => EstadoModulo(
      key: ValueKey('modulo-$_indice'),
      modulo: descripcionesModulos[_indice],
      accion: switch (_indice) {
        0 => OutlinedButton.icon(
          onPressed: () => setState(() => _perfil = true),
          icon: const Icon(Icons.storefront_outlined),
          label: const Text('Perfil del negocio'),
        ),
        2 => const _ClientePreseleccionado(),
        _ => null,
      },
    ),
  };
}

/// Muestra en el Cotizador el cliente elegido desde Clientes.
class _ClientePreseleccionado extends ConsumerWidget {
  const _ClientePreseleccionado();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cliente = ref.watch(proveedorCotizacionPendiente);
    if (cliente == null) return const SizedBox.shrink();
    return InputChip(
      key: const ValueKey('cliente-preseleccionado'),
      avatar: const Icon(Icons.person, color: ColoresEventa.primario),
      label: Text('Cotización para: ${cliente.nombre}'),
      labelStyle: const TextStyle(color: ColoresEventa.primario),
      backgroundColor: ColoresEventa.terciario,
      deleteIconColor: ColoresEventa.primario,
      deleteButtonTooltipMessage: 'Quitar cliente',
      onDeleted: () => ref.read(proveedorCotizacionPendiente.notifier).limpiar(),
    );
  }
}
