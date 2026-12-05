import 'package:cloud_firestore/cloud_firestore.dart';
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

/// Resultado del envío: id del ticket y si ya llegó al servidor.
typedef EnvioSoporte = ({String id, ResultadoEscritura resultado});

abstract class SoporteRepositorio {
  /// Crea la solicitud sin sesión. Solo se puede crear: nadie sin sesión la
  /// vuelve a leer.
  Future<EnvioSoporte> enviarPublico(SolicitudPublica s);
}

class SoporteRepositorioFirebase implements SoporteRepositorio {
  SoporteRepositorioFirebase({FirebaseFirestore? firestore}) : _inyectado = firestore;

  final FirebaseFirestore? _inyectado;
  FirebaseFirestore get _firestore => _inyectado ?? FirebaseFirestore.instance;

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
