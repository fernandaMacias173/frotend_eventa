import 'package:cloud_firestore/cloud_firestore.dart';

import '../../logica/cotizacion.dart';
import '../../logica/ubicacion.dart';

/// Pago registrado (DERCAS 22.1). Se guarda con la hora del dispositivo
/// porque Firestore no admite serverTimestamp dentro de listas.
class Pago {
  const Pago({
    required this.id,
    required this.montoCentavos,
    required this.fecha,
    this.nota = '',
    this.metodoPago = '',
  });
  final String id;
  final int montoCentavos;
  final Timestamp fecha;
  final String nota;

  /// `efectivo` o `transferencia` (v2.23); vacío en pagos anteriores.
  final String metodoPago;

  Map<String, Object> aMapa() => {
    'id': id,
    'montoCentavos': montoCentavos,
    'fecha': fecha,
    'nota': nota,
    if (metodoPago.isNotEmpty) 'metodoPago': metodoPago,
  };

  factory Pago.desdeMapa(Map<String, dynamic> m) => Pago(
    id: m['id'] as String? ?? '',
    montoCentavos: (m['montoCentavos'] as num?)?.toInt() ?? 0,
    fecha: m['fecha'] as Timestamp? ?? Timestamp.now(),
    nota: m['nota'] as String? ?? '',
    metodoPago: m['metodoPago'] as String? ?? '',
  );
}

/// Cotización / evento en `Negocios/{uid}/Eventos/{id}` (DERCAS 15 y 22.1).
class Evento {
  const Evento({
    required this.id,
    required this.clienteId,
    required this.clienteNombre,
    required this.fecha,
    required this.fechaClave,
    this.estado = EstadosEvento.borrador,
    this.items = const [],
    this.descuentoCentavos = 0,
    this.descuentoMotivo = '',
    this.totalCentavos = 0,
    this.pagos = const [],
    this.totalPagadoCentavos = 0,
    this.lugar = '',
    this.notas = '',
    this.direccionReferencia = '',
    this.latitud,
    this.longitud,
    this.envio = Envio.ninguno,
  });

  final String id;
  final String clienteId;
  final String clienteNombre;
  final Timestamp fecha;
  final String fechaClave;
  final String estado;
  final List<LineaCotizacion> items;
  final int descuentoCentavos;
  final String descuentoMotivo;
  final int totalCentavos;
  final List<Pago> pagos;
  final int totalPagadoCentavos;
  final String lugar;
  final String notas;
  final String direccionReferencia;

  /// Coordenadas GPS opcionales de este evento (DERCAS 14.1, F12).
  final double? latitud;
  final double? longitud;

  Coordenadas? get gps => Coordenadas.desde(latitud, longitud);

  /// Transporte cobrado al cliente o de cortesía (v2.23).
  final Envio envio;

  int get saldoCentavos =>
      (totalCentavos - totalPagadoCentavos).clamp(0, totalCentavos);

  OcupacionEvento get ocupacion =>
      OcupacionEvento(id: id, fechaClave: fechaClave, estado: estado, lineas: items);

  ResumenEvento get resumen => ResumenEvento(
    fechaClave: fechaClave,
    estado: estado,
    totalCentavos: totalCentavos,
    pagadoCentavos: totalPagadoCentavos,
  );

  /// Campos de la cotización (sin creadoEn/actualizadoEn).
  Map<String, Object> aMapa() => {
    'clienteId': clienteId,
    'clienteNombre': clienteNombre,
    'fecha': fecha,
    'fechaClave': fechaClave,
    'estado': estado,
    'items': items.map((l) => l.aMapa()).toList(),
    'descuentoCentavos': descuentoCentavos,
    'descuentoMotivo': descuentoMotivo,
    'totalCentavos': totalCentavos,
    'pagos': pagos.map((p) => p.aMapa()).toList(),
    'totalPagadoCentavos': totalPagadoCentavos,
    'lugar': lugar,
    'notas': notas,
    'direccionReferencia': direccionReferencia,
    ...?gps?.aMapa(),
    ...envio.aMapa(),
  };

  factory Evento.desdeMapa(String id, Map<String, dynamic> m) => Evento(
    id: id,
    clienteId: m['clienteId'] as String? ?? '',
    clienteNombre: m['clienteNombre'] as String? ?? '',
    fecha: m['fecha'] as Timestamp? ?? Timestamp.now(),
    fechaClave: m['fechaClave'] as String? ?? '',
    estado: m['estado'] as String? ?? EstadosEvento.borrador,
    items: ((m['items'] as List?) ?? const [])
        .whereType<Map>()
        .map((i) => LineaCotizacion.desdeMapa(Map<String, dynamic>.from(i)))
        .toList(),
    descuentoCentavos: (m['descuentoCentavos'] as num?)?.toInt() ?? 0,
    descuentoMotivo: m['descuentoMotivo'] as String? ?? '',
    totalCentavos: (m['totalCentavos'] as num?)?.toInt() ?? 0,
    pagos: ((m['pagos'] as List?) ?? const [])
        .whereType<Map>()
        .map((p) => Pago.desdeMapa(Map<String, dynamic>.from(p)))
        .toList(),
    totalPagadoCentavos: (m['totalPagadoCentavos'] as num?)?.toInt() ?? 0,
    lugar: m['lugar'] as String? ?? '',
    notas: m['notas'] as String? ?? '',
    direccionReferencia: m['direccionReferencia'] as String? ?? '',
    latitud: Coordenadas.deMapa(m)?.latitud,
    longitud: Coordenadas.deMapa(m)?.longitud,
    envio: Envio.deMapa(m),
  );

  Evento copiar({String? estado, List<Pago>? pagos, int? totalPagadoCentavos}) =>
      Evento(
        id: id,
        clienteId: clienteId,
        clienteNombre: clienteNombre,
        fecha: fecha,
        fechaClave: fechaClave,
        estado: estado ?? this.estado,
        items: items,
        descuentoCentavos: descuentoCentavos,
        descuentoMotivo: descuentoMotivo,
        totalCentavos: totalCentavos,
        pagos: pagos ?? this.pagos,
        totalPagadoCentavos: totalPagadoCentavos ?? this.totalPagadoCentavos,
        lugar: lugar,
        notas: notas,
        direccionReferencia: direccionReferencia,
        latitud: latitud,
        longitud: longitud,
        envio: envio,
      );
}
