import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show Offset;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../datos/modelos/item_inventario.dart';
import '../../datos/servicios/maqueta_local.dart';
import '../../logica/cotizacion.dart';
import '../../logica/maqueta/adorno_maqueta.dart';
import '../../logica/maqueta/dibujo_sugerido.dart';
import '../../logica/maqueta/pieza_maqueta.dart';
import '../../logica/maqueta/plantilla_maqueta.dart';
import '../../logica/maqueta/presupuesto_maqueta.dart';

enum ModoMaqueta { miEspacio, plantillas }

/// Un artículo del catálogo real tal como se dibuja en la maqueta, una
/// pieza con precio propio basada en él (v2.29) o un adorno rápido (v2.36).
class ArticuloMaqueta {
  ArticuloMaqueta(this.item, {this.recorte, this.pieza, this.adorno, this.nombreAdorno})
      : dibujo = adorno?.dibujo ?? dibujoSugerido(item.nombre, item.categoria);
  final ItemInventario item;
  final RecorteArticulo? recorte;

  /// Pieza con nombre y precio propios; null en un artículo normal.
  final PiezaMaqueta? pieza;

  /// Adorno rápido (ramo, globos o lazo); null en lo demás.
  final AdornoMaqueta? adorno;
  /// Nombre visible del adorno (el tipo traducido, o el del artículo enlazado).
  final String? nombreAdorno;

  bool get esAdorno => adorno != null;

  /// Solo visual ($0): se dibuja, pero no suma ni pasa al Cotizador.
  bool get soloVisual => adorno?.modo == ModoAdorno.visual;

  /// Clave de su línea en la cotización. El adorno enlazado cuenta como una
  /// unidad del artículo del catálogo.
  String get claveLinea => adorno?.modo == ModoAdorno.enlazado ? item.id : id;

  /// Dibujo vectorial de respaldo (y del modo rápido); null = ícono.
  final Dibujo? dibujo;

  /// Clave en la maqueta y en el Cotizador: `inventarioId` o `pieza:<id>`.
  String get id => adorno?.clave ?? pieza?.clave ?? item.id;
  String get nombre => nombreAdorno ?? pieza?.nombre ?? item.nombre;
  int get precioCentavos => pieza?.precioCentavos ?? item.precioCentavos;
  bool get esPieza => pieza != null;

  /// El adorno siempre se dibuja con su vector y sus colores.
  bool get tieneFoto => pieza == null && adorno == null && item.fotoPath.startsWith('https://');

  /// Línea de cotización con [cantidad]. La pieza hereda regla de cobro y
  /// control del artículo, con su nombre y precio y sin descuentos por
  /// volumen (DERCAS 12.7).
  LineaCotizacion linea(int cantidad) => LineaCotizacion(
        inventarioId: item.id,
        nombre: nombre,
        precioUnitarioCentavos: precioCentavos,
        reglaCobro: item.reglaCobro,
        // Pieza libre: su tope es local; en la agenda no ocupa stock.
        control: pieza?.esLibre == true ? 'ninguno' : item.control,
        descuentosVolumen: pieza == null ? item.descuentosVolumen : const [],
        estimado: adorno?.modo == ModoAdorno.estimado,
      ).con(cantidad: cantidad);

  /// Tope de una pieza libre (null = sin límite o no es pieza libre).
  int? get tope => pieza?.esLibre == true ? pieza!.tope : null;

  /// Ancho / alto con que se dibuja: el recorte manda; la foto se muestra
  /// como tarjeta cuadrada; el dibujo, con su proporción.
  double proporcion({required bool modoRapido}) {
    if (adorno != null) return proporcionDibujo[dibujo] ?? 1;
    if (!modoRapido && recorte != null) return recorte!.proporcion;
    if (!modoRapido && tieneFoto) return 1;
    return proporcionDibujo[dibujo] ?? 1;
  }

  double get anchoBase => anchoBaseDibujo[dibujo] ?? 0.2;
}

