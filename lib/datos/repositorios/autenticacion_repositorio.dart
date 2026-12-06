import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../logica/rubros.dart';
import '../modelos/negocio.dart';

/// Contrato de autenticacion usado por la UI (F1).
abstract class AutenticacionRepositorio {
  Stream<User?> get cambiosEstado;
  User? get usuarioActual;

  Future<void> registrar({
    required String nombre,
    required String correo,
    required String telefono,
    required String rubro,
    required String contrasena,
  });

  Future<void> iniciarSesion({
    required String correo,
    required String contrasena,
  });

  Future<void> cerrarSesion();

  Future<void> recuperarContrasena(String correo);

  /// Confirma la identidad con la contraseña antes de una acción sensible
  /// (eliminar la cuenta, DERCAS 18 y B4).
  Future<void> reautenticar(String contrasena);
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
    required String rubro,
    required String contrasena,
  }) async {
    final credencial = await _auth.createUserWithEmailAndPassword(
      email: correo.trim(),
      password: contrasena,
    );
    final uid = credencial.user!.uid;
    try {
      // Marcas de tiempo con la hora del servidor (evidencia LOPDP, DERCAS 18).
      await _firestore.collection('Negocios').doc(uid).set(
        Negocio.mapaRegistro(
          nombre: nombre.trim(),
          correo: correo.trim(),
          telefono: telefono.trim(),
          rubro: rubro.trim(),
          // Punto de partida editable desde el perfil (RN-01).
          categorias: Rubros.categoriasSugeridas(rubro.trim()),
        ),
      );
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
    // El último acceso es informativo: si falla (negocio suspendido, sin red
    // o sin documento) no debe impedir la sesión; AccesoNegocio muestra el
    // estado real del negocio.
    try {
      await _firestore.collection('Negocios').doc(uid).set(
        <String, dynamic>{'ultimoAcceso': FieldValue.serverTimestamp()},
        SetOptions(merge: true),
      );
    } catch (_) {
      // Ignorado a propósito.
    }
  }

  @override
  Future<void> cerrarSesion() async {
    await _auth.signOut();
  }

  @override
  Future<void> recuperarContrasena(String correo) async {
    await _auth.sendPasswordResetEmail(email: correo.trim());
  }

  @override
  Future<void> reautenticar(String contrasena) async {
    final usuario = _auth.currentUser;
    final correo = usuario?.email;
    if (usuario == null || correo == null) {
      throw FirebaseAuthException(code: 'user-not-found');
    }
    await usuario.reauthenticateWithCredential(
      EmailAuthProvider.credential(email: correo, password: contrasena),
    );
  }
}

/// Doble de pruebas mediante override explícito; nunca se elige en ejecución real.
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
    required String rubro,
    required String contrasena,
  }) async {
    ultimoRubro = rubro;
  }

  /// Rubro recibido en el último registro (solo para pruebas).
  String? ultimoRubro;

  @override
  Future<void> iniciarSesion({
    required String correo,
    required String contrasena,
  }) async {}

  @override
  Future<void> cerrarSesion() async {}

  @override
  Future<void> recuperarContrasena(String correo) async {}

  /// Contraseña aceptada por el doble (solo para pruebas).
  String contrasenaValida = 'secreta123';

  @override
  Future<void> reautenticar(String contrasena) async {
    if (contrasena != contrasenaValida) {
      throw FirebaseAuthException(code: 'wrong-password');
    }
  }
}

final proveedorAutenticacionRepositorio =
    Provider<AutenticacionRepositorio>((ref) {
  return AutenticacionRepositorioFirebase();
});
