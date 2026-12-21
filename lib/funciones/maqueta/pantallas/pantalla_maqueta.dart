import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/escritorio.dart';
import '../../../core/plataforma.dart';
import '../../../core/utilidades/dinero.dart';
import '../../../core/utilidades/fechas.dart';
import '../../../datos/servicios/almacen_maqueta.dart';
import '../../../datos/servicios/imagenes_privadas.dart' show ErrorImagenPrivada;
import '../../../datos/servicios/maqueta_local.dart';
import '../../../datos/servicios/operacion_local.dart';
import '../../../logica/maqueta/pieza_maqueta.dart';
import '../../../logica/maqueta/plantilla_maqueta.dart';
import '../../cotizador/datos_operacion.dart';
import '../maqueta_controlador.dart';
import '../widgets/dialogo_pieza.dart';
import '../widgets/dialogos_maqueta.dart';
import '../widgets/encabezado_maqueta.dart';
import '../widgets/hoja_del_catalogo.dart';
import '../widgets/lienzo.dart';
import '../widgets/panel_articulos.dart';
import '../widgets/vista_plantillas.dart';
import 'pantalla_recorte.dart';

/// Maqueta Visual (DERCAS 12.7): se abre desde el Cotizador y devuelve un
/// [ResultadoMaqueta] con "Añadir a Cotización". La composición en curso no
/// escribe en Firestore; con la sincronización (v2.31) sí se guardan las
/// piezas, los recortes y las plantillas. Las fotos del espacio nunca se suben.
class PantallaMaqueta extends ConsumerStatefulWidget {
  const PantallaMaqueta({super.key, this.fechaClave, this.excluirId});

  /// Fecha que ya tenía la cotización (si la hay).
  final String? fechaClave;

  /// Evento que se está editando: no cuenta contra su propio stock.
  final String? excluirId;

  @override
  ConsumerState<PantallaMaqueta> createState() => _PantallaMaquetaState();
}

class _PantallaMaquetaState extends ConsumerState<PantallaMaqueta> {
  late final String _uid = uidSesion(ref) ?? 'local';
  late final MaquetaControlador _c = ref.read(proveedorMaqueta(_uid));
  final _captura = GlobalKey();
  final _panel = GlobalKey();
  final _selector = ImagePicker();
  bool _exportando = false;
  AlmacenMaqueta? _local;
  String _rubro = '';

  /// Categorías del perfil (y las que ya usan los artículos o piezas).
  List<String> _categoriasNegocio = const [];

  /// Fotos de espacios ya usadas como fondo (en el teléfono, 12.7).
  List<String> _fondos = [];

  @override
  void initState() {
    super.initState();
    if (widget.fechaClave != null) _c.fechaClave = widget.fechaClave;
    _abrirLocal();
  }

  Future<void> _abrirLocal() async {
    try {
      final local = await ref.read(proveedorAbrirAlmacenMaqueta)(_uid);
      final recortes = await local.cargarRecortes();
      final plantillas = await local.cargarPlantillas();
      final fondos = await local.cargarFondos();
      final piezas = await local.cargarPiezas();
      if (!mounted) return;
      _local = local;
      _c.cargarGuardado(recortes: recortes, plantillas: plantillas, piezas: piezas, rutaPieza: local.rutaPieza);
      setState(() => _fondos = fondos);
    } catch (_) {
      if (mounted) _aviso('No se pudieron abrir tus recortes, piezas y plantillas. Revisa tu conexión.');
    }
  }