/// Un artículo colocado. [centro] en fracciones (0–1) del lienzo.
class ElementoLienzo {
  ElementoLienzo({required this.uid, required this.articulo, required this.centro, this.escala = 1, this.rotacion = 0});
  final int uid;
  ArticuloMaqueta articulo;
  Offset centro;
  double escala;
  double rotacion;
}

/// Lo que la maqueta entrega al Cotizador.
class ResultadoMaqueta {
  const ResultadoMaqueta({required this.lineas, required this.fechaClave, required this.envioCentavos, this.topes = const {}});

  /// Clave de pieza libre → su tope, para que el Cotizador lo respete.
  final Map<String, int> topes;

  /// Clave (`inventarioId` o `pieza:<id>`) → línea con las unidades del lienzo.
  final Map<String, LineaCotizacion> lineas;
  final String? fechaClave;
  final int envioCentavos;
}

/// Estado de la Maqueta Visual (DERCAS 12.7), en memoria mientras la app
/// está abierta. No escribe en Firestore: solo lee el catálogo y la agenda.
class MaquetaControlador extends ChangeNotifier {
  final List<ElementoLienzo> _elementos = [];
  Map<String, ArticuloMaqueta> _articulos = {};
  Map<String, RecorteArticulo> _recortes = {};
  List<PiezaMaqueta> _piezas = [];
  List<AdornoMaqueta> _adornos = [];
  var _siguienteAdorno = 1;

  /// Nombre visible de cada tipo de adorno (lo pone la pantalla, traducido).
  String Function(TipoAdorno) nombreAdorno = (t) => t.name;

  /// PNG de cada pieza (lo da el almacén local).
  String Function(PiezaMaqueta) _rutaPieza = (p) => p.archivo;
  List<PlantillaMaqueta> _plantillas = [];
  int _siguienteUid = 1;

  ModoMaqueta modo = ModoMaqueta.miEspacio;

  /// Categoría elegida en la barra; null = todas.
  String? categoria;
  String? fotoFondo;
  int? seleccionado;
  int presupuesto = 30000;
  int envio = 6000;

  /// Fecha del evento (`AAAA-MM-DD`); sin fecha se usa el stock total.
  String? fechaClave;

  /// Dibuja todo con los dibujos vectoriales (boceto rápido sin fotos).
  bool modoRapido = false;

  // Capacidad del día, la pone la pantalla con los datos reales (14).
  Map<String, int> _libres = {};
  bool _produccionLlena = false;
  int pedidosProduccion = 0;
  int limiteProduccion = 0;

  List<ElementoLienzo> get elementos => List.unmodifiable(_elementos);
  List<PlantillaMaqueta> get plantillas => List.unmodifiable(_plantillas);
  Map<String, RecorteArticulo> get recortes => Map.unmodifiable(_recortes);

  /// Artículos activos del catálogo y luego las piezas.
  List<ArticuloMaqueta> get articulos => _articulos.values.toList();

  /// Solo los artículos del catálogo (para ligar una pieza, un recorte o un adorno).
  List<ArticuloMaqueta> get delCatalogo => articulos.where((a) => !a.esPieza && !a.esAdorno).toList();

  List<ArticuloMaqueta> get piezas => articulos.where((a) => a.esPieza).toList();

  List<ArticuloMaqueta> get adornos => articulos.where((a) => a.esAdorno).toList();

  /// Categoría especial de la barra con las piezas.
  static const categoriaPiezas = '\u0000piezas';

  /// Categoría especial con los adornos rápidos (v2.36).
  static const categoriaAdornos = '\u0000adornos';

  List<ArticuloMaqueta> deCategoria(String? c) => switch (c) {
        null => articulos,
        categoriaPiezas => piezas,
        categoriaAdornos => adornos,
        _ => articulos.where((a) => !a.esPieza && !a.esAdorno && a.item.categoria == c).toList(),
      };

  ArticuloMaqueta? buscar(String id) => _articulos[id];

