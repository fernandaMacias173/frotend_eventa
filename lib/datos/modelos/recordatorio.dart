import 'package:cloud_firestore/cloud_firestore.dart';

import '../../logica/alertas.dart';

/// Recordatorio en `Negocios/{uid}/Recordatorios/{id}` (DERCAS 9 y 22.1).
class Recordatorio {
  const Recordatorio({
    required this.id,
    required this.titulo,
    required this.fechaHora,
    this.completado = false,
    this.eventoId = '',
  });

  final String id;
  final String titulo;
  final DateTime fechaHora;
  final bool completado;

  /// Evento al que pertenece la tarea; vacío si es general.
  final String eventoId;

  TareaAviso get tarea => TareaAviso(
        id: id,
        titulo: titulo,
        fechaHora: fechaHora,
        completado: completado,
        eventoId: eventoId,
      );

  /// `eventoId` es opcional: solo se guarda si la tarea es de un evento.
  Map<String, Object> aMapa() => {
        'titulo': titulo,
        'fechaHora': Timestamp.fromDate(fechaHora),
        'completado': completado,
        if (eventoId.isNotEmpty) 'eventoId': eventoId,
      };

  factory Recordatorio.desdeMapa(String id, Map<String, dynamic> m) => Recordatorio(
        id: id,
        titulo: m['titulo'] as String? ?? '',
        fechaHora: (m['fechaHora'] as Timestamp?)?.toDate() ?? DateTime.now(),
        completado: m['completado'] as bool? ?? false,
        eventoId: m['eventoId'] as String? ?? '',
      );
}
