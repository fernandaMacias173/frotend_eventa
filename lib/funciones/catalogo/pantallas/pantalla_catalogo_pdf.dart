import 'dart:typed_data';

// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utilidades/fechas.dart';
import '../../../datos/modelos/item_inventario.dart';
import '../../../datos/modelos/negocio.dart';
import '../../../datos/repositorios/portafolio_repositorio.dart';
import '../../../datos/servicios/apariencia_servicio.dart';
import '../../../logica/catalogo_pdf.dart';
import '../../../logica/portafolio.dart';
import '../../cotizador/proforma_pdf.dart';
import '../../../logica/catalogo.dart';
import '../pdf/catalogo_pdf.dart';
import '../widgets/selector_plantilla.dart';
import 'pantalla_vista_catalogo.dart';

ProductoCatalogo productoDe(ItemInventario i) => ProductoCatalogo(
      id: i.id,
      nombre: i.nombre,
      categoria: i.categoria,
      precioCentavos: i.precioCentavos,
      descripcion: i.descripcion,
      reglaCobro: i.reglaCobro,
      fotoPath: i.fotoPath,
      fotosExtra: Catalogo.esCombo(i.categoria) ? i.fotosExtra : const [],
      activo: i.activo,
    );

/// Generador del catálogo PDF (F10, DERCAS 12.3 v2.13): elige productos,
/// precios, título y plantilla cerrada; vista previa y menú de compartir.
class PantallaCatalogoPdf extends ConsumerStatefulWidget {
  const PantallaCatalogoPdf({super.key, required this.negocio, required this.items});

  final Negocio negocio;
  final List<ItemInventario> items;

  @override
  ConsumerState<PantallaCatalogoPdf> createState() => _PantallaCatalogoPdfState();
}

class _PantallaCatalogoPdfState extends ConsumerState<PantallaCatalogoPdf> {
  late final List<ProductoCatalogo> _activos =
      CatalogoPdfReglas.seleccionar(widget.items.map(productoDe).toList(), null);
  final _titulo = TextEditingController();
  var _plantilla = PlantillaCatalogo.editorialMenta;
  var _mostrarPrecios = true;
  var _personalizada = false;
  final _marcados = <String>{};
  var _generando = false;

  /// v2.15: trabajos del Portafolio (vacío si no hay o no se pueden leer).
  List<TrabajoPortafolio> _trabajos = const [];
  var _incluirPortafolio = false;


