import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../logica/validacion_perfil.dart';
import '../modelos/negocio.dart';

abstract class PerfilRepositorio {
  Stream<Negocio?> observar();
  Future<void> guardar(CambiosPerfil cambios);
}

/// Lista cerrada: nunca serializar todo Negocio para editar el perfil.
Map<String, Object> camposActualizacionPerfil(CambiosPerfil cambios) {
  if (!cambios.valido) throw ArgumentError('Revisa los datos del perfil.');
  return {
    'nombre': cambios.nombre.trim(),
    'telefono': cambios.telefono.trim(),
    'clausulas': cambios.clausulas.map((texto) => texto.trim()).toList(),
    'limiteProduccionDiario': cambios.limiteProduccionDiario,
    'actualizadoEn': FieldValue.serverTimestamp(),
  };
}

class PerfilRepositorioFirebase implements PerfilRepositorio {
  PerfilRepositorioFirebase({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  String get _uid {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw FirebaseAuthException(code: 'user-token-expired');
    }
    return uid;
  }

  @override
  Stream<Negocio?> observar() async* {
    final uid = _uid;
    final referencia = _firestore.collection('Negocios').doc(uid);
    final inicial = await referencia.get(
      const GetOptions(source: Source.server),
    );
    if (_uid != uid) throw FirebaseAuthException(code: 'user-token-expired');
    yield inicial.exists ? Negocio.desdeMapa(inicial.data()!) : null;
    // No habilitar el shell con un estado activo procedente solo de caché.
    await for (final documento in referencia.snapshots(
      includeMetadataChanges: true,
    )) {
      if (_uid != uid) throw FirebaseAuthException(code: 'user-token-expired');
      if (documento.metadata.isFromCache) continue;
      final datos = documento.data();
      yield datos == null ? null : Negocio.desdeMapa(datos);
    }
  }

  @override
  Future<void> guardar(CambiosPerfil cambios) async {
    final uid = _uid;
    final referencia = _firestore.collection('Negocios').doc(uid);
    final campos = camposActualizacionPerfil(cambios);
    // Transacción: no crea documentos, no confirma sin servidor y valida estado.
    await _firestore.runTransaction((transaccion) async {
      final documento = await transaccion.get(referencia);
      if (_uid != uid || documento.data()?['estado'] != 'activo') {
        throw FirebaseException(
          plugin: 'cloud_firestore',
          code: 'permission-denied',
        );
      }
      transaccion.update(referencia, campos);
    });
  }
}

final proveedorPerfilRepositorio = Provider<PerfilRepositorio>(
  (ref) => PerfilRepositorioFirebase(),
);