  /// Catálogo y capacidad actuales. No avisa a los oyentes: la pantalla lo
  /// llama al construirse con datos nuevos de Firestore.
  void actualizarDatos({
    required List<ItemInventario> items,
    required Map<String, int> libres,
    bool produccionLlena = false,
    int pedidosProduccion = 0,
    int limiteProduccion = 0,
  }) {
    _items = {for (final i in items.where((i) => i.activo)) i.id: i};
    _construirArticulos();
    _libres = libres;
    _produccionLlena = produccionLlena;
    this.pedidosProduccion = pedidosProduccion;
    this.limiteProduccion = limiteProduccion;
    // Artículos borrados o desactivados salen del lienzo; los demás se
    // actualizan (precio, foto, recorte).
    _elementos.removeWhere((e) => !_articulos.containsKey(e.articulo.id));
    for (final e in _elementos) {
      e.articulo = _articulos[e.articulo.id]!;
    }
    if (elementoSeleccionado == null) seleccionado = null;
  }

  void cargarGuardado({
    required Map<String, RecorteArticulo> recortes,
    required List<PlantillaMaqueta> plantillas,
    List<PiezaMaqueta> piezas = const [],
    String Function(PiezaMaqueta)? rutaPieza,
  }) {
    _recortes = Map.of(recortes);
    _plantillas = List.of(plantillas);
    _piezas = List.of(piezas);
    if (rutaPieza != null) _rutaPieza = rutaPieza;
    _refrescarArticulos();
    notifyListeners();
  }

  Map<String, ItemInventario> _items = {};

  /// Artículos activos y piezas cuyo artículo sigue activo.
  void _construirArticulos() {
    _articulos = {
      for (final i in _items.values) i.id: ArticuloMaqueta(i, recorte: _recortes[i.id]),
      for (final p in _piezas)
        if (_basePieza(p) case final i?)
          p.clave: ArticuloMaqueta(i, pieza: p, recorte: RecorteArticulo(_rutaPieza(p), p.proporcion)),
      for (final a in _adornos)
        if (_baseAdorno(a) case final i?) a.clave: ArticuloMaqueta(i, adorno: a, nombreAdorno: _nombreDe(a, i)),
    };
  }

  String _nombreDe(AdornoMaqueta a, ItemInventario base) =>
      a.modo == ModoAdorno.enlazado ? base.nombre : nombreAdorno(a.tipo);

  /// Artículo de un adorno: el del catálogo (enlazado, debe seguir activo) o
  /// uno interno sin stock con su precio estimado (o $0 si es solo visual).
  ItemInventario? _baseAdorno(AdornoMaqueta a) => switch (a.modo) {
        ModoAdorno.enlazado => _items[a.inventarioId],
        _ => ItemInventario(
            id: a.clave,
            nombre: nombreAdorno(a.tipo),
            categoria: '',
            precioCentavos: a.modo == ModoAdorno.estimado ? a.precioCentavos ?? 0 : 0,
            control: 'ninguno',
          ),
      };

  /// Registra un adorno nuevo (con id local) y lo coloca. Devuelve false si
  /// el artículo enlazado ya no tiene unidades ese día.
  bool crearAdorno({
    required TipoAdorno tipo,
    required List<ColorAdorno> colores,
    required ModoAdorno modo,
    String? inventarioId,
    int? precioCentavos,
    bool conLazo = false,
  }) {
    final a = AdornoMaqueta(
      id: 'a${_siguienteAdorno++}',
      tipo: tipo,
      colores: colores,
      modo: modo,
      inventarioId: inventarioId,
      precioCentavos: precioCentavos,
      conLazo: conLazo,
    );
    if (!a.valido) return false;
    _adornos = [..._adornos, a];
    _construirArticulos();
    final articulo = _articulos[a.clave];
    if (articulo == null || !agregar(articulo)) {
      _adornos = [for (final o in _adornos) if (o.id != a.id) o];
      _construirArticulos();
      notifyListeners();
      return false;
    }
    categoria = categoriaAdornos;
    return true;
  }

