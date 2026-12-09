import '../../logica/ubicacion.dart';

/// Cliente en `Negocios/{uid}/Clientes/{id}` (DERCAS 22.1).
class Cliente {
  const Cliente({
    required this.id,
    required this.nombre,
    required this.whatsapp,
    this.correo = '',
    this.identificacion = '',
    this.direccionReferencia = '',
    this.notas = '',
    this.categoria = 'nuevo',
    this.totalEventos = 0,
    this.latitud,
    this.longitud,
    this.esVipManual = false,
  });

  final String id;
  final String nombre;
  final String whatsapp;
  final String correo;
  final String identificacion;
  final String direccionReferencia;
  final String notas;
  final String categoria;
  final int totalEventos;

  /// Coordenadas GPS opcionales de la entrega (DERCAS 14.1, F12).
  final double? latitud;
  final double? longitud;

  Coordenadas? get gps => Coordenadas.desde(latitud, longitud);

  /// VIP marcado a mano por el dueño (v2.24). `false` = clasificación
  /// automática por eventos. Solo se guarda cuando es `true`.
  final bool esVipManual;

  /// Campos que edita el dueño. `categoria` y `totalEventos` los mantiene el
  /// sistema al confirmar o finalizar eventos (DERCAS 10).
  Map<String, Object> camposEditables() => {
    'nombre': nombre.trim(),
    'whatsapp': whatsapp,
    'correo': correo.trim(),
    'identificacion': identificacion.trim(),
    'direccionReferencia': direccionReferencia.trim(),
    'notas': notas.trim(),
    ...?gps?.aMapa(),
    if (esVipManual) 'esVipManual': true,
  };

  Cliente conEventos(int total, String categoria) => Cliente(
    id: id,
    nombre: nombre,
    whatsapp: whatsapp,
    correo: correo,
    identificacion: identificacion,
    direccionReferencia: direccionReferencia,
    notas: notas,
    categoria: categoria,
    totalEventos: total,
    latitud: latitud,
    longitud: longitud,
    esVipManual: esVipManual,
  );

  factory Cliente.desdeMapa(String id, Map<String, dynamic> mapa) => Cliente(
    id: id,
    nombre: mapa['nombre'] as String? ?? '',
    whatsapp: mapa['whatsapp'] as String? ?? '',
    correo: mapa['correo'] as String? ?? '',
    identificacion: mapa['identificacion'] as String? ?? '',
    direccionReferencia: mapa['direccionReferencia'] as String? ?? '',
    notas: mapa['notas'] as String? ?? '',
    categoria: mapa['categoria'] as String? ?? 'nuevo',
    totalEventos: (mapa['totalEventos'] as num?)?.toInt() ?? 0,
    latitud: Coordenadas.deMapa(mapa)?.latitud,
    longitud: Coordenadas.deMapa(mapa)?.longitud,
    esVipManual: mapa['esVipManual'] == true,
  );
}
