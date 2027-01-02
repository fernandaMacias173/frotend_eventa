import 'dart:async';
import '../../agenda/mensajes_cliente.dart';
import 'dart:typed_data';
import 'dart:ui' as ui;

// Compatibilidad con F0: material_ui no es una dependencia aprobada.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../../../core/textos_app.dart';
import '../../../l10n/textos.dart';
import '../../../core/escritorio.dart';
import '../../../core/plataforma.dart';
import '../../../core/utilidades/dinero.dart';
import '../../../core/utilidades/fechas.dart';
import '../../../datos/modelos/negocio.dart';
import '../../../datos/servicios/almacen_maqueta.dart';
import '../../../datos/servicios/imagenes_privadas.dart' show ErrorImagenPrivada;
import '../../../datos/servicios/maqueta_local.dart';
import '../../../datos/servicios/operacion_local.dart';
import '../../../logica/maqueta/adorno_maqueta.dart';
import '../../../logica/maqueta/pieza_maqueta.dart';
import '../../../logica/maqueta/plantilla_maqueta.dart';
import '../../cotizador/datos_operacion.dart';
import '../../cotizador/proforma_pdf.dart' show proveedorSalidaPdf;
import '../exportar/filas_plano.dart';
import '../exportar/hoja_exportar.dart';
import '../exportar/imagen_whatsapp.dart';
import '../exportar/plano_maqueta_pdf.dart';
import '../../../logica/maqueta/ficha_maqueta.dart';
import '../maqueta_controlador.dart';
import '../widgets/dialogo_adorno.dart';
import '../widgets/dialogo_pieza.dart';
import '../widgets/dialogos_maqueta.dart';
import '../widgets/encabezado_maqueta.dart';
import '../widgets/hoja_del_catalogo.dart';
import '../widgets/lienzo.dart';
import '../widgets/panel_articulos.dart';
import '../widgets/vista_plantillas.dart';
import '../textos_maqueta.dart';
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
  Negocio? _negocio;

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
      if (mounted) _aviso(_t.maquetaNoAbreGuardado);
    }
  }

  /// Los avisos salen encima del panel, para no tapar lo que se sigue tocando.
  Textos get _t => context.textos;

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
      _aviso(origen == ImageSource.camera ? _t.maquetaNoAbreCamara : _t.maquetaNoAbreGaleria);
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
      helpText: context.textos.fechaEvento,
    );
    if (dia != null) _c.cambiarFecha(Fechas.fechaClave(Fechas.mediodiaEcuador(dia)));
  }

  Future<void> _subirFoto() async {
    final opcion = await _opciones([
      ('galeria', Icons.photo_library_outlined, _t.maquetaElegirGaleria, null),
      ('camara', Icons.photo_camera_outlined, _t.maquetaTomarFoto, null),
      ('guardadas', Icons.collections_bookmark_outlined, _t.maquetaDelCatalogo,
          _fondos.isEmpty
              ? _t.maquetaFondosSubidos
              : _fondos.length == 1
                  ? _t.maquetaFotoGuardada
                  : _t.maquetaFotosGuardadas('${_fondos.length}')),
      ('ejemplo', Icons.yard_outlined, _t.maquetaPatioEjemplo, null),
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
      if (mounted) _aviso(_t.maquetaNoGuardaFondo);
    }
  }

  String _sinUnidades(ArticuloMaqueta a) => a.item.control == 'produccion'
      ? produccionLlenaMaqueta(_t, _c.pedidosProduccion, _c.limiteProduccion)
      : agotadoMaqueta(_t, a.nombre, _c.maximo(a));

  void _colocar(ArticuloMaqueta a) {
    if (!_c.agregar(a)) _aviso(_sinUnidades(a));
  }

  /// Nivel de la Maqueta según el rubro (12.7, v2.36).
  NivelMaqueta get _nivel => MaquetaPorRubro.nivel(_rubro, todosLosRubros: maquetaTodosLosRubros);

  /// "+ Nuevo adorno" (solo nivel completo): configura y coloca un ramo,
  /// globos o un lazo. Enlazado, respeta el stock del artículo.
  Future<void> _nuevoAdorno() async {
    final cfg = await pedirAdorno(context, _c);
    if (cfg == null || !mounted) return;
    final ok = _c.crearAdorno(
      tipo: cfg.tipo,
      colores: cfg.colores,
      modo: cfg.modo,
      inventarioId: cfg.inventarioId,
      precioCentavos: cfg.precioCentavos,
      conLazo: cfg.conLazo,
    );
    if (!ok && cfg.inventarioId != null) {
      if (_c.buscar(cfg.inventarioId!) case final base?) _aviso(_sinUnidades(base));
    }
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
    if (local == null) return _aviso(_t.maquetaNoGuardaRecorte);
    try {
      final guardado = await local.guardarRecorte(a.id, r.png, r.proporcion);
      _c.ponerRecorte(a.id, guardado);
      _aviso(_t.maquetaRecorteGuardado(a.item.nombre));
    } catch (e) {
      if (mounted) _aviso(_motivo(e, _t.maquetaNoGuardaRecorte));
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
      if (a.tieneFoto) ('foto', Icons.content_cut, _t.maquetaRecortarCatalogo, _t.maquetaQuitaFondoBorrador),
      ('galeria', Icons.photo_library_outlined, _t.maquetaRecortarGaleria, null),
      ('camara', Icons.photo_camera_outlined, _t.maquetaFotoYRecortar, null),
      if (a.recorte != null) ('quitar', Icons.hide_image_outlined, _t.maquetaQuitarRecorte, _t.maquetaVuelveFoto),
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
          _aviso(_motivo(e, _t.maquetaNoQuitaRecorte));
        }
    }
  }

  Future<void> _opcionesPieza(ArticuloMaqueta a) async {
    final pieza = a.pieza!;
    final opcion = await _opciones([
      ('editar', Icons.edit_outlined, _t.maquetaEditarPieza,
          '${Dinero.formatear(pieza.precioCentavos)} · ${pieza.esLibre ? '${_t.maquetaPiezaNuevaDe(pieza.categoria)}${pieza.tope == null ? '' : _t.maquetaConTope('${pieza.tope}')}' : _t.maquetaBasadaEn(a.item.nombre)}'),
      ('borrar', Icons.delete_outline, _t.maquetaBorrarPieza, _t.maquetaBorrarPiezaDetalle),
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
        if (mounted) _aviso(_motivo(e, _t.maquetaNoGuardaPieza));
      }
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.textos.maquetaBorrarPregunta(pieza.nombre)),
        content: Text(context.textos.maquetaBorrarPiezaAviso),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(context.textos.botonCancelar)),
          FilledButton(key: const ValueKey('maqueta-confirmar-borrar-pieza'), onPressed: () => Navigator.pop(context, true), child: Text(context.textos.maquetaBorrar)),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await local?.quitarPieza(pieza);
      _c.quitarPieza(pieza);
    } catch (e) {
      if (mounted) _aviso(_motivo(e, _t.maquetaNoBorraPieza));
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
    final r = await _abrirRecorte(_t.maquetaNuevaPieza, () async => foto);
    if (r == null || !mounted) return;
    try {
      final datos = await _dialogoPieza(png: r.png);
      if (datos == null || !mounted) return;
      final local = _local;
      if (local == null) return _aviso(_t.maquetaNoGuardaPieza);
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
      if (mounted) _aviso(_t.maquetaPiezaGuardada(pieza.nombre, Dinero.formatear(pieza.precioCentavos)));
    } catch (e) {
      if (mounted) _aviso(_motivo(e, _t.maquetaNoGuardaPieza));
    }
  }

  /// "+ Agregar": del catálogo, o una foto nueva como pieza con precio propio.
  Future<void> _agregar() async {
    final opcion = await _opciones([
      ('catalogo', Icons.collections_bookmark_outlined, _t.maquetaDelCatalogo, _t.maquetaTusArticulos),
      ('galeria', Icons.photo_library_outlined, _t.maquetaElegirGaleria, _t.maquetaNuevaPiezaPrecio),
      ('camara', Icons.photo_camera_outlined, _t.maquetaTomarFoto, _t.maquetaNuevaPiezaPrecio),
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
      if (mounted) _aviso(_motivo(e, _t.maquetaNoGuardaPlantillas));
    }
  }

  Future<void> _guardar() async {
    if (_c.elementos.isEmpty) return _aviso(_t.maquetaAgregaAntesGuardar);
    final nombre = await showDialog<String>(context: context, builder: (_) => DialogoGuardar(controlador: _c, sincronizada: ref.read(proveedorCapacidades).sincronizacion));
    if (nombre == null) return;
    _c.guardarPlantilla(nombre);
    await _guardarPlantillas();
    if (mounted) _aviso(_t.maquetaPlantillaGuardada(nombre));
  }

  void _usarPlantilla(PlantillaMaqueta p) {
    final omitidos = _c.usarPlantilla(p);
    if (omitidos > 0) {
      _aviso(omitidos == 1 ? _t.maquetaOmitidoUno(p.nombre) : _t.maquetaOmitidos('$omitidos', p.nombre));
    }
  }

  Future<void> _quitarPlantilla(PlantillaMaqueta p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.textos.maquetaBorrarPregunta(p.nombre)),
        content: Text(ref.read(proveedorCapacidades).sincronizacion
            ? context.textos.maquetaBorraEnWeb
            : context.textos.maquetaBorraSoloTelefono),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(context.textos.botonCancelar)),
          FilledButton(key: const ValueKey('maqueta-confirmar-borrar'), onPressed: () => Navigator.pop(context, true), child: Text(context.textos.maquetaBorrar)),
        ],
      ),
    );
    if (ok != true) return;
    _c.quitarPlantilla(p);
    await _guardarPlantillas();
  }

  /// Exportar (12.7, v2.37): imagen JPEG para WhatsApp o plano en PDF A4.
  /// Se captura solo el fondo y los elementos (sin medidor ni selección): la
  /// maqueta del espacio completa, con los adornos encima como capa extra.
  Future<void> _exportar() async {
    if (_c.elementos.isEmpty) return _aviso(_t.maquetaAgregaAntesExportar);
    final negocio = _negocio;
    if (negocio == null) return;
    final pedido = await pedirExportacion(context);
    if (pedido == null || !mounted) return;
    // Texto para el cliente en el idioma elegido en la vista previa (DERCAS 19.8).
    final texto = await vistaPreviaMensaje(
      context,
      generar: () => textosActuales.waMaqueta(Dinero.formatear(_c.resumen.total)),
      boton: _t.compartir,
      icono: Icons.share_outlined,
    );
    if (texto == null || !mounted) return;
    final salida = ref.read(proveedorSalidaPdf);
    final t = textosActuales;
    setState(() => _exportando = true);
    try {
      _c.seleccionar(null);
      await WidgetsBinding.instance.endOfFrame;
      final limite = _captura.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      // Al menos 1080 px de ancho para que la imagen no se vea borrosa.
      final proporcion = (anchoJpegWhatsapp / limite.size.width).clamp(1.0, 4.0);
      final captura = await limite.toImage(pixelRatio: proporcion);
      final logo = await salida.logo(negocio.logoPath);
      final marca = DateTime.now().millisecondsSinceEpoch;
      try {
        if (pedido.pdf) {
          final png = await captura.toByteData(format: ui.ImageByteFormat.png);
          final bytes = await PlanoMaquetaPdf.generar(
            t: t,
            negocio: negocio,
            imagen: png!.buffer.asUint8List(),
            filas: filasPlano(_c, t, medidas: pedido.medidas),
            resumen: _c.resumen,
            medidas: pedido.medidas,
            logo: logo,
          );
          await salida.compartirArchivo(bytes, 'plano_maqueta_$marca.pdf', 'application/pdf', texto);
        } else {
          final bytes = await imagenWhatsapp(
            maqueta: captura,
            nombre: negocio.nombre,
            rubro: negocio.rubro,
            logo: logo,
            accesoWeb: negocio.accesoWeb,
          );
          await salida.compartirArchivo(bytes, 'maqueta_$marca.jpg', 'image/jpeg', texto);
        }
      } finally {
        captura.dispose();
      }
    } catch (_) {
      if (mounted) _aviso(pedido.pdf ? _t.maquetaNoGeneraPdf : _t.maquetaNoGeneraImagen);
    } finally {
      if (mounted) setState(() => _exportando = false);
    }
  }


  void _cotizar() {
    if (_c.elementos.isEmpty) return _aviso(_t.maquetaAgregaAntesCotizar);
    Navigator.pop(context, _c.resultado);
  }

  Future<void> _vaciar() async {
    if (_c.elementos.isEmpty) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.textos.maquetaVaciarPregunta),
        content: Text(context.textos.maquetaVaciarDetalle),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(context.textos.botonCancelar)),
          FilledButton(key: const ValueKey('maqueta-confirmar-vaciar'), onPressed: () => Navigator.pop(context, true), child: Text(context.textos.maquetaVaciar)),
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
          title: Text(context.textos.maquetaVisual),
          actions: [
            ListenableBuilder(
              listenable: _c,
              builder: (_, _) => IconButton(
                key: const ValueKey('maqueta-modo-rapido'),
                isSelected: _c.modoRapido,
                tooltip: _c.modoRapido ? context.textos.maquetaModoRapidoActivo : context.textos.maquetaModoRapido,
                icon: const Icon(Icons.draw_outlined),
                selectedIcon: const Icon(Icons.draw),
                onPressed: () {
                  _c.alternarModoRapido();
                  _aviso(_c.modoRapido ? _t.maquetaModoRapidoAviso : _t.maquetaFotosAviso);
                },
              ),
            ),
            IconButton(
              key: const ValueKey('maqueta-ajustes-presupuesto'),
              tooltip: context.textos.maquetaPresupuestoCliente,
              icon: const Icon(Icons.tune),
              onPressed: _editarPresupuesto,
            ),
            IconButton(
              key: const ValueKey('maqueta-vaciar'),
              tooltip: context.textos.maquetaVaciarLienzo,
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
              _negocio = datos.negocio;
              _c.nombreAdorno = (tipo) => nombreTipoAdorno(_t, tipo);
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
                  (cat == MaquetaControlador.categoriaPiezas && _c.piezas.isNotEmpty) ||
                  (cat == MaquetaControlador.categoriaAdornos && _nivel == NivelMaqueta.completa);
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
        alNuevoAdorno: _nivel == NivelMaqueta.completa ? _nuevoAdorno : null,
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