  /// Artículo de una pieza: el del Inventario (debe seguir activo) o, en una
  /// pieza libre, uno interno sin control de stock cuyo id es `pieza:<id>`.
  /// No se guarda en Firestore (DERCAS 12.7, v2.29).
  /// Con tope, el artículo interno es de `stock` con ese total, para que la
  /// maqueta muestre "Disp" y "Agotado".
  ItemInventario? _basePieza(PiezaMaqueta p) => p.esLibre
      ? ItemInventario(
          id: p.clave,
          nombre: p.nombre,
          categoria: p.categoria,
          precioCentavos: p.precioCentavos,
          control: p.tope == null ? 'ninguno' : 'stock',
          stockTotal: p.tope,
        )
      : _items[p.inventarioId];

  /// Categorías del negocio con artículos o piezas libres (para elegir la de
  /// una pieza nueva). La pantalla las completa con las del perfil.
  Set<String> get categoriasUsadas => {for (final a in articulos) a.item.categoria};

  void _refrescarArticulos() {
    _construirArticulos();
    _elementos.removeWhere((e) => !_articulos.containsKey(e.articulo.id));
    for (final e in _elementos) {
      e.articulo = _articulos[e.articulo.id]!;
    }
    if (elementoSeleccionado == null) seleccionado = null;
  }

  /// Agrega o reemplaza una pieza (mismo id).
  void ponerPieza(PiezaMaqueta p) {
    _piezas = [for (final o in _piezas) if (o.id != p.id) o, p];
    _refrescarArticulos();
    notifyListeners();
  }

  /// Quita la pieza y sus unidades del lienzo.
  void quitarPieza(PiezaMaqueta p) {
    _piezas = [for (final o in _piezas) if (o.id != p.id) o];
    _refrescarArticulos();
    notifyListeners();
  }

  void ponerRecorte(String inventarioId, RecorteArticulo? recorte) {
    if (recorte == null) {
      _recortes.remove(inventarioId);
    } else {
      _recortes[inventarioId] = recorte;
    }
    _refrescarArticulos();
    notifyListeners();
  }

  // --- Stock y presupuesto -------------------------------------------------

  /// Unidades colocadas del artículo [inventarioId], contando sus piezas:
  /// comparten el stock del día.
  int usados(String inventarioId) => _elementos.where((e) => e.articulo.item.id == inventarioId).length;

  /// Unidades que aún se pueden colocar (null = sin límite).
  int? disponible(ArticuloMaqueta a) => disponibleEnMaqueta(
        control: a.item.control,
        libresDelDia: a.tope ?? _libres[a.item.id],
        usados: usados(a.item.id),
        produccionLlena: _produccionLlena,
      );

  /// Máximo de unidades del artículo ese día (para el aviso de agotado).
  int maximo(ArticuloMaqueta a) => a.tope ?? _libres[a.item.id] ?? 0;

  /// Clave de línea → cantidad, en el orden en que se colocaron. Los adornos
  /// solo visuales no cuentan; los enlazados suman al artículo (v2.36).
  Map<String, int> get cantidades {
    final c = <String, int>{};
    for (final e in _elementos) {
      if (e.articulo.soloVisual) continue;
      c.update(e.articulo.claveLinea, (n) => n + 1, ifAbsent: () => 1);
    }
    return c;
  }

  /// Material calculado como el Cotizador: precio por regla de cobro y
  /// descuentos por volumen (DERCAS 13).
  int get materiales {
    var total = 0;
    for (final MapEntry(:key, :value) in cantidades.entries) {
      total += _articulos[key]!.linea(value).subtotalCentavos;
    }
    return total;
  }

  static LineaCotizacion lineaDe(ItemInventario i, int cantidad) => LineaCotizacion(
        inventarioId: i.id,
        nombre: i.nombre,
        precioUnitarioCentavos: i.precioCentavos,
        reglaCobro: i.reglaCobro,
        control: i.control,
        descuentosVolumen: i.descuentosVolumen,
      ).con(cantidad: cantidad);

