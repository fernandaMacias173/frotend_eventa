/// Reglas puras del cotizador, estados, capacidad y métricas
/// (DERCAS 11, 13, 14 y 15). Sin Flutter ni Firebase.
library;

import '../core/utilidades/fechas.dart';

/// Estados guardados en `Eventos.estado` (DERCAS 22.1, v2.8 añade `enviado`).
class EstadosEvento {
  EstadosEvento._();
  static const borrador = 'borrador';
  static const enviado = 'enviado';
  static const reservaParcial = 'reservaParcial';
  static const confirmado = 'confirmado';
  static const finalizado = 'finalizado';
  static const cancelado = 'cancelado';

  static const etiquetas = <String, String>{
    borrador: 'Borrador',
    enviado: 'Enviada',
    reservaParcial: 'Reserva parcial',
    confirmado: 'Confirmada',
    finalizado: 'Finalizada',
    cancelado: 'Cancelada',
  };

  /// Solo Reserva parcial y Confirmado ocupan agenda y stock (RN-02).
  static bool bloqueaCapacidad(String estado) =>
      estado == reservaParcial || estado == confirmado;

  /// Eventos que suman para la categoría del cliente (DERCAS 10).
  static bool cuentaParaCliente(String estado) =>
      estado == confirmado || estado == finalizado;

  /// Finalizado y Cancelado no se editan (DERCAS 15).
  static bool cerrado(String estado) => estado == finalizado || estado == cancelado;

  /// Cambio que se aplica a `Clientes.totalEventos` al pasar de un estado a otro.
  static int deltaCliente(String anterior, String nuevo) =>
      (cuentaParaCliente(nuevo) ? 1 : 0) - (cuentaParaCliente(anterior) ? 1 : 0);

  /// Transición automática por pagos (DERCAS 15): pagado ≥ total → Confirmado;
  /// 0 < pagado < total → Reserva parcial; sin pagos se queda en Borrador/Enviada.
  static String porPagos({
    required String actual,
    required int totalCentavos,
    required int pagadoCentavos,
  }) {
    if (cerrado(actual)) return actual;
    if (pagadoCentavos <= 0) {
      return actual == enviado ? enviado : borrador;
    }
    return pagadoCentavos >= totalCentavos ? confirmado : reservaParcial;
  }
}

/// Línea del cotizador (copia del ítem del catálogo al cotizar).
class LineaCotizacion {
  const LineaCotizacion({
    required this.inventarioId,
    required this.nombre,
    required this.precioUnitarioCentavos,
    this.cantidad = 1,
    this.duracion = 1,
    this.reglaCobro = 'unidad',
    this.control = 'ninguno',
    this.descuentosVolumen = const [],
    this.estimado = false,
  });

  final String inventarioId;
  final String nombre;
  final int precioUnitarioCentavos;
  final int cantidad;

  /// Horas (regla `hora`) o días (regla `dia`) cobrados; 1 en las demás
  /// reglas (DERCAS v2.9, 13 y 22.1).
  final int duracion;
  final String reglaCobro;
  final String control;

  /// `{desdeCantidad: int, porcentaje: number}` (DERCAS 22.1).
  final List<Map<String, dynamic>> descuentosVolumen;

  /// Precio estimado de un adorno rápido de la Maqueta (12.7, v2.36): se
  /// marca en el Cotizador y en la proforma hasta que el dueño lo confirma.
  final bool estimado;

  /// Línea con el precio confirmado por el dueño: quita la marca de estimado.
  LineaCotizacion conPrecioConfirmado(int precioCentavos) => LineaCotizacion(
    inventarioId: inventarioId,
    nombre: nombre,
    precioUnitarioCentavos: precioCentavos,
    cantidad: cantidad,
    duracion: duracion,
    reglaCobro: reglaCobro,
    control: control,
    descuentosVolumen: descuentosVolumen,
  );

  /// Solo `hora` y `dia` multiplican por la duración.
  bool get usaDuracion => reglaCobro == 'hora' || reglaCobro == 'dia';

