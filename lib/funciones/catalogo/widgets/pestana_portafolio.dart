// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/plataforma.dart';
import '../../../core/tema/colores.dart';
import '../../../core/tema/colores_contexto.dart';
import '../../../core/tema/medidas.dart';
import '../../../core/utilidades/errores.dart';
import '../../../core/utilidades/fechas.dart';
import '../../../datos/modelos/negocio.dart';
import '../../../datos/repositorios/portafolio_repositorio.dart';
import '../../../datos/servicios/salida_imagen.dart';
import '../../../logica/portafolio.dart';
import '../../apariencia/widgets/estado_vacio.dart';
import '../../perfil/widgets/estado_perfil.dart';
import '../pantallas/pantalla_trabajo.dart';
import 'miniatura_trabajo.dart';

/// Pestaña "Portafolio (Trabajos Realizados)" del Catálogo (DERCAS 12.2,
/// v2.15): fotos de eventos anteriores, sin precio, que se reordenan
/// arrastrando para dejar primero los mejores trabajos.
class PestanaPortafolio extends ConsumerStatefulWidget {
  const PestanaPortafolio({super.key, required this.negocio, required this.alCrearFlyer});

  final Negocio negocio;
  final VoidCallback alCrearFlyer;

  @override
  ConsumerState<PestanaPortafolio> createState() => _PestanaPortafolioState();
}

class _PestanaPortafolioState extends ConsumerState<PestanaPortafolio> {
  late Stream<List<TrabajoPortafolio>> _stream;

  /// Copia local para que el arrastre se vea al instante.
  List<TrabajoPortafolio>? _lista;

  PortafolioRepositorio get _repo => ref.read(proveedorPortafolioRepositorio);

  @override
  void initState() {
    super.initState();
    _suscribir();
  }

  void _suscribir() {
    _lista = null;
    _stream = _repo.observar();
  }

  void _avisar(String m) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(m)));
  }

  Future<void> _abrir([TrabajoPortafolio? t]) async {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    final m = await Navigator.of(context).push<String>(MaterialPageRoute(
      builder: (_) => PantallaTrabajo(categorias: widget.negocio.categorias, trabajo: t),
    ));
    if (m != null) _avisar(m);
  }

  Future<void> _mover(List<TrabajoPortafolio> lista, int desde, int hasta) async {
    final nueva = PortafolioReglas.mover(lista, desde, hasta);
    setState(() => _lista = nueva);
    try {
      await _repo.reordenar(nueva);
    } catch (_) {
      _avisar('No se pudo guardar el nuevo orden. Intenta de nuevo.');
    }
  }

  Future<void> _compartir(TrabajoPortafolio t) async {
    try {
      final bytes = await _repo.foto(t);
      if (bytes == null) return _avisar('No se encontró la foto en este teléfono.');
      await ref.read(proveedorSalidaImagen).compartir(bytes, '${t.titulo.replaceAll(RegExp(r'[^\w]+'), '_')}.jpg', tipo: 'image/jpeg');
    } catch (_) {
      _avisar('No se pudo abrir el menú de compartir.');
    }
  }

  Future<void> _eliminar(TrabajoPortafolio t) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('¿Eliminar trabajo?'),
        content: Text('Se eliminará "${t.titulo}" y su foto de este teléfono.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Eliminar')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await _repo.eliminar(t.id);
      _avisar('Trabajo eliminado.');
    } catch (_) {
      _avisar('No se pudo eliminar. Intenta de nuevo.');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!ref.watch(proveedorCapacidades).archivosDelTelefono) {
      return const EstadoPerfil(
        key: ValueKey('portafolio-solo-telefono'),
        mensaje: 'Tus trabajos realizados están guardados en tu teléfono. '
            '$textoSoloTelefono',
      );
    }
    return _contenido(context);
  }

  Widget _contenido(BuildContext context) => Scaffold(
        backgroundColor: Colors.transparent,
        floatingActionButton: FloatingActionButton.extended(
          key: const ValueKey('nuevo-trabajo'),
          onPressed: _abrir,
          icon: const Icon(Icons.add_a_photo_outlined),
          label: const Text('Agregar trabajo'),
        ),
        body: StreamBuilder<List<TrabajoPortafolio>>(
          stream: _stream,
          builder: (context, s) {
            if (s.hasError) {
              return EstadoPerfil(
                mensaje: ErroresApp.mensajeFirebase(s.error!),
                reintentar: () => setState(_suscribir),
              );
            }
            if (!s.hasData) return const Center(child: CircularProgressIndicator());
            final lista = _lista != null && _lista!.length == s.data!.length && _mismos(_lista!, s.data!) ? _lista! : s.data!;
            if (lista.isEmpty) {
              return ListView(padding: const EdgeInsets.all(Medidas.espacioM), children: const [
                EstadoVacio(
                  icono: Icons.photo_library_outlined,
                  titulo: 'Tu vitrina de trabajos',
                  mensaje: 'Guarda fotos de tus mejores eventos (sin precio) para mostrarlas a tus clientes. '
                      'Toca "Agregar trabajo" para subir la primera.',
                ),
              ]);
            }
            return ReorderableListView.builder(
              key: const ValueKey('lista-portafolio'),
              padding: const EdgeInsets.fromLTRB(Medidas.espacioM, 0, Medidas.espacioM, 96),
              buildDefaultDragHandles: false,
              header: _Cabecera(cantidad: lista.length, alCrearFlyer: widget.alCrearFlyer),
              itemCount: lista.length,
              onReorderItem: (a, b) => _mover(lista, a, b),
              itemBuilder: (context, i) => _Fila(
                key: ValueKey('trabajo-${lista[i].id}'),
                trabajo: lista[i],
                posicion: i,
                alEditar: () => _abrir(lista[i]),
                alCompartir: () => _compartir(lista[i]),
                alEliminar: () => _eliminar(lista[i]),
              ),
            );
          },
        ),
      );

  /// ¿La copia local tiene los mismos trabajos (aunque en otro orden)?
  static bool _mismos(List<TrabajoPortafolio> a, List<TrabajoPortafolio> b) {
    final ids = {for (final t in b) t.id: t};
    return a.every((t) => ids[t.id]?.fotoPath == t.fotoPath && ids[t.id]?.titulo == t.titulo &&
        ids[t.id]?.categoria == t.categoria && ids[t.id]?.fechaClave == t.fechaClave);
  }
}