  ResumenPresupuesto get resumen => ResumenPresupuesto(presupuesto: presupuesto, envio: envio, materiales: materiales);

  ResultadoMaqueta get resultado => ResultadoMaqueta(
        lineas: {for (final MapEntry(:key, :value) in cantidades.entries) key: _articulos[key]!.linea(value)},
        fechaClave: fechaClave,
        envioCentavos: envio,
        topes: {
          for (final a in articulos) a.id: ?a.tope,
        },
      );

  // --- Acciones ----------------------------------------------------------------

  ElementoLienzo? get elementoSeleccionado {
    for (final e in _elementos) {
      if (e.uid == seleccionado) return e;
    }
    return null;
  }

  void cambiarModo(ModoMaqueta m) {
    if (modo == m) return;
    modo = m;
    seleccionado = null;
    notifyListeners();
  }

  void cambiarCategoria(String? c) {
    categoria = c;
    notifyListeners();
  }

  void cambiarFondo(String? ruta) {
    fotoFondo = ruta;
    notifyListeners();
  }

  void cambiarFecha(String? fecha) {
    fechaClave = fecha;
    notifyListeners();
  }

  void alternarModoRapido() {
    modoRapido = !modoRapido;
    notifyListeners();
  }

  void fijarPresupuesto({required int presupuesto, required int envio}) {
    this.presupuesto = presupuesto;
    this.envio = envio;
    notifyListeners();
  }

  bool _hayUnidad(ArticuloMaqueta a) {
    final d = disponible(a);
    return d == null || d > 0;
  }

  /// Coloca [a] cerca del centro, escalonado. False si no hay unidades.
  bool agregar(ArticuloMaqueta a) {
    if (!_hayUnidad(a)) return false;
    final n = _elementos.length;
    final e = ElementoLienzo(
      uid: _siguienteUid++,
      articulo: a,
      centro: Offset(0.5 + ((n % 5) - 2) * 0.07, 0.6 + ((n ~/ 5) % 3 - 1) * 0.06),
    );
    _elementos.add(e);
    seleccionado = e.uid;
    notifyListeners();
    return true;
  }

  /// Seleccionar lo trae al frente; null deselecciona.
  void seleccionar(int? uid) {
    if (uid != null) {
      final i = _elementos.indexWhere((e) => e.uid == uid);
      if (i >= 0 && i != _elementos.length - 1) _elementos.add(_elementos.removeAt(i));
    }
    if (seleccionado == uid) return;
    seleccionado = uid;
    notifyListeners();
  }

  void transformar(int uid, {Offset? centro, double? escala, double? rotacion}) {
    final i = _elementos.indexWhere((e) => e.uid == uid);
    if (i < 0) return;
    final e = _elementos[i];
    if (centro != null) e.centro = Offset(centro.dx.clamp(0.0, 1.0), centro.dy.clamp(0.0, 1.0));
    if (escala != null) e.escala = escala.clamp(0.25, 4.0);
    if (rotacion != null) e.rotacion = rotacion % (2 * math.pi);
    notifyListeners();
  }

  /// Eliminar devuelve la unidad (lo disponible se calcula con el lienzo).
  void eliminarSeleccionado() {
    _elementos.removeWhere((e) => e.uid == seleccionado);
    seleccionado = null;
    notifyListeners();
  }

  /// False si no hay selección o no quedan unidades.
  bool duplicarSeleccionado() {
    final e = elementoSeleccionado;
    if (e == null || !_hayUnidad(e.articulo)) return false;
    final copia = ElementoLienzo(
      uid: _siguienteUid++,
      articulo: e.articulo,
      centro: Offset((e.centro.dx + 0.06).clamp(0.0, 1.0), (e.centro.dy + 0.03).clamp(0.0, 1.0)),
      escala: e.escala,
      rotacion: e.rotacion,
    );
    _elementos.add(copia);
    seleccionado = copia.uid;
    notifyListeners();
    return true;
  }