  LineaCotizacion con({int? cantidad, int? duracion}) => LineaCotizacion(
    inventarioId: inventarioId,
    nombre: nombre,
    precioUnitarioCentavos: precioUnitarioCentavos,
    cantidad: cantidad ?? this.cantidad,
    duracion: duracion ?? this.duracion,
    reglaCobro: reglaCobro,
    control: control,
    descuentosVolumen: descuentosVolumen,
    estimado: estimado,
  );

  int get brutoCentavos =>
      precioUnitarioCentavos * cantidad * (usaDuracion ? duracion : 1);

  /// Días que este ítem ocupa stock desde [fechaClave] (DERCAS v2.9, 14):
  /// un ítem `stock` alquilado por días bloquea `duracion` días seguidos;
  /// todo lo demás ocupa solo el día del evento.
  List<String> diasOcupados(String fechaClave) =>
      control == 'stock' && reglaCobro == 'dia' && duracion > 1
      ? [for (var i = 0; i < duracion; i++) Fechas.sumarDias(fechaClave, i)]
      : [fechaClave];

  /// Mayor porcentaje cuyo `desdeCantidad` alcanza la cantidad.
  double get porcentajeVolumen {
    double mejor = 0;
    for (final d in descuentosVolumen) {
      final desde = (d['desdeCantidad'] as num?)?.toInt() ?? 0;
      final p = (d['porcentaje'] as num?)?.toDouble() ?? 0;
      if (desde > 0 && cantidad >= desde && p > mejor) mejor = p;
    }
    return mejor.clamp(0, 100).toDouble();
  }

  /// Subtotal con descuento por volumen, redondeado al centavo (mitad hacia arriba).
  int get subtotalCentavos {
    final basisPoints = (porcentajeVolumen * 100).round(); // 12,5 % → 1250
    return (brutoCentavos * (10000 - basisPoints) + 5000) ~/ 10000;
  }

  Map<String, Object> aMapa() => {
    'inventarioId': inventarioId,
    'nombre': nombre,
    'cantidad': cantidad,
    'duracion': usaDuracion ? duracion : 1,
    'precioUnitarioCentavos': precioUnitarioCentavos,
    'reglaCobro': reglaCobro,
    'control': control,
    'subtotalCentavos': subtotalCentavos,
    // Opcional (22.1, v2.36): ausente = precio confirmado.
    if (estimado) 'estimado': true,
  };

  factory LineaCotizacion.desdeMapa(Map<String, dynamic> m) => LineaCotizacion(
    inventarioId: m['inventarioId'] as String? ?? '',
    nombre: m['nombre'] as String? ?? '',
    precioUnitarioCentavos: (m['precioUnitarioCentavos'] as num?)?.toInt() ?? 0,
    cantidad: (m['cantidad'] as num?)?.toInt() ?? 1,
    // Eventos anteriores a v2.9 guardaban `horas` (0 si no era por hora).
    duracion: ((m['duracion'] ?? m['horas']) as num? ?? 1).toInt().clamp(
      1,
      1 << 30,
    ),
    reglaCobro: m['reglaCobro'] as String? ?? 'unidad',
    control: m['control'] as String? ?? 'ninguno',
    estimado: m['estimado'] == true,
  );
}

class Totales {
  const Totales({required this.subtotal, required this.descuento, required this.total, this.envio = 0});
  final int subtotal;
  final int descuento;

  /// Envío cobrado al cliente (v2.23); 0 si es cortesía o no hay envío.
  final int envio;
  final int total;

  /// Descuento general sobre la suma de subtotales (DERCAS 13), sin pasar de
  /// ella. El envío cobrado se suma después: el descuento no lo toca (v2.23).
  factory Totales.de(List<LineaCotizacion> lineas, int descuentoCentavos, {Envio envio = Envio.ninguno}) {
    final subtotal = lineas.fold<int>(0, (s, l) => s + l.subtotalCentavos);
    final descuento = descuentoCentavos.clamp(0, subtotal);
    final cobrado = envio.cobradoCentavos;
    return Totales(subtotal: subtotal, descuento: descuento, envio: cobrado, total: subtotal - descuento + cobrado);
  }
}

