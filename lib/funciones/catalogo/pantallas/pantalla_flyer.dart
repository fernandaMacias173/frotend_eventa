import 'dart:typed_data';
import 'dart:ui' as ui;

// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/tema/medidas.dart';
import '../../../core/utilidades/fechas.dart';
import '../../../datos/modelos/item_inventario.dart';
import '../../../datos/modelos/negocio.dart';
import '../../../datos/repositorios/portafolio_repositorio.dart';
import '../../../datos/servicios/apariencia_servicio.dart';
import '../../../datos/servicios/salida_imagen.dart';
import '../../../logica/apariencia.dart';
import '../../../logica/flyer.dart';
import '../../../logica/portafolio.dart';
import '../../apariencia/widgets/estado_vacio.dart';
import '../../cotizador/proforma_pdf.dart';
import '../widgets/lienzo_flyer.dart';
import '../widgets/selector_fotos_flyer.dart';

/// Generador del flyer publicitario en una sola imagen PNG 1080 × 1350
/// (DERCAS 12.5, v2.15): plantilla sugerida por rubro o temporada, tipo de
/// anuncio, eslogan y de 1 a 4 fotos de Productos o Portafolio.
class PantallaFlyer extends ConsumerStatefulWidget {
  const PantallaFlyer({super.key, required this.negocio, required this.items});

  final Negocio negocio;
  final List<ItemInventario> items;

  @override
  ConsumerState<PantallaFlyer> createState() => _PantallaFlyerState();
}

class _PantallaFlyerState extends ConsumerState<PantallaFlyer> {
  final _lienzo = GlobalKey();
  final _eslogan = TextEditingController();
  late final Temporada? _temporada;
  late final PlantillaFlyer _sugerida;
  late PlantillaFlyer _plantilla;
  var _tipo = TipoAnuncio.agendaAbierta;
  var _desde = '';
  var _hasta = '';
  List<TrabajoPortafolio>? _trabajos;
  final _elegidas = <String>[];
  final _bytes = <String, Uint8List>{};
  final _cargando = <String>{};
  Uint8List? _logo;
  var _compartiendo = false;

  late final List<FotoFlyer> _productos = [
    for (final i in widget.items)
      if (i.activo && i.fotoPath.isNotEmpty) FotoFlyer(id: i.id, titulo: i.nombre, origen: OrigenFoto.producto, ruta: i.fotoPath),
  ];

  @override
  void initState() {
    super.initState();
    final apariencia = ref.read(proveedorApariencia);
    _temporada = apariencia.temporadaPara(Fechas.ahora());
    _sugerida = Flyers.sugerir(estilo: apariencia.estiloPara(widget.negocio.rubro), temporada: _temporada);
    _plantilla = _sugerida;
    _cargarTrabajos();
    ref.read(proveedorSalidaPdf).logo(widget.negocio.logoPath).then((b) {
      if (mounted && b != null) setState(() => _logo = b);
    }, onError: (_) {});
  }

  Future<void> _cargarTrabajos() async {
    List<TrabajoPortafolio> t;
    try {
      t = await ref.read(proveedorPortafolioRepositorio).observar().first;
    } catch (_) {
      t = const []; // Sin portafolio legible: se ofrecen solo los productos.
    }
    if (mounted) setState(() => _trabajos = t);
  }

  @override
  void dispose() {
    _eslogan.dispose();
    super.dispose();
  }

