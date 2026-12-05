import 'package:cloud_firestore/cloud_firestore.dart';

import '../../logica/finanzas.dart';

/// Gasto de un evento en `Negocios/{uid}/Eventos/{id}/Gastos/{id}`
/// (DERCAS 11 y 22.1). Los ayudantes son gastos de tipo `ayudante`.
class Gasto {
  const Gasto({
    required this.id,
    required this.concepto,
    required this.tipo,
    required this.montoCentavos,
    required this.fecha,
    this.nombreAyudante = '',
  });

  final String id;
  final String concepto;
  final String tipo;
  final int montoCentavos;
  final Timestamp fecha;
  final String nombreAyudante;

  bool get esAyudante => tipo == TiposGasto.ayudante;

  MovimientoGasto get movimiento => MovimientoGasto(tipo: tipo, montoCentavos: montoCentavos);

  /// `nombreAyudante` solo existe si el tipo es `ayudante` (reglas B2).
  Map<String, Object> aMapa() => {
        'concepto': concepto,
        'tipo': tipo,
        'montoCentavos': montoCentavos,
        'fecha': fecha,
        if (esAyudante) 'nombreAyudante': nombreAyudante,
      };

  factory Gasto.desdeMapa(String id, Map<String, dynamic> m) => Gasto(
        id: id,
        concepto: m['concepto'] as String? ?? '',
        tipo: m['tipo'] as String? ?? TiposGasto.otro,
        montoCentavos: (m['montoCentavos'] as num?)?.toInt() ?? 0,
        fecha: m['fecha'] as Timestamp? ?? Timestamp.now(),
        nombreAyudante: m['nombreAyudante'] as String? ?? '',
      );
}
