// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/utilidades/errores.dart';
import '../../../datos/repositorios/autenticacion_repositorio.dart';
import '../../agenda/pantallas/pantalla_agenda.dart';
import '../../asistente/panel_asistente.dart';
import '../../catalogo/pantallas/pantalla_catalogo.dart';
import '../../clientes_finanzas/pantallas/pantalla_clientes.dart';
import '../../cotizador/cotizacion_pendiente.dart';
import '../../cotizador/pantallas/pantalla_cotizador.dart';
import '../../perfil/pantallas/pantalla_perfil.dart';
import '../../perfil/pantallas/pantalla_soporte_negocio.dart';
import '../widgets/barra_destinos.dart';
import 'pantalla_dashboard.dart';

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
    if (opcion == 'soporte') {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const PantallaSoporteNegocio()),
      );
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

  /// Pestañas con el micrófono del asistente (DERCAS 19.6): Dashboard,
  /// Agenda, Cotizador y Clientes. A la izquierda, para no tapar los botones
  /// de Catálogo y Clientes.
  static const _conAsistente = {0, 1, 2, 4};

  @override
  Widget build(BuildContext context) => Scaffold(
    floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
    floatingActionButton: !_perfil && _conAsistente.contains(_indice)
        ? FloatingActionButton(
            key: const ValueKey('abrir-asistente'),
            heroTag: 'asistente',
            tooltip: 'Asistente por voz',
            onPressed: () => abrirAsistente(context),
            child: const Icon(Icons.mic_none),
          )
        : null,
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
                      key: ValueKey('menu-soporte'),
                      value: 'soporte',
                      child: Text('Soporte'),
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
    0 => PantallaDashboard(
      key: const ValueKey('modulo-0'),
      alNuevaCotizacion: () => setState(() => _indice = 2),
      alAbrirPerfil: () => setState(() => _perfil = true),
    ),
    1 => const PantallaAgenda(key: ValueKey('modulo-1')),
    2 => const PantallaCotizador(key: ValueKey('modulo-2')),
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
    _ => const SizedBox.shrink(),
  };
}