  void _avisar(String m) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(m)));

  List<FotoFlyer> get _todas => [
        ...?_trabajos?.map(SelectorFotosFlyer.deTrabajo),
        ..._productos,
      ];

  Future<void> _alternar(FotoFlyer f) async {
    final nueva = Flyers.alternar(_elegidas, f.clave);
    if (nueva == null) return _avisar('Puedes elegir hasta ${Flyers.maxFotos} fotos.');
    setState(() => _elegidas
      ..clear()
      ..addAll(nueva));
    if (!nueva.contains(f.clave) || _bytes.containsKey(f.clave)) return;
    setState(() => _cargando.add(f.clave));
    Uint8List? b;
    try {
      b = f.origen == OrigenFoto.portafolio
          ? await ref.read(proveedorPortafolioRepositorio).foto(_trabajos!.firstWhere((t) => t.id == f.id))
          : await ref.read(proveedorSalidaImagen).fotoProducto(f.ruta);
      // Se decodifica antes de capturar para que el PNG no salga sin fotos.
      if (b != null && mounted) await precacheImage(MemoryImage(b), context);
    } catch (_) {
      b = null;
    }
    if (!mounted) return;
    setState(() {
      _cargando.remove(f.clave);
      if (b != null) {
        _bytes[f.clave] = b;
      } else {
        _elegidas.remove(f.clave);
      }
    });
    if (b == null) _avisar('No se pudo cargar "${f.titulo}". Revisa tu conexión e intenta de nuevo.');
  }

  Future<void> _elegirFechas() async {
    final hoy = DateTime.now();
    final r = await showDateRangePicker(
      context: context,
      firstDate: DateTime(hoy.year, hoy.month, hoy.day),
      lastDate: DateTime(hoy.year + 2),
      helpText: 'Fechas del aviso',
    );
    if (r == null) return;
    setState(() {
      _desde = Fechas.claveDeDia(r.start);
      _hasta = Fechas.claveDeDia(r.end);
    });
  }

  String? get _problema {
    if (_cargando.isNotEmpty) return 'Cargando fotos…';
    return Flyers.problema(
      fotos: _elegidas.length,
      tipo: _tipo,
      eslogan: _eslogan.text,
      desde: _desde,
      hasta: _hasta,
    );
  }

  /// RepaintBoundary → PNG con `pixelRatio` 3 (1080 × 1350).
  Future<Uint8List?> _capturar() async {
    await WidgetsBinding.instance.endOfFrame;
    final ro = _lienzo.currentContext?.findRenderObject();
    if (ro is! RenderRepaintBoundary) return null;
    final imagen = await ro.toImage(pixelRatio: Flyers.pixelRatio);
    try {
      final datos = await imagen.toByteData(format: ui.ImageByteFormat.png);
      return datos?.buffer.asUint8List();
    } finally {
      imagen.dispose();
    }
  }

  Future<void> _compartir() async {
    setState(() => _compartiendo = true);
    try {
      final png = await _capturar();
      if (png == null) throw StateError('sin imagen');
      await ref.read(proveedorSalidaImagen).compartir(png, Flyers.nombreArchivo(widget.negocio.nombre));
    } catch (_) {
      if (mounted) _avisar('No se pudo crear la imagen. Intenta de nuevo.');
    } finally {
      if (mounted) setState(() => _compartiendo = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final porClave = {for (final f in _todas) f.clave: f};
    final fotos = [for (final c in _elegidas) ?porClave[c]];
    final problema = _problema;
    return Scaffold(
      appBar: AppBar(title: const Text('Flyer publicitario')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Medidas.espacioM, Medidas.espacioM, Medidas.espacioM, Medidas.espacioL),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: AspectRatio(
                aspectRatio: Flyers.ancho / Flyers.alto,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(Medidas.radioTarjeta),
                  child: FittedBox(
                    child: RepaintBoundary(
                      key: _lienzo,
                      child: LienzoFlyer(
                        key: const ValueKey('lienzo-flyer'),
                        plantilla: _plantilla,
                        tipo: _tipo,
                        nombreNegocio: widget.negocio.nombre,
                        rubro: widget.negocio.rubro,
                        telefono: widget.negocio.telefono,
                        eslogan: Flyers.eslogan(_eslogan.text, _tipo),
                        lineas: Flyers.lineas(fotos),
                        fotos: [for (final c in _elegidas) ?_bytes[c]],
                        fechas: _tipo == TipoAnuncio.aviso && _desde.isNotEmpty ? Flyers.textoFechas(_desde, _hasta) : '',
                        temporada: _temporada,
                        logo: _logo,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: Medidas.espacioL),
          Text('Plantilla', style: textos.titleMedium),
          const SizedBox(height: Medidas.espacioS),
          Wrap(spacing: Medidas.espacioS, runSpacing: Medidas.espacioS, children: [
            for (final p in PlantillaFlyer.values)
              if (p != PlantillaFlyer.temporada || _temporada != null)
                ChoiceChip(
                  key: ValueKey('plantilla-flyer-${p.name}'),
                  label: Text(p == PlantillaFlyer.temporada ? _temporada!.nombre : p.nombre),
                  avatar: p == _sugerida ? const Icon(Icons.star_rounded, size: 18) : null,
                  selected: p == _plantilla,
                  onSelected: (_) => setState(() => _plantilla = p),
                ),
          ]),
          const SizedBox(height: Medidas.espacioXs),
          Text('Sugerida (★) según ${_temporada != null ? 'la temporada activa' : 'tu rubro'}.', style: textos.bodySmall),
          const SizedBox(height: Medidas.espacioM),
          Text('Tipo de anuncio', style: textos.titleMedium),
          const SizedBox(height: Medidas.espacioS),
          Wrap(spacing: Medidas.espacioS, runSpacing: Medidas.espacioS, children: [
            for (final t in TipoAnuncio.values)
              ChoiceChip(
                key: ValueKey('tipo-${t.name}'),
                label: Text(t.nombre),
                selected: t == _tipo,
                onSelected: (_) => setState(() => _tipo = t),
              ),
          ]),
          if (_tipo == TipoAnuncio.aviso) ...[
            const SizedBox(height: Medidas.espacioS),
            OutlinedButton.icon(
              key: const ValueKey('fechas-aviso'),
              onPressed: _elegirFechas,
              icon: const Icon(Icons.date_range_outlined),
              label: Text(_desde.isEmpty ? 'Elegir fechas del aviso' : Flyers.textoFechas(_desde, _hasta)),
            ),
          ],
          const SizedBox(height: Medidas.espacioM),
          TextField(
            key: const ValueKey('eslogan-flyer'),
            controller: _eslogan,
            maxLength: Flyers.maxEslogan,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: 'Eslogan corto (opcional)',
              hintText: 'Ej.: Endulzamos tus mejores momentos',
              helperText: 'Si lo dejas vacío: "${_tipo.subtitulo}".',
            ),
          ),
          const SizedBox(height: Medidas.espacioM),
          Text('Fotos (${_elegidas.length} de ${Flyers.maxFotos})', style: textos.titleMedium),
          const SizedBox(height: Medidas.espacioS),
          ..._fotos(),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Medidas.espacioM, Medidas.espacioS, Medidas.espacioM, Medidas.espacioM),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (problema != null) ...[
              Text(problema, key: const ValueKey('problema-flyer'), textAlign: TextAlign.center, style: textos.bodySmall),
              const SizedBox(height: Medidas.espacioXs),
            ],
            FilledButton.icon(
              key: const ValueKey('compartir-flyer'),
              onPressed: problema == null && !_compartiendo ? _compartir : null,
              icon: _compartiendo
                  ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.share_outlined),
              label: const Text('Compartir imagen (WhatsApp o Estados)'),
            ),
          ]),
        ),
      ),
    );
  }

  List<Widget> _fotos() {
    if (_trabajos == null) return const [Center(child: CircularProgressIndicator())];
    if (_todas.isEmpty) {
      return const [
        EstadoVacio(
          icono: Icons.add_photo_alternate_outlined,
          mensaje: 'Aún no hay fotos para el flyer. Agrega fotos a tus productos o guarda trabajos en tu Portafolio.',
        ),
      ];
    }
    return [
      SelectorFotosFlyer(productos: _productos, trabajos: _trabajos!, elegidas: _elegidas, alTocar: _alternar),
    ];
  }
}
