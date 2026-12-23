// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/escritorio.dart';
import '../../../core/utilidades/errores.dart';
import '../../../datos/modelos/item_inventario.dart';
import '../../../datos/modelos/negocio.dart';
import '../../../datos/repositorios/catalogo_repositorio.dart';
import '../../../datos/repositorios/perfil_repositorio.dart';
import '../../../logica/catalogo.dart';
import '../../../logica/perfil_rubro.dart';
import '../../apariencia/widgets/estado_vacio.dart';
import '../../perfil/widgets/estado_perfil.dart';
import '../widgets/encabezado_negocio.dart';
import '../widgets/filtro_categorias.dart';
import '../widgets/pestana_portafolio.dart';
import '../widgets/tarjeta_item.dart';
import 'pantalla_catalogo_pdf.dart';
import 'pantalla_flyer.dart';
import 'pantalla_tarjetas_estado.dart';
import 'pantalla_item.dart';
import '../../../core/textos_app.dart';

/// Catálogo del negocio autenticado (DERCAS 12.1, F3), dividido en dos
/// pestañas (v2.15): "Productos / Servicios" y "Portafolio (Trabajos
/// Realizados)".
class PantallaCatalogo extends ConsumerStatefulWidget {
  const PantallaCatalogo({super.key, required this.alAbrirPerfil});
  final VoidCallback alAbrirPerfil;

  @override
  ConsumerState<PantallaCatalogo> createState() => _PantallaCatalogoState();
}

class _PantallaCatalogoState extends ConsumerState<PantallaCatalogo> {
  late Stream<Negocio?> _negocio;
  late Stream<List<ItemInventario>> _items;
  String? _categoria;

  /// 0 = Productos / Servicios, 1 = Portafolio. Sin deslizar de lado, para
  /// que no compita con el arrastre que reordena el portafolio.
  int _pestana = 0;

  /// Últimos artículos recibidos, para abrir el flyer desde el Portafolio.
  List<ItemInventario> _ultimosItems = const [];

  CatalogoRepositorio get _repo => ref.read(proveedorCatalogoRepositorio);

  @override
  void initState() {
    super.initState();
    _suscribir();
  }

  void _suscribir() {
    _negocio = ref.read(proveedorPerfilRepositorio).observar();
    _items = _repo.observar();
  }