/// Transporte / envío de la cotización (DERCAS 13 y 22.1, v2.23). Es un
/// cobro al cliente; los gastos de transporte del dueño van en `Gastos`.
class Envio {
  const Envio({this.gratis = false, this.costoCentavos = 0, this.concepto = ''});

  /// Evento sin envío (los anteriores a v2.23).
  static const ninguno = Envio();
  static const cortesia = Envio(gratis: true);
  static const maxConcepto = 80;
  static const maxCentavos = 100000000;

  final bool gratis;
  final int costoCentavos;
  final String concepto;

  bool get cobrado => !gratis && costoCentavos > 0;
  bool get definido => gratis || cobrado;
  int get cobradoCentavos => cobrado ? costoCentavos : 0;

  /// Error del envío a cobrar, o null si es válido (mismos límites que las reglas).
  static String? validar({required String concepto, required int? centavos}) {
    final c = concepto.trim();
    if (centavos == null || centavos <= 0) return 'Escribe el monto del envío (mayor que 0).';
    if (centavos > maxCentavos) return 'El monto del envío es demasiado alto.';
    if (c.isEmpty) return 'Escribe el concepto o la zona del envío.';
    if (c.length > maxConcepto) return 'El concepto admite hasta $maxConcepto caracteres.';
    return null;
  }

  /// Campos de Firestore; vacío si no hay envío.
  Map<String, Object> aMapa() => !definido
      ? const {}
      : {
          'envioGratis': gratis,
          'costoEnvioCentavos': cobradoCentavos,
          'conceptoEnvio': gratis ? '' : concepto.trim(),
        };

  static const campos = ['envioGratis', 'costoEnvioCentavos', 'conceptoEnvio'];

  factory Envio.deMapa(Map<String, dynamic> m) {
    final gratis = m['envioGratis'] == true;
    final costo = (m['costoEnvioCentavos'] as num?)?.toInt() ?? 0;
    if (gratis) return cortesia;
    return Envio(costoCentavos: costo, concepto: m['conceptoEnvio'] as String? ?? '');
  }
}

/// Método de cada pago (v2.23). Vacío en pagos anteriores: "Sin especificar".
class MetodosPago {
  MetodosPago._();

  static const efectivo = 'efectivo';
  static const transferencia = 'transferencia';
  static const todos = [efectivo, transferencia];

  /// Suma lo cobrado por método, en el orden Efectivo, Transferencia y
  /// Sin especificar; omite los métodos sin cobros.
  static Map<String, int> sumar(Iterable<({String metodo, int centavos})> pagos) {
    final suma = <String, int>{};
    for (final p in pagos) {
      final m = todos.contains(p.metodo) ? p.metodo : '';
      suma[m] = (suma[m] ?? 0) + p.centavos;
    }
    return {for (final m in [...todos, '']) m: ?suma[m]};
  }

  static String etiqueta(String metodo) => switch (metodo) {
        efectivo => 'Efectivo',
        transferencia => 'Transferencia',
        _ => 'Sin especificar',
      };
}

/// Lo mínimo de un evento para calcular capacidad.
class OcupacionEvento {
  const OcupacionEvento({
    required this.id,
    required this.fechaClave,
    required this.estado,
    required this.lineas,
  });
  final String id;
  final String fechaClave;
  final String estado;
  final List<LineaCotizacion> lineas;

  bool get tieneProduccion => lineas.any((l) => l.control == 'produccion');
}

class ResultadoCapacidad {
  const ResultadoCapacidad({
    required this.pedidosProduccion,
    required this.limiteProduccion,
    required this.faltantesStock,
  });

  /// Pedidos de producción que ya cuentan ese día (sin el actual).
  final int pedidosProduccion;
  final int limiteProduccion;

  /// Nombre del ítem → unidades disponibles cuando se piden más.
  final Map<String, int> faltantesStock;

