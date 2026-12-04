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

  /// Campos que edita el dueño. `categoria` y `totalEventos` los mantiene el
  /// sistema al confirmar o finalizar eventos (DERCAS 10).
  Map<String, Object> camposEditables() => {
    'nombre': nombre.trim(),
    'whatsapp': whatsapp,
    'correo': correo.trim(),
    'identificacion': identificacion.trim(),
    'direccionReferencia': direccionReferencia.trim(),
    'notas': notas.trim(),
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
  );
}