  void _avisar(String mensaje) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(mensaje)));
  }

  Future<void> _abrirFormulario(Negocio negocio, [ItemInventario? item]) async {
    // Un aviso anterior no debe tapar el botón Guardar del formulario.
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    final mensaje = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => PantallaItem(categorias: negocio.categorias, item: item, rubro: negocio.rubro),
      ),
    );
    if (mensaje != null) _avisar(mensaje);
  }

  void _abrirFlyer(Negocio negocio) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => PantallaFlyer(negocio: negocio, items: _ultimosItems),
    ),
  );

  Future<void> _ejecutar(Future<ResultadoEscritura> accion, String exito) async {
    final pendiente = context.textos.guardadoDispositivo;
    try {
      final r = await accion;
      _avisar(
        r == ResultadoEscritura.pendiente
            ? pendiente
            : exito,
      );
    } catch (fallo) {
      _avisar(ErroresApp.mensajeFirebase(fallo));
    }
  }

  Future<void> _eliminar(ItemInventario item) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (contexto) => AlertDialog(
        title: Text(contexto.textos.eliminarArticuloPregunta),
        content: Text(contexto.textos.eliminarArticuloDetalle(item.nombre)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(contexto, false), child: Text(contexto.textos.botonCancelar)),
          TextButton(onPressed: () => Navigator.pop(contexto, true), child: Text(contexto.textos.botonEliminar)),
        ],
      ),
    );
    if (confirmar == true) {
      if (!mounted) return;
      await _ejecutar(_repo.eliminar(item.id), context.textos.articuloEliminado);
    }
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<Negocio?>(
    stream: _negocio,
    builder: (context, perfil) {
      if (perfil.hasError) return _error(perfil.error!);
      final negocio = perfil.data;
      if (negocio == null) {
        return const Center(child: CircularProgressIndicator());
      }
      return DefaultTabController(
        length: 2,
        child: Column(
          children: [
            TabBar(
              onTap: (i) => setState(() => _pestana = i),
              // En computadora caben en una sola línea.
              tabs: [
                Tab(
                  key: const ValueKey('pestana-productos'),
                  height: 56,
                  child: Text(Escritorio.activo(context) ? context.textos.pestanaProductos : context.textos.pestanaProductosCorta,
                      textAlign: TextAlign.center, maxLines: 2),
                ),
                Tab(
                  key: const ValueKey('pestana-portafolio'),
                  height: 56,
                  child: Text(Escritorio.activo(context) ? context.textos.pestanaPortafolio : context.textos.pestanaPortafolioCorta,
                      textAlign: TextAlign.center, maxLines: 2),
                ),
              ],
            ),
            Expanded(
              child: _pestana == 0
                  ? _productos(negocio)
                  : PestanaPortafolio(negocio: negocio, alCrearFlyer: () => _abrirFlyer(negocio)),
            ),
          ],
        ),
      );
    },
  );

  Widget _productos(Negocio negocio) => Scaffold(
    backgroundColor: Colors.transparent,
    floatingActionButton: negocio.categorias.isEmpty
        ? null
        : FloatingActionButton.extended(
            key: const ValueKey('nuevo-item'),
            onPressed: () => _abrirFormulario(negocio),
            icon: const Icon(Icons.add),
            label: Text(context.textos.botonNuevo),
          ),
    body: StreamBuilder<List<ItemInventario>>(
      stream: _items,
      builder: (context, consulta) {
        if (consulta.hasData) _ultimosItems = consulta.data!;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
          children: [
            EncabezadoNegocio(nombre: negocio.nombre, logoPath: negocio.logoPath, rubro: negocio.rubro),
            const SizedBox(height: 16),
            if (consulta.hasData && consulta.data!.any((i) => i.activo) && Escritorio.activo(context)) ...[
              // Computadora: las tres acciones en una fila, no apiladas a lo ancho.
              Wrap(spacing: 8, runSpacing: 8, children: _acciones(negocio, consulta.data!)),
              const SizedBox(height: 16),
            ] else if (consulta.hasData && consulta.data!.any((i) => i.activo)) ...[
              FilledButton.icon(
                key: const ValueKey('generar-catalogo-pdf'),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => PantallaCatalogoPdf(negocio: negocio, items: consulta.data!),
                  ),
                ),
                icon: const Icon(Icons.picture_as_pdf_outlined),
                label: Text(context.textos.generarCatalogoPdf),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                key: const ValueKey('crear-flyer'),
                onPressed: () => _abrirFlyer(negocio),
                icon: const Icon(Icons.auto_awesome_outlined),
                label: Text(context.textos.crearFlyer),
              ),
              const SizedBox(height: 8),
              // F11 (DERCAS 12.4): tarjetas 1:1 para Estados de WhatsApp.
              OutlinedButton.icon(
                key: const ValueKey('crear-tarjetas-estado'),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const PantallaTarjetasEstado()),
                ),
                icon: const Icon(Icons.crop_square_rounded),
                label: Text(context.textos.tarjetasEstados),
              ),
              const SizedBox(height: 16),
            ],
            if (negocio.categorias.isNotEmpty) ...[
              FiltroCategorias(
                categorias: negocio.categorias,
                rubro: negocio.rubro,
                seleccionada: negocio.categorias.contains(_categoria) ? _categoria : null,
                alSeleccionar: (c) => setState(() => _categoria = c),
              ),
              const SizedBox(height: 16),
            ],
            ..._contenido(negocio, consulta),
          ],
        );
      },
    ),
  );

  /// Las tres acciones del catálogo, para la fila de escritorio.
  List<Widget> _acciones(Negocio negocio, List<ItemInventario> items) => [
        FilledButton.icon(
          key: const ValueKey('generar-catalogo-pdf'),
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => PantallaCatalogoPdf(negocio: negocio, items: items)),
          ),
          icon: const Icon(Icons.picture_as_pdf_outlined),
          label: Text(context.textos.generarCatalogoPdf),
        ),
        OutlinedButton.icon(
          key: const ValueKey('crear-flyer'),
          onPressed: () => _abrirFlyer(negocio),
          icon: const Icon(Icons.auto_awesome_outlined),
          label: Text(context.textos.crearFlyer),
        ),
        OutlinedButton.icon(
          key: const ValueKey('crear-tarjetas-estado'),
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const PantallaTarjetasEstado()),
          ),
          icon: const Icon(Icons.crop_square_rounded),
          label: Text(context.textos.tarjetasEstados),
        ),
      ];

  /// Computadora: tantas tarjetas por fila como quepan sin bajar de [anchoMinimo].
  static Widget _cuadricula(Key clave, double anchoMinimo, List<Widget> tarjetas) => LayoutBuilder(
        builder: (context, c) {
          const espacio = 12.0;
          final columnas = ((c.maxWidth + espacio) / (anchoMinimo + espacio)).floor().clamp(2, 8);
          final ancho = (c.maxWidth - espacio * (columnas - 1)) / columnas;
          return Wrap(
            key: clave,
            spacing: espacio,
            runSpacing: espacio,
            children: [for (final t in tarjetas) SizedBox(width: ancho, child: t)],
          );
        },
      );

  List<Widget> _contenido(Negocio negocio, AsyncSnapshot<List<ItemInventario>> consulta) {
    if (negocio.categorias.isEmpty) {
      return [
        _Aviso(
          texto: context.textos.sinCategoriasCatalogo,
          accion: OutlinedButton.icon(
            onPressed: widget.alAbrirPerfil,
            icon: const Icon(Icons.storefront_outlined),
            label: Text(context.textos.irAlPerfil),
          ),
        ),
      ];
    }
    if (consulta.hasError) return [_error(consulta.error!)];
    if (!consulta.hasData) {
      return const [Center(child: CircularProgressIndicator())];
    }
    final categoria = negocio.categorias.contains(_categoria) ? _categoria : null;
    final items = Catalogo.filtrar<ItemInventario>(
      consulta.data!,
      categoria: categoria,
      categoriaDe: (i) => i.categoria,
      nombreDe: (i) => i.nombre,
    );
    if (items.isEmpty) {
      return [
        _Aviso(
          texto: consulta.data!.isEmpty
              ? context.textos.sinArticulos
              : context.textos.sinArticulosEn('$categoria'),
        ),
      ];
    }
    final vitrina = PerfilRubro.esVitrina(negocio.rubro);
    Widget tarjeta(ItemInventario item) => TarjetaItem(
          key: ValueKey('item-${item.id}'),
          item: item,
          rubro: negocio.rubro,
          vitrina: vitrina,
          alEditar: () => _abrirFormulario(negocio, item),
          alCambiarActivo: (activo) =>
              _ejecutar(_repo.cambiarActivo(item.id, activo), activo ? context.textos.articuloActivado : context.textos.articuloDesactivado),
          alEliminar: () => _eliminar(item),
        );
    if (Escritorio.activo(context)) {
      // Computadora: 4 o 5 vitrinas por fila (220–260 px) o 3 tarjetas de lista.
      return [
        vitrina
            ? _cuadricula(const ValueKey('catalogo-vitrina'), 220, [for (final item in items) tarjeta(item)])
            : _cuadricula(const ValueKey('catalogo-lista'), 360, [for (final item in items) tarjeta(item)]),
      ];
    }
    if (!vitrina) return [for (final item in items) tarjeta(item)];
    // Vitrina (v2.18): dos columnas con la foto como protagonista.
    return [
      LayoutBuilder(
        builder: (context, c) {
          final ancho = (c.maxWidth - 8) / 2;
          return Wrap(
            key: const ValueKey('catalogo-vitrina'),
            spacing: 8,
            runSpacing: 8,
            children: [for (final item in items) SizedBox(width: ancho, child: tarjeta(item))],
          );
        },
      ),
    ];
  }

  Widget _error(Object fallo) =>
      EstadoPerfil(mensaje: ErroresApp.mensajeFirebase(fallo), reintentar: () => setState(_suscribir));
}

class _Aviso extends StatelessWidget {
  const _Aviso({required this.texto, this.accion});
  final String texto;
  final Widget? accion;

  @override
  Widget build(BuildContext context) => EstadoVacio(icono: Icons.inventory_2_outlined, mensaje: texto, accion: accion);
}
