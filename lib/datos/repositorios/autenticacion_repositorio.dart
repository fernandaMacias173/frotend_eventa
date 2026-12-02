import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../modelos/negocio.dart';

/// Contrato de autenticacion usado por la UI (F1).
abstract class AutenticacionRepositorio {
  Stream<User?> get cambiosEstado;
  User? get usuarioActual;

  Future<void> registrar({
    required String nombre,
    required String correo,
    required String telefono,
    required String contrasena,
  });

  Future<void> iniciarSesion({
    required String correo,
    required String contrasena,
  });

  Future<void> cerrarSesion();

  Future<void> recuperarContrasena(String correo);
}

/// Implementacion real con Firebase Auth + Firestore.
class AutenticacionRepositorioFirebase implements AutenticacionRepositorio {
  AutenticacionRepositorioFirebase({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  @override
  Stream<User?> get cambiosEstado => _auth.authStateChanges();

  @override
  User? get usuarioActual => _auth.currentUser;

  @override
  Future<void> registrar({
    required String nombre,
    required String correo,
    required String telefono,
    required String contrasena,
  }) async {
    final credencial = await _auth.createUserWithEmailAndPassword(
      email: correo.trim(),
      password: contrasena,
    );
    final uid = credencial.user!.uid;
    final ahora = Timestamp.now();
    final negocio = Negocio(
      nombre: nombre.trim(),
      correo: correo.trim(),
      telefono: telefono.trim(),
      ultimoAcceso: ahora,
      consentimientos: <String, Timestamp>{
        'terminos': ahora,
        'privacidad': ahora,
        'responsable': ahora,
      },
      creadoEn: ahora,
      actualizadoEn: ahora,
    );
    try {
      await _firestore.collection('Negocios').doc(uid).set(negocio.aMapa());
    } catch (error) {
      // Evitar usuario huerfano si falla la creacion del documento.
      try {
        await credencial.user?.delete();
      } catch (_) {
        // Ignorar: el usuario ya quedo creado; se informa el error original.
      }
      rethrow;
    }
  }

  @override
  Future<void> iniciarSesion({
    required String correo,
    required String contrasena,
  }) async {
    final credencial = await _auth.signInWithEmailAndPassword(
      email: correo.trim(),
      password: contrasena,
    );
    final uid = credencial.user!.uid;
    await _firestore.collection('Negocios').doc(uid).set(
      <String, dynamic>{'ultimoAcceso': Timestamp.now()},
      SetOptions(merge: true),
    );
  }

  @override
  Future<void> cerrarSesion() async {
    await _auth.signOut();
  }

  @override
  Future<void> recuperarContrasena(String correo) async {
    await _auth.sendPasswordResetEmail(email: correo.trim());
  }
}

/// Implementacion falsa para pruebas y entornos sin Firebase inicializado.
class AutenticacionRepositorioFalso implements AutenticacionRepositorio {
  @override
  Stream<User?> get cambiosEstado => Stream<User?>.value(null);

  @override
  User? get usuarioActual => null;

  @override
  Future<void> registrar({
    required String nombre,
    required String correo,
    required String telefono,
    required String contrasena,
  }) async {}

  @override
  Future<void> iniciarSesion({
    required String correo,
    required String contrasena,
  }) async {}

  @override
  Future<void> cerrarSesion() async {}

  @override
  Future<void> recuperarContrasena(String correo) async {}
}

final proveedorAutenticacionRepositorio =
    Provider<AutenticacionRepositorio>((ref) {
  if (Firebase.apps.isEmpty) {
    return AutenticacionRepositorioFalso();
  }
  return AutenticacionRepositorioFirebase();
});