  /// Los avisos salen encima del panel, para no tapar lo que se sigue tocando.
  void _aviso(String texto) {
    final panel = _panel.currentContext?.findRenderObject() as RenderBox?;
    final alto = panel != null && panel.hasSize ? panel.size.height : null;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(texto),
        behavior: alto == null ? null : SnackBarBehavior.floating,
        margin: alto == null ? null : EdgeInsets.fromLTRB(16, 0, 16, alto + 76),
      ));
  }

  /// Motivo claro del fallo: topes, conexión o permisos; si no, [generico].
  static String _motivo(Object e, String generico) => switch (e) {
        StateError(:final message) => message,
        ErrorImagenPrivada(:final mensaje) => mensaje,
        _ => generico,
      };

  /// Bytes de la foto elegida (v2.31: sin rutas de archivo, sirve también en la web).
  Future<Uint8List?> _elegirFoto(ImageSource origen, {double maxLado = 2000}) async {
    try {
      final foto = await _selector.pickImage(source: origen, maxWidth: maxLado, maxHeight: maxLado, imageQuality: 90);
      return await foto?.readAsBytes();
    } catch (_) {
      _aviso('No se pudo abrir la ${origen == ImageSource.camera ? 'cámara' : 'galería'}. Revisa los permisos de la app.');
      return null;
    }
  }

  Future<String?> _opciones(List<(String clave, IconData icono, String texto, String? detalle)> opciones) =>
      showModalBottomSheet<String>(
        context: context,
        builder: (context) => SafeArea(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            for (final (clave, icono, texto, detalle) in opciones)
              ListTile(
                key: ValueKey('maqueta-opcion-$clave'),
                leading: Icon(icono),
                title: Text(texto),
                subtitle: detalle == null ? null : Text(detalle),
                onTap: () => Navigator.pop(context, clave),
              ),
          ]),
        ),
      );

  Future<void> _elegirFecha() async {
    final hoy = DateTime.now();
    final actual = _c.fechaClave == null ? hoy : DateTime.parse(_c.fechaClave!);
    final dia = await showDatePicker(
      context: context,
      initialDate: actual.isBefore(hoy) ? hoy : actual,
      firstDate: DateTime(hoy.year, hoy.month, hoy.day),
      lastDate: DateTime(hoy.year + 3),
      helpText: 'Fecha del evento',
    );
    if (dia != null) _c.cambiarFecha(Fechas.fechaClave(Fechas.mediodiaEcuador(dia)));
  }

  Future<void> _subirFoto() async {
    final opcion = await _opciones([
      ('galeria', Icons.photo_library_outlined, 'Elegir de la galería', null),
      ('camara', Icons.photo_camera_outlined, 'Tomar una foto', null),
      ('guardadas', Icons.collections_bookmark_outlined, 'Del Catálogo',
          _fondos.isEmpty ? 'Fotos de espacios que ya subiste' : '${_fondos.length} ${_fondos.length == 1 ? 'foto guardada' : 'fotos guardadas'}'),
      ('ejemplo', Icons.yard_outlined, 'Usar el patio de ejemplo', null),
    ]);
    if (opcion == null || !mounted) return;
    if (opcion == 'ejemplo') return _c.cambiarFondo(null);
    if (opcion == 'guardadas') {
      final elegida = await elegirFondoGuardado(context, _fondos);
      if (elegida != null) _c.cambiarFondo(elegida);
      return;
    }
    final foto = await _elegirFoto(opcion == 'camara' ? ImageSource.camera : ImageSource.gallery);
    if (foto == null) return;
    // Se guarda en el teléfono (en la web, solo mientras la maqueta está
    // abierta) para reutilizarla; nunca se sube (LOPDP, DERCAS 18).
    final local = _local;
    try {
      if (local == null) throw StateError('sin almacén');
      final guardada = await local.guardarFondo(foto);
      final fondos = await local.cargarFondos();
      if (!mounted) return;
      _c.cambiarFondo(guardada);
      setState(() => _fondos = fondos);
    } catch (_) {
      _c.cambiarFondo(ImagenesEnMemoria.guardar(foto));
      if (mounted) _aviso('No se pudo guardar la foto del espacio para otras maquetas.');
    }
  }

  String _sinUnidades(ArticuloMaqueta a) => a.item.control == 'produccion'
      ? mensajeProduccionLlena(_c.pedidosProduccion, _c.limiteProduccion)
      : mensajeAgotado(a.nombre, _c.maximo(a));

  void _colocar(ArticuloMaqueta a) {
    if (!_c.agregar(a)) _aviso(_sinUnidades(a));
  }

  void _duplicar() {
    final e = _c.elementoSeleccionado;
    if (e != null && !_c.duplicarSeleccionado()) _aviso(_sinUnidades(e.articulo));
  }

  Future<ResultadoRecorte?> _abrirRecorte(String titulo, Future<Uint8List> Function() bytes) =>
      Navigator.of(context).push<ResultadoRecorte>(
        MaterialPageRoute(builder: (_) => PantallaRecorte(titulo: titulo, cargarBytes: bytes)),
      );

  /// Recorta y guarda el PNG en el teléfono ligado al artículo (12.7).
  Future<void> _recortar(ArticuloMaqueta a, Future<Uint8List> Function() bytes) async {
    final r = await _abrirRecorte(a.item.nombre, bytes);
    if (r == null || !mounted) return;
    final local = _local;
    if (local == null) return _aviso('No se pudo guardar el recorte.');
    try {
      final guardado = await local.guardarRecorte(a.id, r.png, r.proporcion);
      _c.ponerRecorte(a.id, guardado);
      _aviso('Recorte guardado para ${a.item.nombre}.');
    } catch (e) {
      if (mounted) _aviso(_motivo(e, 'No se pudo guardar el recorte.'));
    }
  }

  Future<Uint8List> _descargar(String url) async {
    final r = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 20));
    if (r.statusCode != 200) throw http.ClientException('HTTP ${r.statusCode}');
    return r.bodyBytes;
  }

  Future<void> _recortarDesde(ArticuloMaqueta a, ImageSource origen) async {
    final foto = await _elegirFoto(origen, maxLado: ladoMaximoRecorte.toDouble());
    if (foto == null || !mounted) return;
    await _recortar(a, () async => foto);
  }

  /// Mantener presionado un artículo: opciones de su recorte; en una pieza,
  /// editar su precio o borrarla.
  Future<void> _opcionesArticulo(ArticuloMaqueta a) async {
    if (a.esPieza) return _opcionesPieza(a);
    final opcion = await _opciones([
      if (a.tieneFoto) ('foto', Icons.content_cut, 'Recortar la foto del catálogo', 'Quita el fondo con el borrador'),
      ('galeria', Icons.photo_library_outlined, 'Recortar una foto de la galería', null),
      ('camara', Icons.photo_camera_outlined, 'Tomar una foto y recortarla', null),
      if (a.recorte != null) ('quitar', Icons.hide_image_outlined, 'Quitar el recorte', 'Vuelve a la foto o al dibujo'),
    ]);
    if (opcion == null || !mounted) return;
    switch (opcion) {
      case 'foto':
        await _recortar(a, () => _descargar(a.item.fotoPath));
      case 'galeria':
        await _recortarDesde(a, ImageSource.gallery);
      case 'camara':
        await _recortarDesde(a, ImageSource.camera);
      case 'quitar':
        try {
          await _local?.quitarRecorte(a.id);
          _c.ponerRecorte(a.id, null);
        } catch (e) {
          _aviso(_motivo(e, 'No se pudo quitar el recorte.'));
        }
    }
  }

  Future<void> _opcionesPieza(ArticuloMaqueta a) async {
    final pieza = a.pieza!;
    final opcion = await _opciones([
      ('editar', Icons.edit_outlined, 'Editar precio y nombre',
          '${Dinero.formatear(pieza.precioCentavos)} · ${pieza.esLibre ? 'pieza nueva: ${pieza.categoria}${pieza.tope == null ? '' : ', tope ${pieza.tope}'}' : 'basada en ${a.item.nombre}'}'),
      ('borrar', Icons.delete_outline, 'Borrar pieza', 'Se quita de este teléfono y del lienzo'),
    ]);
    if (opcion == null || !mounted) return;
    final local = _local;
    if (opcion == 'editar') {
      final datos = await _dialogoPieza(pieza: pieza);
      if (datos == null) return;
      final nueva = pieza.con(
        inventarioId: datos.inventarioId,
        categoria: datos.categoria,
        tope: datos.tope,
        nombre: datos.nombre,
        precioCentavos: datos.precioCentavos,
      );
      try {
        await local?.actualizarPieza(nueva);
        _c.ponerPieza(nueva);
      } catch (e) {
        if (mounted) _aviso(_motivo(e, 'No se pudo guardar la pieza.'));
      }
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('¿Borrar "${pieza.nombre}"?'),
        content: const Text('Se borra de este teléfono y sus unidades salen del lienzo. Tu catálogo no cambia.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          FilledButton(key: const ValueKey('maqueta-confirmar-borrar-pieza'), onPressed: () => Navigator.pop(context, true), child: const Text('Borrar')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await local?.quitarPieza(pieza);
      _c.quitarPieza(pieza);
    } catch (e) {
      if (mounted) _aviso(_motivo(e, 'No se pudo borrar la pieza.'));
    }
  }

  Future<DatosPieza?> _dialogoPieza({PiezaMaqueta? pieza, Uint8List? png}) => showDialog<DatosPieza>(
        context: context,
        builder: (_) => DialogoPieza(
          categorias: _categoriasNegocio,
          articulos: _c.delCatalogo,
          png: png,
          pieza: pieza,
        ),
      );

  /// Foto nueva → recorte → pieza nueva (categoría) o basada en un artículo,
  /// con precio libre → "Mis piezas", colocada en el lienzo (v2.29).
  Future<void> _crearPieza(ImageSource origen) async {
    final foto = await _elegirFoto(origen, maxLado: ladoMaximoRecorte.toDouble());
    if (foto == null || !mounted) return;
    final r = await _abrirRecorte('Nueva pieza', () async => foto);
    if (r == null || !mounted) return;
    try {
      final datos = await _dialogoPieza(png: r.png);
      if (datos == null || !mounted) return;
      final local = _local;
      if (local == null) return _aviso('No se pudo guardar la pieza.');
      final pieza = await local.crearPieza(
        inventarioId: datos.inventarioId,
        categoria: datos.categoria,
        tope: datos.tope,
        nombre: datos.nombre,
        precioCentavos: datos.precioCentavos,
        png: r.png,
        proporcion: r.proporcion,
      );
      _c.ponerPieza(pieza);
      final nueva = _c.buscar(pieza.clave);
      if (nueva != null) _colocar(nueva);
      if (mounted) _aviso('Pieza guardada en Mis piezas: ${pieza.nombre}, ${Dinero.formatear(pieza.precioCentavos)}.');
    } catch (e) {
      if (mounted) _aviso(_motivo(e, 'No se pudo guardar la pieza.'));
    }
  }

  /// "+ Agregar": del catálogo, o una foto nueva como pieza con precio propio.
  Future<void> _agregar() async {
    final opcion = await _opciones([
      ('catalogo', Icons.collections_bookmark_outlined, 'Del Catálogo', 'Tus artículos con sus fotos y recortes'),
      ('galeria', Icons.photo_library_outlined, 'Elegir de la galería', 'Nueva pieza con tu precio para la cotización'),
      ('camara', Icons.photo_camera_outlined, 'Tomar una foto', 'Nueva pieza con tu precio para la cotización'),
    ]);
    if (opcion == null || !mounted) return;
    if (opcion == 'catalogo') {
      final e = await elegirDelCatalogo(context, _c, rubro: _rubro);
      if (e == null || !mounted) return;
      return e.recortar ? _recortar(e.articulo, () => _descargar(e.articulo.item.fotoPath)) : _colocar(e.articulo);
    }
    await _crearPieza(opcion == 'camara' ? ImageSource.camera : ImageSource.gallery);
  }

  void _editarPresupuesto() => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => PanelPresupuesto(controlador: _c),
      );

  Future<void> _guardarPlantillas() async {
    try {
      await _local?.guardarPlantillas(_c.plantillas);
    } catch (e) {
      if (mounted) _aviso(_motivo(e, 'No se pudieron guardar las plantillas.'));
    }
  }

  Future<void> _guardar() async {
    if (_c.elementos.isEmpty) return _aviso('Agrega al menos un artículo antes de guardar.');
    final nombre = await showDialog<String>(context: context, builder: (_) => DialogoGuardar(controlador: _c, sincronizada: ref.read(proveedorCapacidades).sincronizacion));
    if (nombre == null) return;
    _c.guardarPlantilla(nombre);
    await _guardarPlantillas();
    if (mounted) _aviso('Plantilla guardada: $nombre. La encuentras en Mis plantillas.');
  }

  void _usarPlantilla(PlantillaMaqueta p) {
    final omitidos = _c.usarPlantilla(p);
    if (omitidos > 0) {
      _aviso('Se omitieron $omitidos ${omitidos == 1 ? 'artículo' : 'artículos'} de "${p.nombre}": '
          'ya no están en el catálogo o no hay unidades ese día.');
    }
  }

  Future<void> _quitarPlantilla(PlantillaMaqueta p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('¿Borrar "${p.nombre}"?'),
        content: Text(ref.read(proveedorCapacidades).sincronizacion
            ? 'Se borra en el teléfono y en la web.'
            : 'Se borra solo de este teléfono.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          FilledButton(key: const ValueKey('maqueta-confirmar-borrar'), onPressed: () => Navigator.pop(context, true), child: const Text('Borrar')),
        ],
      ),
    );
    if (ok != true) return;
    _c.quitarPlantilla(p);
    await _guardarPlantillas();
  }

  /// Captura solo el fondo y los artículos (sin medidor ni selección).
  Future<void> _exportar() async {
    if (_c.elementos.isEmpty) return _aviso('Agrega artículos al lienzo antes de exportar.');
    setState(() => _exportando = true);
    try {
      _c.seleccionar(null);
      await WidgetsBinding.instance.endOfFrame;
      final limite = _captura.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final imagen = await limite.toImage(pixelRatio: 2.5);
      final bytes = await imagen.toByteData(format: ui.ImageByteFormat.png);
      imagen.dispose();
      final nombre = 'maqueta_${DateTime.now().millisecondsSinceEpoch}.png';
      await SharePlus.instance.share(ShareParams(
        files: [XFile.fromData(bytes!.buffer.asUint8List(), mimeType: 'image/png', name: nombre)],
        fileNameOverrides: [nombre],
        text: 'Así quedaría la decoración de tu evento. Total todo incluido: ${Dinero.formatear(_c.resumen.total)} '
            '(artículos, envío y montaje).',
      ));
    } catch (_) {
      if (mounted) _aviso('No se pudo generar la imagen. Inténtalo de nuevo.');
    } finally {
      if (mounted) setState(() => _exportando = false);
    }
  }

  void _cotizar() {
    if (_c.elementos.isEmpty) return _aviso('Agrega artículos al lienzo para armar la cotización.');
    Navigator.pop(context, _c.resultado);
  }

  Future<void> _vaciar() async {
    if (_c.elementos.isEmpty) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Vaciar el lienzo?'),
        content: const Text('Se quitan todos los artículos colocados. Tus plantillas y recortes se conservan.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          FilledButton(key: const ValueKey('maqueta-confirmar-vaciar'), onPressed: () => Navigator.pop(context, true), child: const Text('Vaciar')),
        ],
      ),
    );
    if (ok == true) _c.vaciar();
  }

  /// Categorías con artículos activos, en el orden del perfil.
  List<String> _categorias(DatosOperacion d) {
    final usadas = {for (final i in d.items.where((i) => i.activo)) i.categoria};
    return [...d.negocio.categorias.where(usadas.contains), ...usadas.where((c) => !d.negocio.categorias.contains(c))];
  }

  void _sincronizar(DatosOperacion d) {
    final fecha = _c.fechaClave;
    final produccion = d.items.where((i) => i.activo && i.control == 'produccion').firstOrNull;
    final cap = fecha == null || produccion == null
        ? null
        : d.capacidad(fechaClave: fecha, lineas: [MaquetaControlador.lineaDe(produccion, 1)], excluirId: widget.excluirId);
    _c.actualizarDatos(
      items: d.items,
      // Sin fecha se usa el stock total del catálogo (DERCAS 12.7).
      libres: fecha == null ? d.stockTotales : d.libres(fecha, excluirId: widget.excluirId),
      produccionLlena: cap?.superaProduccion ?? false,
      pedidosProduccion: cap?.pedidosProduccion ?? 0,
      limiteProduccion: cap?.limiteProduccion ?? 0,
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Maqueta visual'),
          actions: [
            ListenableBuilder(
              listenable: _c,
              builder: (_, _) => IconButton(
                key: const ValueKey('maqueta-modo-rapido'),
                isSelected: _c.modoRapido,
                tooltip: _c.modoRapido ? 'Modo rápido activo: volver a las fotos' : 'Modo rápido: boceto solo con dibujos',
                icon: const Icon(Icons.draw_outlined),
                selectedIcon: const Icon(Icons.draw),
                onPressed: () {
                  _c.alternarModoRapido();
                  _aviso(_c.modoRapido ? 'Modo rápido: todo se dibuja sin fotos.' : 'Se muestran tus recortes y fotos.');
                },
              ),
            ),
            IconButton(
              key: const ValueKey('maqueta-ajustes-presupuesto'),
              tooltip: 'Presupuesto del cliente',
              icon: const Icon(Icons.tune),
              onPressed: _editarPresupuesto,
            ),
            IconButton(
              key: const ValueKey('maqueta-vaciar'),
              tooltip: 'Vaciar el lienzo',
              icon: const Icon(Icons.layers_clear_outlined),
              onPressed: _vaciar,
            ),
          ],
        ),
        // Computadora (etapa 6): lienzo y panel centrados con ancho máximo.
        body: AnchoLegible(
          maximo: Escritorio.anchoMaqueta,
          child: ConDatos(
          builder: (context, datos) => ListenableBuilder(
            listenable: _c,
            builder: (context, _) {
              _rubro = datos.negocio.rubro;
              _sincronizar(datos);
              final categorias = _categorias(datos);
              _categoriasNegocio = [
                ...datos.negocio.categorias,
                ...{...categorias, ..._c.categoriasUsadas}.where((c) => c.isNotEmpty && !datos.negocio.categorias.contains(c)),
              ];
              // Categoría borrada (o "Mis piezas" sin piezas): vuelve a Todas.
              final cat = _c.categoria;
              final valida = cat == null ||
                  categorias.contains(cat) ||
                  (cat == MaquetaControlador.categoriaPiezas && _c.piezas.isNotEmpty);
              if (!valida) _c.categoria = null;
              final espacio = _c.modo == ModoMaqueta.miEspacio;
              if (Escritorio.activo(context)) return _escritorio(espacio, categorias);
              return Column(children: [
                Padding(padding: const EdgeInsets.fromLTRB(16, 10, 16, 4), child: SelectorModo(controlador: _c)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: BarraFecha(controlador: _c, alElegir: _elegirFecha),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                    child: espacio ? _lienzo() : _plantillas(),
                  ),
                ),
                if (espacio) ...[
                  const SizedBox(height: 10),
                  SafeArea(top: false, child: _panelArticulos(categorias)),
                ],
              ]);
            },
          ),
        ),
        ),
      );

  Widget _lienzo() => Lienzo(
        controlador: _c,
        claveCaptura: _captura,
        alSubirFoto: _subirFoto,
        alEditarPresupuesto: _editarPresupuesto,
        alDuplicar: _duplicar,
      );

  Widget _plantillas() => VistaPlantillas(controlador: _c, alUsar: _usarPlantilla, alQuitar: _quitarPlantilla);

  Widget _panelArticulos(List<String> categorias, {bool vertical = false}) => PanelArticulos(
        key: _panel,
        controlador: _c,
        categorias: categorias,
        rubro: _rubro,
        exportando: _exportando,
        vertical: vertical,
        alColocar: _colocar,
        alOpcionesArticulo: _opcionesArticulo,
        alAgregar: _agregar,
        alGuardar: _guardar,
        alExportar: _exportar,
        alCotizar: _cotizar,
      );

  /// Computadora (App Web, 1024 px o más): el lienzo a la izquierda, con
  /// proporción 4:3 que aprovecha el alto disponible, y el panel de
  /// artículos en una columna fija a la derecha con scroll vertical. El
  /// teléfono y la ventana angosta usan el diseño de siempre.
  Widget _escritorio(bool espacio, List<String> categorias) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                SizedBox(width: 380, child: SelectorModo(controlador: _c)),
                const SizedBox(width: 16),
                Expanded(child: Align(alignment: Alignment.centerLeft, child: BarraFecha(controlador: _c, alElegir: _elegirFecha))),
              ]),
              const SizedBox(height: 14),
              Expanded(
                child: espacio
                    ? Align(alignment: Alignment.topCenter, child: AspectRatio(aspectRatio: 4 / 3, child: _lienzo()))
                    : _plantillas(),
              ),
            ]),
          ),
          if (espacio) ...[
            const SizedBox(width: 20),
            SizedBox(width: Escritorio.anchoPanelMaqueta, child: _panelArticulos(categorias, vertical: true)),
          ],
        ]),
      );
}