  bool get superaProduccion =>
      limiteProduccion > 0 && pedidosProduccion >= limiteProduccion;
}

/// Unidades de stock ocupadas por día e ítem, contando alquileres por días.
class UsoStock {
  UsoStock._(this._uso);
  final Map<String, Map<String, int>> _uso;

  /// Solo recibe eventos que ya bloquean capacidad (RN-02).
  factory UsoStock.de(Iterable<OcupacionEvento> eventos) {
    final uso = <String, Map<String, int>>{};
    for (final e in eventos) {
      for (final l in e.lineas.where((l) => l.control == 'stock')) {
        for (final dia in l.diasOcupados(e.fechaClave)) {
          uso
              .putIfAbsent(dia, () => {})
              .update(l.inventarioId, (n) => n + l.cantidad, ifAbsent: () => l.cantidad);
        }
      }
    }
    return UsoStock._(uso);
  }

  int en(String dia, String inventarioId) => _uso[dia]?[inventarioId] ?? 0;
  Iterable<String> get dias => _uso.keys;
  Map<String, int> delDia(String dia) => _uso[dia] ?? const {};
}

class Capacidad {
  Capacidad._();

  /// Unidades libres de cada ítem `stock` ese día (v2.18, insignia del
  /// Cotizador): stockTotal menos lo que ocupan los eventos que bloquean.
  static Map<String, int> libres({
    required String fechaClave,
    required Iterable<OcupacionEvento> eventos,
    required Map<String, int> stockTotales,
    String? excluirId,
  }) {
    final usado = UsoStock.de(
      eventos.where((e) => e.id != excluirId && EstadosEvento.bloqueaCapacidad(e.estado)),
    );
    return {
      for (final s in stockTotales.entries)
        s.key: (s.value - usado.en(fechaClave, s.key)).clamp(0, s.value < 0 ? 0 : s.value),
    };
  }

  /// Valida una cotización contra el disponible del día (DERCAS 14).
  /// [stockTotales]: inventarioId → stockTotal de los ítems `stock`.
  static ResultadoCapacidad validar({
    required String fechaClave,
    required List<LineaCotizacion> lineas,
    required Iterable<OcupacionEvento> eventos,
    required Map<String, int> stockTotales,
    required int limiteProduccionDiario,
    String? excluirId,
  }) {
    final cuentan = eventos.where(
      (e) => e.id != excluirId && EstadosEvento.bloqueaCapacidad(e.estado),
    );
    // Producción: solo el día del evento. Stock: cada día que cubre el
    // alquiler, propio o de otros eventos (DERCAS v2.9, 14).
    var pedidos = 0;
    final usado = UsoStock.de(cuentan);
    for (final e in cuentan) {
      if (e.fechaClave == fechaClave && e.tieneProduccion) pedidos++;
    }
    // Varias líneas pueden ser del mismo artículo (piezas de la maqueta con
    // precio propio, v2.29): se suman por día e inventarioId y el faltante
    // se informa con el nombre de la primera línea de ese artículo.
    final pedido = <String, Map<String, int>>{};
    final nombres = <String, String>{};
    for (final l in lineas.where((l) => l.control == 'stock')) {
      nombres.putIfAbsent(l.inventarioId, () => l.nombre);
      for (final dia in l.diasOcupados(fechaClave)) {
        (pedido[dia] ??= {}).update(l.inventarioId, (n) => n + l.cantidad, ifAbsent: () => l.cantidad);
      }
    }
    final faltantes = <String, int>{};
    for (final MapEntry(key: dia, value: porItem) in pedido.entries) {
      for (final MapEntry(key: id, value: cantidad) in porItem.entries) {
        final disponible = (stockTotales[id] ?? 0) - usado.en(dia, id);
        if (cantidad > disponible) {
          final nombre = nombres[id]!;
          final previo = faltantes[nombre];
          final libre = disponible < 0 ? 0 : disponible;
          faltantes[nombre] = previo == null || libre < previo ? libre : previo;
        }
      }
    }
    final incluyeProduccion = lineas.any((l) => l.control == 'produccion');
    return ResultadoCapacidad(
      pedidosProduccion: incluyeProduccion ? pedidos : 0,
      limiteProduccion: incluyeProduccion ? limiteProduccionDiario : 0,
      faltantesStock: faltantes,
    );
  }
}

