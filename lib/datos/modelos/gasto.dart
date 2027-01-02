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
    this.anulado = false,
    this.anuladoEn,
    this.motivoAnulacion = '',
    this.reemplazadoPor = '',
    this.corrigeA = '',
  });

  final String id;
  final String concepto;
  final String tipo;
  final int montoCentavos;
  final Timestamp fecha;
  final String nombreAyudante;

  /// Anulación trazable (v2.35, DERCAS 11 y 22.1): el gasto sigue visible,
  /// no suma y ya no cambia. Los campos de anulación los escribe
  /// `GastosRepositorio.anular`, nunca el alta.
  final bool anulado;
  final Timestamp? anuladoEn;
  final String motivoAnulacion;

  /// Id del gasto corregido que lo reemplaza (vacío si solo se anuló).
  final String reemplazadoPor;

  /// En un gasto corregido: id del original anulado (vacío en un alta normal).
  final String corrigeA;

  bool get esAyudante => tipo == TiposGasto.ayudante;
  bool get esCorreccion => corrigeA.isNotEmpty;

  MovimientoGasto get movimiento => MovimientoGasto(tipo: tipo, montoCentavos: montoCentavos, anulado: anulado);

  /// `nombreAyudante` solo existe si el tipo es `ayudante` (reglas B2).
  Map<String, Object> aMapa() => {
        'concepto': concepto,
        'tipo': tipo,
        'montoCentavos': montoCentavos,
        'fecha': fecha,
        if (esAyudante) 'nombreAyudante': nombreAyudante,
        if (esCorreccion) 'corrigeA': corrigeA,
      };

  factory Gasto.desdeMapa(String id, Map<String, dynamic> m) => Gasto(
        id: id,
        concepto: m['concepto'] as String? ?? '',
        tipo: m['tipo'] as String? ?? TiposGasto.otro,
        montoCentavos: (m['montoCentavos'] as num?)?.toInt() ?? 0,
        fecha: m['fecha'] as Timestamp? ?? Timestamp.now(),
        nombreAyudante: m['nombreAyudante'] as String? ?? '',
        anulado: m['anulado'] == true,
        anuladoEn: m['anuladoEn'] as Timestamp?,
        motivoAnulacion: m['motivoAnulacion'] as String? ?? '',
        reemplazadoPor: m['reemplazadoPor'] as String? ?? '',
        corrigeA: m['corrigeA'] as String? ?? '',
      );

  /// Copia como gasto corregido de [original] (nuevo id, enlazado).
  Gasto comoCorreccionDe(String id, String original) => Gasto(
        id: id,
        concepto: concepto,
        tipo: tipo,
        montoCentavos: montoCentavos,
        fecha: fecha,
        nombreAyudante: nombreAyudante,
        corrigeA: original,
      );
}
