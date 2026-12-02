import 'package:cloud_firestore/cloud_firestore.dart';

/// Documento principal de un negocio en `Negocios/{uid}` (DERCAS 22.1).
class Negocio {
  const Negocio({
    required this.nombre,
    required this.correo,
    required this.telefono,
    this.logoPath = '',
    this.clausulas = const <String>[],
    this.limiteProduccionDiario = 0,
    this.umbralAmarillo = 80,
    this.umbralRecurrente = 1,
    this.umbralVip = 5,
    this.estado = 'activo',
    required this.ultimoAcceso,
    required this.consentimientos,
    required this.creadoEn,
    required this.actualizadoEn,
  });

  final String nombre;
  final String correo;
  final String telefono;
  final String logoPath;
  final List<String> clausulas;
  final int limiteProduccionDiario;
  final int umbralAmarillo;
  final int umbralRecurrente;
  final int umbralVip;
  final String estado;
  final Timestamp ultimoAcceso;
  final Map<String, Timestamp> consentimientos;
  final Timestamp creadoEn;
  final Timestamp actualizadoEn;

  Map<String, dynamic> aMapa() => <String, dynamic>{
        'nombre': nombre,
        'correo': correo,
        'telefono': telefono,
        'logoPath': logoPath,
        'clausulas': clausulas,
        'limiteProduccionDiario': limiteProduccionDiario,
        'umbralAmarillo': umbralAmarillo,
        'umbralRecurrente': umbralRecurrente,
        'umbralVip': umbralVip,
        'estado': estado,
        'ultimoAcceso': ultimoAcceso,
        'consentimientos': consentimientos,
        'creadoEn': creadoEn,
        'actualizadoEn': actualizadoEn,
      };

  factory Negocio.desdeMapa(Map<String, dynamic> mapa) {
    final consentimientosRaw =
        (mapa['consentimientos'] as Map<String, dynamic>?) ?? <String, dynamic>{};
    return Negocio(
      nombre: mapa['nombre'] as String? ?? '',
      correo: mapa['correo'] as String? ?? '',
      telefono: mapa['telefono'] as String? ?? '',
      logoPath: mapa['logoPath'] as String? ?? '',
      clausulas: (mapa['clausulas'] as List?)?.cast<String>() ??
          const <String>[],
      limiteProduccionDiario:
          (mapa['limiteProduccionDiario'] as num?)?.toInt() ?? 0,
      umbralAmarillo: (mapa['umbralAmarillo'] as num?)?.toInt() ?? 80,
      umbralRecurrente: (mapa['umbralRecurrente'] as num?)?.toInt() ?? 1,
      umbralVip: (mapa['umbralVip'] as num?)?.toInt() ?? 5,
      estado: mapa['estado'] as String? ?? 'activo',
      ultimoAcceso: mapa['ultimoAcceso'] as Timestamp? ?? Timestamp.now(),
      consentimientos: consentimientosRaw
          .map((clave, valor) => MapEntry(clave, valor as Timestamp)),
      creadoEn: mapa['creadoEn'] as Timestamp? ?? Timestamp.now(),
      actualizadoEn: mapa['actualizadoEn'] as Timestamp? ?? Timestamp.now(),
    );
  }
}
