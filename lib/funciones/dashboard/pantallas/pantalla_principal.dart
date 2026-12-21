// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/escritorio.dart';
import '../../../core/plataforma.dart';
import '../../../core/tema/colores.dart';
import '../../../core/tema/colores_contexto.dart';
import '../../../core/utilidades/errores.dart';
import '../../../datos/repositorios/autenticacion_repositorio.dart';
import '../../agenda/pantallas/pantalla_agenda.dart';
import '../../apariencia/pantallas/pantalla_apariencia.dart';
import '../../apariencia/widgets/controles_apariencia.dart';
import '../../apariencia/widgets/escena_viva.dart' show hayMovimiento;
import '../../apariencia/widgets/fondo_rubro.dart';
import '../../apariencia/widgets/microfono_arrastrable.dart';
import '../../asistente/panel_asistente.dart';
import '../../catalogo/pantallas/pantalla_catalogo.dart';
import '../../clientes_finanzas/pantallas/pantalla_clientes.dart';
import '../../cotizador/cotizacion_pendiente.dart';
import '../../cotizador/pantallas/pantalla_cotizador.dart';
import '../../perfil/pantallas/pantalla_acerca_de.dart';
import '../../perfil/pantallas/pantalla_perfil.dart';
import '../../perfil/pantallas/pantalla_privacidad_cuenta.dart';
import '../../perfil/pantallas/pantalla_seguridad.dart';
import '../../perfil/widgets/candado.dart';
import '../../perfil/pantallas/pantalla_soporte_negocio.dart';
import '../widgets/indicador_conexion.dart';
import '../widgets/barra_destinos.dart';
import '../widgets/menu_lateral.dart';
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
    if (opcion == 'guia') {
      await BotonGuia.mostrar(context, _titulo, BotonGuia.guias[_titulo] ?? '');
      return;
    }
    if (opcion == 'apariencia') {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const PantallaApariencia()),
      );
      return;
    }
    if (opcion == 'seguridad' || opcion == 'acerca') {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => opcion == 'seguridad' ? const PantallaSeguridad() : const PantallaAcercaDe(),
        ),
      );
      return;
    }
    if (opcion == 'privacidad') {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const PantallaPrivacidadCuenta()),
      );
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
  /// Agenda, Cotizador y Clientes. Empieza a la izquierda (los botones de
  /// Catálogo y Clientes están a la derecha) y el dueño puede arrastrarlo.
  static const _conAsistente = {0, 1, 2, 4};

  String get _titulo => _perfil ? 'Perfil del negocio' : titulosDestinos[_indice];

  // Bloqueo opcional con huella o PIN (v2.16): si no está activo, no cambia nada.
  @override
  Widget build(BuildContext context) => CandadoApp(child: _pantalla(context));

  Widget _pantalla(BuildContext context) => Escritorio.activo(context) ? _escritorio(context) : _telefono(context);

  void _irA(int indice) => setState(() {
    _indice = indice;
    _perfil = false;
  });

  /// Opciones de la cuenta en el menú lateral: las mismas del menú de perfil
  /// del teléfono (en la web no hay Seguridad, v2.30).
  List<OpcionCuenta> get _opcionesCuenta => [
    (valor: 'perfil', etiqueta: 'Perfil del negocio', icono: Icons.storefront_outlined),
    (valor: 'apariencia', etiqueta: 'Apariencia', icono: Icons.palette_outlined),
    if (ref.read(proveedorCapacidades).bloqueoLocal)
      (valor: 'seguridad', etiqueta: 'Seguridad', icono: Icons.lock_outline),
    (valor: 'soporte', etiqueta: 'Soporte', icono: Icons.support_agent_outlined),
    (valor: 'privacidad', etiqueta: 'Privacidad y cuenta', icono: Icons.privacy_tip_outlined),
    (valor: 'acerca', etiqueta: 'Acerca de EventaFlex', icono: Icons.info_outline),
    (valor: 'salir', etiqueta: 'Cerrar sesión', icono: Icons.logout),
  ];

  /// Computadora (DERCAS 5.1, etapa 6): menú lateral fijo y el contenido con
  /// un ancho máximo legible, centrado en el espacio que queda.
  Widget _escritorio(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MenuLateral(
            indice: _indice,
            perfilAbierto: _perfil,
            seleccionar: _irA,
            opciones: _opcionesCuenta,
            alElegirOpcion: _menu,
            habilitado: !_cerrando,
          ),
          Expanded(
            child: Column(
              children: [
                const IndicadorConexion(),
                AnchoLegible(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
                    child: Row(children: [
                      if (_perfil)
                        IconButton(
                          tooltip: 'Volver a ${titulosDestinos[_indice]}',
                          onPressed: () => setState(() => _perfil = false),
                          icon: const Icon(Icons.arrow_back),
                        ),
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(_titulo, style: Theme.of(context).textTheme.headlineSmall),
                        ),
                      ),
                      if (BotonGuia.guias[_titulo] case final guia?) BotonGuia(titulo: _titulo, texto: guia),
                    ]),
                  ),
                ),
                Expanded(child: _cuerpo(context)),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _telefono(BuildContext context) => Scaffold(
    bottomNavigationBar: SafeArea(
      top: false,
      child: BarraDestinos(
        indice: _indice,
        animar: hayMovimiento(context, ref),
        seleccionar: (indice) => setState(() {
          _indice = indice;
          _perfil = false;
        }),
      ),
    ),
    body: SafeArea(
      child: Column(
        children: [
          // F8 (DERCAS 16): sin red, sincronizando o todo sincronizado.
          const IndicadorConexion(),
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
                // El logo se usa tal cual: en modo oscuro va sobre una placa blanca.
                Container(
                  padding: EdgeInsets.all(context.modoOscuro ? 4 : 0),
                  decoration: BoxDecoration(
                    color: context.modoOscuro ? ColoresEventa.superficie : null,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: SvgPicture.asset(
                    'assets/logo/logo_eventaflex.svg',
                    width: context.modoOscuro ? 40 : 48,
                    height: context.modoOscuro ? 40 : 48,
                    semanticsLabel: 'EventaFlex',
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      _titulo,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                ),
                if (BotonGuia.guias[_titulo] case final guia? when BotonGuia.cabe(context))
                  BotonGuia(titulo: _titulo, texto: guia),
                PopupMenuButton<String>(
                  tooltip: 'Menú de perfil',
                  enabled: !_cerrando,
                  onSelected: _menu,
                  icon: const Icon(Icons.account_circle_outlined),
                  itemBuilder: (context) => [
                    if (BotonGuia.guias.containsKey(_titulo) && !BotonGuia.cabe(context))
                      const PopupMenuItem(
                        key: ValueKey('menu-guia'),
                        value: 'guia',
                        child: Text('Cómo funciona esta sección'),
                      ),
                    const PopupMenuItem(
                      value: 'perfil',
                      child: Text('Perfil del negocio'),
                    ),
                    const PopupMenuItem(
                      key: ValueKey('menu-apariencia'),
                      value: 'apariencia',
                      child: Text('Apariencia'),
                    ),
                    // Huella o PIN del teléfono: no existe en la web (v2.30).
                    if (ref.read(proveedorCapacidades).bloqueoLocal)
                      const PopupMenuItem(
                        key: ValueKey('menu-seguridad'),
                        value: 'seguridad',
                        child: Text('Seguridad'),
                      ),
                    const PopupMenuItem(
                      key: ValueKey('menu-soporte'),
                      value: 'soporte',
                      child: Text('Soporte'),
                    ),
                    const PopupMenuItem(
                      key: ValueKey('menu-privacidad'),
                      value: 'privacidad',
                      child: Text('Privacidad y cuenta'),
                    ),
                    const PopupMenuItem(
                      key: ValueKey('menu-acerca'),
                      value: 'acerca',
                      child: Text('Acerca de EventaFlex'),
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
          Expanded(child: _cuerpo(context)),
        ],
      ),
    ),
  );

  /// Sección activa (o el Perfil) con el micrófono del asistente encima.
  Widget _cuerpo(BuildContext context) => Stack(children: [
              Positioned.fill(
                child: _perfil
                    // En computadora el ancho se limita dentro del fondo, así el
                    // ambiente del rubro cubre toda el área (en el teléfono no cambia).
                    ? const AnchoLegible(child: PantallaPerfil())
                    // Cotizador, Catálogo y Clientes llevan el ambiente del rubro (19.7).
                    : _conTemaRubro.contains(_indice)
                        ? FondoRubro(child: AnchoLegible(child: _contenido(context)))
                        : AnchoLegible(child: _contenido(context)),
              ),
              if (!_perfil && _conAsistente.contains(_indice))
                Positioned.fill(
                  child: MicrofonoArrastrable(alAbrir: () => abrirAsistente(context)),
                ),
            ]);

  /// Pestañas con fondo y marca de agua del rubro.
  static const _conTemaRubro = {2, 3, 4};

  Widget _contenido(BuildContext context) => switch (_indice) {
    0 => PantallaDashboard(
      key: const ValueKey('modulo-0'),
      alNuevaCotizacion: () => setState(() => _indice = 2),
      alAbrirPerfil: () => setState(() => _perfil = true),
      alIrA: (i) => setState(() => _indice = i),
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
