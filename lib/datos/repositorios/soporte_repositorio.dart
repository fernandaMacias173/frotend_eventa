import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../logica/soporte.dart';
import 'catalogo_repositorio.dart' show ResultadoEscritura, esperarEscritura;

/// Solicitud de "Ayuda de acceso" enviada sin sesión (DERCAS 22.1, v2.11).
class SolicitudPublica {
  const SolicitudPublica({
    required this.nombreNegocio,
    required this.correoContacto,
    required this.telefonoContacto,
    required this.tipo,
    required this.mensaje,
  });

  final String nombreNegocio;
  final String correoContacto;
  final String telefonoContacto;
  final TipoProblema tipo;
  final String mensaje;

  /// Campos exactos que aceptan las reglas para `origen: pre_login`.
  Map<String, Object> aMapa() => {
        'nombreNegocio': nombreNegocio.trim(),
        'correoContacto': correoContacto.trim(),
        'telefonoContacto': telefonoContacto.trim(),
        'categoria': tipo.categoria,
        'prioridad': tipo.prioridad,
        'origen': OrigenSoporte.preLogin,
        'mensaje': mensaje.trim(),
        'estado': 'abierto',
      };
}

/// Solicitud del negocio con sesión (F8). `negocioId` lo pone el repositorio.
class SolicitudNegocio {
  const SolicitudNegocio({
    required this.nombreNegocio,
    required this.categoria,
    required this.prioridad,
    required this.mensaje,
    this.correoContacto = '',
    this.telefonoContacto = '',
    this.subtipo = '',
  });

  final String nombreNegocio;
  final String categoria;
  final String prioridad;
  final String mensaje;
  final String correoContacto;
  final String telefonoContacto;

  /// v2.27: tipo del reporte técnico; solo se envía con categoría técnica.
  final String subtipo;

  /// Campos del contrato para `origen: app_autenticada`; el contacto vacío
  /// no se envía (las reglas lo validan solo si existe).
  Map<String, Object> aMapa(String negocioId) => {
        'negocioId': negocioId,
        'nombreNegocio': nombreNegocio.trim(),
        'categoria': categoria,
        'prioridad': prioridad,
        'origen': OrigenSoporte.appAutenticada,
        'mensaje': mensaje.trim(),
        'estado': 'abierto',
        if (correoContacto.trim().isNotEmpty) 'correoContacto': correoContacto.trim(),
        if (telefonoContacto.trim().isNotEmpty) 'telefonoContacto': telefonoContacto.trim(),
        if (categoria == 'tecnico' && subtipo.isNotEmpty) 'subtipo': subtipo,
      };
}

/// Solicitud propia ya enviada, con la respuesta del superadministrador.
class TicketSoporte {
  const TicketSoporte({
    required this.id,
    required this.mensaje,
    required this.estado,
    required this.prioridad,
    required this.categoria,
    this.respuesta = '',
    this.creadoEn,
  });

  final String id;
  final String mensaje;
  final String estado;
  final String prioridad;
  final String categoria;
  final String respuesta;
  final DateTime? creadoEn;

  factory TicketSoporte.desdeMapa(String id, Map<String, dynamic> m) => TicketSoporte(
        id: id,
        mensaje: m['mensaje'] as String? ?? '',
        estado: m['estado'] as String? ?? 'abierto',
        prioridad: m['prioridad'] as String? ?? PrioridadSoporte.media,
        categoria: m['categoria'] as String? ?? 'consulta',
        respuesta: m['respuesta'] as String? ?? '',
        creadoEn: (m['creadoEn'] as Timestamp?)?.toDate(),
      );
}

/// Resultado del envío: id del ticket y si ya llegó al servidor.
typedef EnvioSoporte = ({String id, ResultadoEscritura resultado});

abstract class SoporteRepositorio {
  /// Crea la solicitud sin sesión. Solo se puede crear: nadie sin sesión la
  /// vuelve a leer.
  Future<EnvioSoporte> enviarPublico(SolicitudPublica s);

  /// Crea una solicitud del negocio autenticado (F8).
  Future<EnvioSoporte> enviarDelNegocio(SolicitudNegocio s);

  /// Solicitudes propias, la más reciente primero.
  Stream<List<TicketSoporte>> observarPropias();
}

class SoporteRepositorioFirebase implements SoporteRepositorio {
  SoporteRepositorioFirebase({FirebaseFirestore? firestore, FirebaseAuth? auth})
      : _inyectado = firestore,
        _authInyectado = auth;

  final FirebaseFirestore? _inyectado;
  final FirebaseAuth? _authInyectado;
  FirebaseFirestore get _firestore => _inyectado ?? FirebaseFirestore.instance;
  FirebaseAuth get _auth => _authInyectado ?? FirebaseAuth.instance;

  String get _uid {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw FirebaseAuthException(code: 'user-token-expired');
    return uid;
  }

  @override
  Future<EnvioSoporte> enviarDelNegocio(SolicitudNegocio s) async {
    final ref = _firestore.collection('Soporte').doc();
    final resultado = await esperarEscritura(
      ref.set({...s.aMapa(_uid), 'creadoEn': FieldValue.serverTimestamp()}),
    );
    return (id: ref.id, resultado: resultado);
  }

  /// Las reglas no son filtros: la consulta debe pedir solo `negocioId == uid`.
  @override
  Stream<List<TicketSoporte>> observarPropias() => _firestore
      .collection('Soporte')
      .where('negocioId', isEqualTo: _uid)
      .snapshots()
      .map((c) => c.docs.map((d) => TicketSoporte.desdeMapa(d.id, d.data())).toList()
        ..sort((a, b) => (b.creadoEn ?? DateTime(2100)).compareTo(a.creadoEn ?? DateTime(2100))));

  @override
  Future<EnvioSoporte> enviarPublico(SolicitudPublica s) async {
    final ref = _firestore.collection('Soporte').doc();
    final resultado = await esperarEscritura(
      ref.set({...s.aMapa(), 'creadoEn': FieldValue.serverTimestamp()}),
    );
    return (id: ref.id, resultado: resultado);
  }
}

final proveedorSoporteRepositorio = Provider<SoporteRepositorio>(
  (ref) => SoporteRepositorioFirebase(),
);
