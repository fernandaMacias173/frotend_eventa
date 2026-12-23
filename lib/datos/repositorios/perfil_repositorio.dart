import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/textos_app.dart';
import '../../logica/acceso_offline.dart';
import '../../logica/logo_negocio.dart';
import '../../logica/validacion_perfil.dart';
import '../modelos/negocio.dart';

abstract class PerfilRepositorio {
  Stream<Negocio?> observar();
  Future<void> guardar(CambiosPerfil cambios);

  /// Guarda la URL segura del logo comercial en `logoPath`.
  Future<void> guardarLogo(String url);
}

/// Lista cerrada: nunca serializar todo Negocio para editar el perfil.
Map<String, Object> camposActualizacionPerfil(CambiosPerfil cambios) {
  if (!cambios.valido) throw ArgumentError(textosActuales.perfilRevisaDatos);
  return {
    'nombre': cambios.nombre.trim(),
    'telefono': cambios.telefono.trim(),
    'clausulas': cambios.clausulas.map((texto) => texto.trim()).toList(),
    'limiteProduccionDiario': cambios.limiteProduccionDiario,
    'rubro': cambios.rubro.trim(),
    'categorias': cambios.categorias.map((texto) => texto.trim()).toList(),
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
    Negocio? inicial;
    try {
      final servidor = await referencia.get(
        const GetOptions(source: Source.server),
      );
      inicial = servidor.exists ? Negocio.desdeMapa(servidor.data()!) : null;
    } on FirebaseException catch (error) {
      // Sin red (DERCAS 16): se usa la caché solo si el último estado
      // conocido fue 'activo'; sin caché útil se informa la falta de conexión.
      if (error.code != 'unavailable') rethrow;
      final datos = await _estadoEnCache(referencia);
      if (datos == null) rethrow;
      inicial = Negocio.desdeMapa(datos);
    }
    if (_uid != uid) throw FirebaseAuthException(code: 'user-token-expired');
    yield inicial;
    // Revalidación en segundo plano: al volver la red llega el snapshot del
    // servidor; si el negocio fue suspendido, el acceso se bloquea de inmediato.
    await for (final documento in referencia.snapshots(
      includeMetadataChanges: true,
    )) {
      if (_uid != uid) throw FirebaseAuthException(code: 'user-token-expired');
      final datos = documento.data();
      if (!accesoPermitidoDesdeCache(
        desdeCache: documento.metadata.isFromCache,
        estado: datos?['estado'] as String?,
      )) {
        continue;
      }
      yield datos == null ? null : Negocio.desdeMapa(datos);
    }
  }

  /// Último documento conocido en caché, o null si no existe o no hay caché.
  Future<Map<String, dynamic>?> _estadoEnCache(
    DocumentReference<Map<String, dynamic>> referencia,
  ) async {
    try {
      final cache = await referencia.get(const GetOptions(source: Source.cache));
      return cache.data();
    } on FirebaseException {
      return null;
    }
  }

  @override
  Future<void> guardar(CambiosPerfil cambios) =>
      _actualizar(camposActualizacionPerfil(cambios));

  @override
  Future<void> guardarLogo(String url) {
    if (!LogoNegocio.urlValida(url, _uid)) {
      throw ArgumentError(textosActuales.perfilLogoNoValido);
    }
    return _actualizar({
      'logoPath': url,
      'actualizadoEn': FieldValue.serverTimestamp(),
    });
  }

  Future<void> _actualizar(Map<String, Object> campos) async {
    final uid = _uid;
    final referencia = _firestore.collection('Negocios').doc(uid);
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

/// Rubro del negocio en vivo: al cambiarlo en Perfil, el ambiente de
/// Catálogo, Cotizador y Clientes se actualiza al instante (19.7).
final proveedorRubroNegocio = StreamProvider<String>(
  (ref) => ref.watch(proveedorPerfilRepositorio).observar().map((n) => n?.rubro ?? ''),
);