  bool get _conTrabajos => _incluirPortafolio && _trabajos.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _cargarTrabajos();
  }

  Future<void> _cargarTrabajos() async {
    try {
      final t = await ref.read(proveedorPortafolioRepositorio).observar().first;
      if (mounted) setState(() => _trabajos = t);
    } catch (_) {
      // Sin portafolio legible: el catálogo sale solo con productos.
    }
  }

  @override
  void dispose() {
    _titulo.dispose();
    super.dispose();
  }

  void _avisar(String m) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(m)));

  /// Todo en el dispositivo; las fotos que no se puedan descargar (sin red)
  /// salen con el marcador de su categoría.
  Future<Uint8List?> _generar() async {
    // Sin productos activos (ni trabajos) no se arma un PDF vacío.
    final sinProductos = _personalizada
        ? !_activos.any((p) => _marcados.contains(p.id))
        : _activos.isEmpty;
    if (sinProductos && !_conTrabajos) {
      _avisar(_activos.isEmpty
          ? 'No tienes productos activos. Agrega o activa artículos en Catálogo para crear el PDF.'
          : 'Marca al menos un producto para crear el catálogo.');
      return null;
    }
    setState(() => _generando = true);
    try {
      final salida = ref.read(proveedorSalidaPdf);
      final opciones = OpcionesCatalogo(
        plantilla: _plantilla,
        mostrarPrecios: _mostrarPrecios,
        titulo: _titulo.text,
        seleccion: _personalizada ? {..._marcados} : null,
        incluirPortafolio: _conTrabajos,
        temporada: ref.read(proveedorApariencia).temporadaPara(Fechas.ahora()),
      );
      final trabajos = _conTrabajos ? TrabajoPdf.de(_trabajos) : const <TrabajoPdf>[];
      final fotosTrabajos = <String, Uint8List>{};
      final repo = ref.read(proveedorPortafolioRepositorio);
      final porId = {for (final t in _trabajos) t.id: t};
      final fichas = FichasCatalogo.fichas(_activos, opciones);
      final fotos = <String, Uint8List>{};
      final logo = salida.logo(widget.negocio.logoPath);
      await Future.wait([
        for (final f in fichas.where((f) => f.fotoPath.isNotEmpty))
          salida.foto(f.fotoPath).then((b) {
            if (b != null) fotos[f.id] = b;
          }),
        // Combos: fotos 2 y 3 para el collage (v2.26).
        for (final f in fichas)
          for (var n = 0; n < f.fotosExtra.length; n++)
            salida.foto(f.fotosExtra[n]).then((b) {
              if (b != null) fotos[FichaCatalogo.claveExtra(f.id, n + 1)] = b;
            }),
        // Las fotos del portafolio están en el teléfono: funcionan sin red.
        for (final t in trabajos)
          repo.foto(porId[t.id]!).then((b) {
            if (b != null) fotosTrabajos[t.id] = b;
          }, onError: (_) {}),
      ]);
      return await CatalogoPdf.generar(
        negocio: widget.negocio,
        fichas: fichas,
        opciones: opciones,
        hoy: Fechas.ahora(),
        logo: await logo,
        fotos: fotos,
        trabajos: trabajos,
        fotosTrabajos: fotosTrabajos,
      );
    } catch (_) {
      if (mounted) _avisar('No se pudo generar el catálogo. Intenta de nuevo.');
      return null;
    } finally {
      if (mounted) setState(() => _generando = false);
    }
  }

  String get _archivo => CatalogoPdfReglas.nombreArchivo(widget.negocio.nombre);

  Future<void> _vistaPrevia() async {
    final bytes = await _generar();
    if (bytes == null || !mounted) return;
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => PantallaVistaCatalogo(bytes: bytes, nombreArchivo: _archivo),
    ));
  }

  Future<void> _compartir() async {
    final bytes = await _generar();
    if (bytes == null) return;
    await ref.read(proveedorSalidaPdf).compartir(bytes, _archivo);
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    // Los botones quedan activos: si no hay productos, se explica con un aviso.
    final listo = !_generando;
    return Scaffold(
      appBar: AppBar(title: const Text('Catálogo PDF')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          Text('Productos', style: textos.titleMedium),
          const SizedBox(height: 8),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: false, label: Text('Todo el catálogo', key: ValueKey('alcance-todo'))),
              ButtonSegment(value: true, label: Text('Selección', key: ValueKey('alcance-seleccion'))),
            ],
            selected: {_personalizada},
            onSelectionChanged: (s) => setState(() => _personalizada = s.first),
          ),
          const SizedBox(height: 8),
          Text(
            _personalizada
                ? '${_marcados.length} de ${_activos.length} productos marcados.'
                : 'Incluye tus ${_activos.length} productos activos.',
            key: const ValueKey('resumen-seleccion'),
          ),
          if (_personalizada) ..._lista(),
          const Divider(height: 32),
          SwitchListTile(
            key: const ValueKey('mostrar-precios'),
            contentPadding: EdgeInsets.zero,
            title: const Text('Mostrar precios'),
            subtitle: const Text('Se leen del catálogo al generar el PDF.'),
            value: _mostrarPrecios,
            onChanged: (v) => setState(() => _mostrarPrecios = v),
          ),
          if (_trabajos.isNotEmpty)
            SwitchListTile(
              key: const ValueKey('incluir-portafolio'),
              contentPadding: EdgeInsets.zero,
              title: const Text('Incluir trabajos del Portafolio'),
              subtitle: Text(
                'Agrega la sección "Trabajos realizados" con tus '
                '${_trabajos.length > CatalogoPdfReglas.maxTrabajos ? '${CatalogoPdfReglas.maxTrabajos} primeros' : '${_trabajos.length}'} '
                '${_trabajos.length == 1 ? 'trabajo' : 'trabajos'} (en tu orden).',
              ),
              value: _incluirPortafolio,
              onChanged: (v) => setState(() => _incluirPortafolio = v),
            ),
          const SizedBox(height: 8),
          TextFormField(
            key: const ValueKey('titulo-portada'),
            controller: _titulo,
            maxLength: CatalogoPdfReglas.maxTitulo,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Título de portada (opcional)',
              hintText: 'Ej.: Propuesta para Boda',
              helperText: 'Si lo dejas vacío: "${CatalogoPdfReglas.tituloPorDefecto}".',
            ),
          ),
          const SizedBox(height: 16),
          Text('Plantilla', style: textos.titleMedium),
          const SizedBox(height: 8),
          SelectorPlantilla(seleccionada: _plantilla, alElegir: (p) => setState(() => _plantilla = p)),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                key: const ValueKey('ver-vista-previa'),
                onPressed: listo ? _vistaPrevia : null,
                icon: const Icon(Icons.visibility_outlined),
                label: const Text('Vista previa'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                key: const ValueKey('compartir-catalogo'),
                onPressed: listo ? _compartir : null,
                icon: _generando
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.share_outlined),
                label: const Text('Compartir'),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  List<Widget> _lista() {
    final todos = _marcados.length == _activos.length;
    return [
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton(
          key: const ValueKey('marcar-todos'),
          onPressed: () => setState(() => todos ? _marcados.clear() : _marcados.addAll(_activos.map((p) => p.id))),
          child: Text(todos ? 'Quitar todos' : 'Marcar todos'),
        ),
      ),
      for (final p in _activos)
        CheckboxListTile(
          key: ValueKey('marcar-${p.id}'),
          contentPadding: EdgeInsets.zero,
          value: _marcados.contains(p.id),
          onChanged: (v) => setState(() => v == true ? _marcados.add(p.id) : _marcados.remove(p.id)),
          title: Text(p.nombre),
          subtitle: Text('${p.categoria} · ${p.precioTexto}'),
        ),
    ];
  }
}
