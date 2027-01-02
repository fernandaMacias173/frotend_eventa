import 'package:cloud_firestore/cloud_firestore.dart';

/// Documento principal de un negocio en `Negocios/{uid}` (DERCAS 22.1).
class Negocio {
  const Negocio({
    required this.nombre,
    required this.correo,
    required this.telefono,
    this.logoPath = '',
    this.rubro = '',
    this.categorias = const <String>[],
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
    this.resincronizarEn,
    this.accesoWeb = false,
  });

  final String nombre;
  final String correo;
  final String telefono;
  final String logoPath;
  final String rubro;
  final List<String> categorias;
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

  /// v2.27: orden de soporte para reconectar y limpiar la caché local. Solo
  /// la escribe el Worker; la app nunca la guarda (no va en [aMapa]).
  final Timestamp? resincronizarEn;

  /// v2.30: plan con App Web. Solo lo cambia el superadministrador; la app
  /// lo lee (v2.37: sin él, las salidas de la Maqueta llevan "Creado con
  /// EventaFlex") y nunca lo guarda (no va en [aMapa]).
  final bool accesoWeb;

  Map<String, dynamic> aMapa() => <String, dynamic>{
        'nombre': nombre,
        'correo': correo,
        'telefono': telefono,
        'logoPath': logoPath,
        'rubro': rubro,
        'categorias': categorias,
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

  /// Mapa de alta (DERCAS 22.1 y 23): las marcas de tiempo usan la hora del
  /// servidor, nunca el reloj del dispositivo; las reglas exigen `request.time`.
  static Map<String, dynamic> mapaRegistro({
    required String nombre,
    required String correo,
    required String telefono,
    required String rubro,
    required List<String> categorias,
  }) {
    final ahora = FieldValue.serverTimestamp();
    return <String, dynamic>{
      'nombre': nombre,
      'correo': correo,
      'telefono': telefono,
      'logoPath': '',
      'rubro': rubro,
      'categorias': categorias,
      'clausulas': const <String>[],
      'limiteProduccionDiario': 0,
      'umbralAmarillo': 80,
      'umbralRecurrente': 1,
      'umbralVip': 5,
      'estado': 'activo',
      'ultimoAcceso': ahora,
      'consentimientos': <String, Object>{
        'terminos': ahora,
        'privacidad': ahora,
        'responsable': ahora,
      },
      'creadoEn': ahora,
      'actualizadoEn': ahora,
    };
  }

  /// Copia con el logo comercial actualizado (tras subirlo a Cloudinary).
  Negocio conLogo(String nuevoLogo) => Negocio(
        nombre: nombre,
        correo: correo,
        telefono: telefono,
        logoPath: nuevoLogo,
        rubro: rubro,
        categorias: categorias,
        clausulas: clausulas,
        limiteProduccionDiario: limiteProduccionDiario,
        umbralAmarillo: umbralAmarillo,
        umbralRecurrente: umbralRecurrente,
        umbralVip: umbralVip,
        estado: estado,
        ultimoAcceso: ultimoAcceso,
        consentimientos: consentimientos,
        creadoEn: creadoEn,
        actualizadoEn: actualizadoEn,
        resincronizarEn: resincronizarEn,
        accesoWeb: accesoWeb,
      );

  factory Negocio.desdeMapa(Map<String, dynamic> mapa) {
    final consentimientosRaw =
        (mapa['consentimientos'] as Map<String, dynamic>?) ?? <String, dynamic>{};
    return Negocio(
      nombre: mapa['nombre'] as String? ?? '',
      correo: mapa['correo'] as String? ?? '',
      telefono: mapa['telefono'] as String? ?? '',
      logoPath: mapa['logoPath'] as String? ?? '',
      rubro: mapa['rubro'] as String? ?? '',
      categorias: (mapa['categorias'] as List?)?.cast<String>() ??
          const <String>[],
      clausulas: (mapa['clausulas'] as List?)?.cast<String>() ??
          const <String>[],
      limiteProduccionDiario:
          (mapa['limiteProduccionDiario'] as num?)?.toInt() ?? 0,
      umbralAmarillo: (mapa['umbralAmarillo'] as num?)?.toInt() ?? 80,
      umbralRecurrente: (mapa['umbralRecurrente'] as num?)?.toInt() ?? 1,
      umbralVip: (mapa['umbralVip'] as num?)?.toInt() ?? 5,
      estado: mapa['estado'] as String? ?? '',
      ultimoAcceso: mapa['ultimoAcceso'] as Timestamp? ?? Timestamp.now(),
      consentimientos: consentimientosRaw
          .map((clave, valor) => MapEntry(clave, valor as Timestamp)),
      creadoEn: mapa['creadoEn'] as Timestamp? ?? Timestamp.now(),
      actualizadoEn: mapa['actualizadoEn'] as Timestamp? ?? Timestamp.now(),
      resincronizarEn: mapa['resincronizarEn'] as Timestamp?,
      accesoWeb: mapa['accesoWeb'] == true,
    );
  }
}