/// Lo mínimo de un evento para el Dashboard.
class ResumenEvento {
  const ResumenEvento({
    required this.fechaClave,
    required this.estado,
    required this.totalCentavos,
    required this.pagadoCentavos,
  });
  final String fechaClave;
  final String estado;
  final int totalCentavos;
  final int pagadoCentavos;
}

class Metricas {
  const Metricas({
    required this.ingresosMes,
    required this.porCobrar,
    required this.pendientes,
    required this.proximos,
  });
  final int ingresosMes;
  final int porCobrar;
  final int pendientes;
  final int proximos;

  /// [hoy] es la fechaClave de hoy (AAAA-MM-DD, Ecuador).
  factory Metricas.calcular(Iterable<ResumenEvento> eventos, String hoy) {
    final mes = hoy.substring(0, 7);
    var ingresos = 0, porCobrar = 0, pendientes = 0, proximos = 0;
    for (final e in eventos) {
      if (EstadosEvento.cuentaParaCliente(e.estado) && e.fechaClave.startsWith(mes)) {
        ingresos += e.pagadoCentavos;
      }
      if (e.estado == EstadosEvento.reservaParcial) {
        porCobrar += (e.totalCentavos - e.pagadoCentavos).clamp(0, e.totalCentavos);
      }
      if (e.estado == EstadosEvento.borrador || e.estado == EstadosEvento.enviado) {
        pendientes++;
      }
      if (EstadosEvento.bloqueaCapacidad(e.estado) && e.fechaClave.compareTo(hoy) >= 0) {
        proximos++;
      }
    }
    return Metricas(
      ingresosMes: ingresos,
      porCobrar: porCobrar,
      pendientes: pendientes,
      proximos: proximos,
    );
  }
}

/// Claves del mapa de líneas del Cotizador (v2.29). Un artículo normal usa
/// su `inventarioId`; las demás líneas del mismo artículo (piezas con precio
/// propio) usan otra clave, para que no se pisen.
class ClavesLinea {
  /// Al reabrir una cotización guardada: la línea con el nombre del
  /// catálogo (o, si ninguna lo tiene, la primera) toma el `inventarioId`;
  /// las demás, `linea:<posición>`.
  static Map<String, LineaCotizacion> desdeGuardadas(
    List<LineaCotizacion> lineas,
    Map<String, String> nombresCatalogo,
  ) {
    final principal = <String, int>{};
    for (final (i, l) in lineas.indexed) {
      // Pieza libre (v2.29) o adorno (v2.36): su id no está en el Inventario.
      if (esPropia(l.inventarioId)) continue;
      final actual = principal[l.inventarioId];
      final coincide = l.nombre == nombresCatalogo[l.inventarioId];
      if (actual == null || (coincide && lineas[actual].nombre != nombresCatalogo[l.inventarioId])) {
        principal[l.inventarioId] = i;
      }
    }
    return {
      for (final (i, l) in lineas.indexed)
        esPropia(l.inventarioId) || principal[l.inventarioId] != i ? 'linea:$i' : l.inventarioId: l,
    };
  }

  /// true si la clave es la de un artículo normal (no una pieza ni otra
  /// línea del mismo artículo).
  static bool esPrincipal(String clave, LineaCotizacion l) =>
      clave == l.inventarioId && !esPropia(l.inventarioId);

  /// `pieza:<id>` (pieza nueva, v2.29) o `adorno:<id>` (adorno con precio
  /// estimado, v2.36): líneas sin documento en `Inventario`.
  static bool esPropia(String inventarioId) =>
      inventarioId.startsWith('pieza:') || inventarioId.startsWith('adorno:');
}