  void vaciar() {
    _elementos.clear();
    seleccionado = null;
    notifyListeners();
  }

  // --- Plantillas ---------------------------------------------------------------

  int materialesDe(PlantillaMaqueta p) {
    final c = <String, int>{};
    var total = 0;
    for (final col in p.colocaciones) {
      final adorno = col.adorno;
      if (adorno != null) {
        // Adorno: solo suma si tiene precio (enlazado al artículo o estimado).
        if (adorno.modo == ModoAdorno.visual) continue;
        final clave = adorno.modo == ModoAdorno.enlazado ? adorno.inventarioId! : null;
        if (clave != null && _articulos.containsKey(clave)) {
          c.update(clave, (n) => n + 1, ifAbsent: () => 1);
        } else if (clave == null) {
          total += adorno.precioCentavos ?? 0;
        }
        continue;
      }
      if (_articulos.containsKey(col.inventarioId)) c.update(col.inventarioId, (n) => n + 1, ifAbsent: () => 1);
    }
    for (final MapEntry(:key, :value) in c.entries) {
      total += _articulos[key]!.linea(value).subtotalCentavos;
    }
    return total;
  }

  /// Carga una plantilla. Devuelve cuántos artículos se omitieron (borrados
  /// del catálogo o sin unidades ese día).
  int usarPlantilla(PlantillaMaqueta p) {
    _elementos.clear();
    // Cada configuración de adorno de la plantilla vuelve como adorno propio.
    final deLaPlantilla = <String, String>{};
    for (final c in p.colocaciones) {
      final adorno = c.adorno;
      if (adorno == null) continue;
      final firma = c.inventarioId;
      if (deLaPlantilla.containsKey(firma)) continue;
      final nuevo = AdornoMaqueta(
        id: 'a${_siguienteAdorno++}',
        tipo: adorno.tipo,
        colores: adorno.colores,
        modo: adorno.modo,
        inventarioId: adorno.inventarioId,
        precioCentavos: adorno.precioCentavos,
        conLazo: adorno.conLazo,
      );
      _adornos = [..._adornos, nuevo];
      deLaPlantilla[firma] = nuevo.clave;
    }
    if (deLaPlantilla.isNotEmpty) _construirArticulos();
    var omitidos = 0;
    for (final c in p.colocaciones) {
      final a = _articulos[deLaPlantilla[c.inventarioId] ?? c.inventarioId];
      if (a == null || !_hayUnidad(a)) {
        omitidos++;
        continue;
      }
      _elementos.add(ElementoLienzo(
        uid: _siguienteUid++,
        articulo: a,
        centro: Offset(c.x, c.y),
        escala: c.escala,
        rotacion: c.rotacion,
      ));
    }
    envio = p.envioCentavos;
    presupuesto = p.presupuestoCentavos;
    seleccionado = null;
    modo = ModoMaqueta.miEspacio;
    notifyListeners();
    return omitidos;
  }

  /// Agrega la composición actual a las plantillas (la pantalla la guarda).
  PlantillaMaqueta guardarPlantilla(String nombre) {
    final p = PlantillaMaqueta(
      nombre: nombre,
      presupuestoCentavos: presupuesto,
      envioCentavos: envio,
      colocaciones: [
        for (final e in _elementos)
          Colocacion(e.articulo.id, e.centro.dx, e.centro.dy,
              escala: e.escala, rotacion: e.rotacion, adorno: e.articulo.adorno),
      ],
    );
    _plantillas.insert(0, p);
    notifyListeners();
    return p;
  }

  void quitarPlantilla(PlantillaMaqueta p) {
    _plantillas.remove(p);
    notifyListeners();
  }
}

/// Una maqueta por cuenta mientras la app está abierta: al volver del
/// Cotizador sigue igual.
final proveedorMaqueta = Provider.family<MaquetaControlador, String>((ref, uid) {
  final c = MaquetaControlador();
  ref.onDispose(c.dispose);
  return c;
});
