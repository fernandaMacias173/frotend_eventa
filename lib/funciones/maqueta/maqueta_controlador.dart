import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show Offset;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../datos/modelos/item_inventario.dart';
import '../../datos/servicios/maqueta_local.dart';
import '../../logica/cotizacion.dart';
import '../../logica/maqueta/dibujo_sugerido.dart';
import '../../logica/maqueta/plantilla_maqueta.dart';
import '../../logica/maqueta/presupuesto_maqueta.dart';

enum ModoMaqueta { miEspacio, plantillas }

/// Un artículo del catálogo real tal como se dibuja en la maqueta.
class ArticuloMaqueta {
  ArticuloMaqueta(this.item, {this.recorte}) : dibujo = dibujoSugerido(item.nombre, item.categoria);
  final ItemInventario item;
  final RecorteArticulo? recorte;

  /// Dibujo vectorial de respaldo (y del modo rápido); null = ícono.
  final Dibujo? dibujo;

  String get id => item.id;
  bool get tieneFoto => item.fotoPath.startsWith('https://');

  /// Ancho / alto con que se dibuja: el recorte manda; la foto se muestra
  /// como tarjeta cuadrada; el dibujo, con su proporción.
  double proporcion({required bool modoRapido}) {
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
  const ResultadoMaqueta({required this.cantidades, required this.fechaClave, required this.envioCentavos});

  /// inventarioId → unidades en el lienzo.
  final Map<String, int> cantidades;
  final String? fechaClave;
  final int envioCentavos;
}

/// Estado de la Maqueta Visual (DERCAS 12.7), en memoria mientras la app
/// está abierta. No escribe en Firestore: solo lee el catálogo y la agenda.
class MaquetaControlador extends ChangeNotifier {
  final List<ElementoLienzo> _elementos = [];
  Map<String, ArticuloMaqueta> _articulos = {};
  Map<String, RecorteArticulo> _recortes = {};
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

  /// Artículos activos del catálogo, en el orden del catálogo.
  List<ArticuloMaqueta> get articulos => _articulos.values.toList();

  List<ArticuloMaqueta> deCategoria(String? c) =>
      c == null ? articulos : articulos.where((a) => a.item.categoria == c).toList();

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
    _articulos = {
      for (final i in items.where((i) => i.activo)) i.id: ArticuloMaqueta(i, recorte: _recortes[i.id]),
    };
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

  void cargarGuardado({required Map<String, RecorteArticulo> recortes, required List<PlantillaMaqueta> plantillas}) {
    _recortes = Map.of(recortes);
    _plantillas = List.of(plantillas);
    _refrescarArticulos();
    notifyListeners();
  }

  void _refrescarArticulos() {
    _articulos = {for (final a in _articulos.values) a.id: ArticuloMaqueta(a.item, recorte: _recortes[a.id])};
    for (final e in _elementos) {
      final a = _articulos[e.articulo.id];
      if (a != null) e.articulo = a;
    }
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

  int usados(String id) => _elementos.where((e) => e.articulo.id == id).length;

  /// Unidades que aún se pueden colocar (null = sin límite).
  int? disponible(ArticuloMaqueta a) => disponibleEnMaqueta(
        control: a.item.control,
        libresDelDia: _libres[a.id],
        usados: usados(a.id),
        produccionLlena: _produccionLlena,
      );

  /// Máximo de unidades del artículo ese día (para el aviso de agotado).
  int maximo(ArticuloMaqueta a) => _libres[a.id] ?? 0;

  /// inventarioId → cantidad, en el orden en que se colocaron.
  Map<String, int> get cantidades {
    final c = <String, int>{};
    for (final e in _elementos) {
      c.update(e.articulo.id, (n) => n + 1, ifAbsent: () => 1);
    }
    return c;
  }

  /// Material calculado como el Cotizador: precio por regla de cobro y
  /// descuentos por volumen (DERCAS 13).
  int get materiales {
    var total = 0;
    for (final MapEntry(:key, :value) in cantidades.entries) {
      total += lineaDe(_articulos[key]!.item, value).subtotalCentavos;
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

  ResultadoMaqueta get resultado => ResultadoMaqueta(cantidades: cantidades, fechaClave: fechaClave, envioCentavos: envio);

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
    for (final col in p.colocaciones) {
      if (_articulos.containsKey(col.inventarioId)) c.update(col.inventarioId, (n) => n + 1, ifAbsent: () => 1);
    }
    var total = 0;
    for (final MapEntry(:key, :value) in c.entries) {
      total += lineaDe(_articulos[key]!.item, value).subtotalCentavos;
    }
    return total;
  }

  /// Carga una plantilla. Devuelve cuántos artículos se omitieron (borrados
  /// del catálogo o sin unidades ese día).
  int usarPlantilla(PlantillaMaqueta p) {
    _elementos.clear();
    var omitidos = 0;
    for (final c in p.colocaciones) {
      final a = _articulos[c.inventarioId];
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
        for (final e in _elementos) Colocacion(e.articulo.id, e.centro.dx, e.centro.dy, escala: e.escala, rotacion: e.rotacion),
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