class _Cabecera extends StatelessWidget {
  const _Cabecera({required this.cantidad, required this.alCrearFlyer});
  final int cantidad;
  final VoidCallback alCrearFlyer;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: Medidas.espacioM, bottom: Medidas.espacioS),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(
            'Mantén presionado o arrastra el asa para ordenar: los primeros salen destacados en el catálogo PDF y en el flyer.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: Medidas.espacioXs),
          Text(
            '$cantidad ${cantidad == 1 ? 'trabajo' : 'trabajos'} · Las fotos se guardan solo en este teléfono.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: Medidas.espacioS),
          OutlinedButton.icon(
            key: const ValueKey('crear-flyer-portafolio'),
            onPressed: alCrearFlyer,
            icon: const Icon(Icons.auto_awesome_outlined),
            label: const Text('Crear Flyer Publicitario (1 Imagen)'),
          ),
        ]),
      );
}

class _Fila extends StatelessWidget {
  const _Fila({
    super.key,
    required this.trabajo,
    required this.posicion,
    required this.alEditar,
    required this.alCompartir,
    required this.alEliminar,
  });

  final TrabajoPortafolio trabajo;
  final int posicion;
  final VoidCallback alEditar;
  final VoidCallback alCompartir;
  final VoidCallback alEliminar;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final detalle = [
      trabajo.categoria,
      if (trabajo.fechaClave.isNotEmpty) Fechas.legible(trabajo.fechaClave),
    ].join(' · ');
    return ReorderableDelayedDragStartListener(
      index: posicion,
      child: Padding(
        padding: const EdgeInsets.only(bottom: Medidas.espacioS),
        child: Material(
          color: context.colorTarjeta,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Medidas.radioTarjeta),
            side: BorderSide(color: context.colorBorde),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: alEditar,
            child: Padding(
              padding: const EdgeInsets.all(Medidas.espacioS),
              child: Row(children: [
                Stack(children: [
                  MiniaturaTrabajo(trabajo: trabajo),
                  Positioned(left: Medidas.espacioXs, top: Medidas.espacioXs, child: _Puesto(posicion)),
                ]),
                const SizedBox(width: Medidas.espacioM),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(trabajo.titulo, style: textos.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: Medidas.espacioXs),
                    Text(detalle, style: textos.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ]),
                ),
                PopupMenuButton<String>(
                  key: ValueKey('menu-trabajo-${trabajo.id}'),
                  tooltip: 'Opciones',
                  onSelected: (v) => switch (v) {
                    'editar' => alEditar(),
                    'compartir' => alCompartir(),
                    _ => alEliminar(),
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'editar', child: Text('Editar')),
                    PopupMenuItem(value: 'compartir', child: Text('Compartir foto')),
                    PopupMenuItem(value: 'eliminar', child: Text('Eliminar')),
                  ],
                ),
                ReorderableDragStartListener(
                  index: posicion,
                  child: Semantics(
                    label: 'Arrastrar para ordenar',
                    child: SizedBox.square(
                      dimension: 48,
                      child: Icon(Icons.drag_indicator, color: context.colorTexto),
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// Pastilla con el puesto; el primero lleva estrella ("Destacado").
class _Puesto extends StatelessWidget {
  const _Puesto(this.posicion);
  final int posicion;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: posicion == 0 ? ColoresEventa.terciario : ColoresEventa.secundario,
          borderRadius: BorderRadius.circular(Medidas.radioChip),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (posicion == 0) const Icon(Icons.star_rounded, size: 12, color: ColoresEventa.primario),
          Text(
            '${posicion + 1}',
            style: const TextStyle(color: ColoresEventa.primario, fontSize: 11, fontWeight: FontWeight.w700),
          ),
        ]),
      );
}
