import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Cuenta con sesión en la App Web. [web] es true solo si la sesión viene del
/// custom token del Worker (marca `canal: 'web'`, DERCAS 24.3).
class CuentaWeb {
  const CuentaWeb({required this.uid, required this.correo, required this.web});

  final String uid;
  final String correo;
  final bool web;
}

/// Sesión de Firebase Auth vista desde la App Web (v2.30).
abstract class SesionWebRepositorio {
  /// Cambia al iniciar o cerrar sesión y al canjear el token del Worker.
  Stream<CuentaWeb?> get cambios;

  /// ID token actual, o null sin sesión.
  Future<String?> tokenId();

  /// Cambia la sesión de contraseña por la sesión web marcada.
  Future<void> canjear(String token);

  Future<void> cerrar();
}

class SesionWebFirebase implements SesionWebRepositorio {
  SesionWebFirebase({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  // idTokenChanges (no authStateChanges): el canje conserva el mismo uid y
  // solo cambia el token.
  @override
  Stream<CuentaWeb?> get cambios => _auth.idTokenChanges().asyncMap((u) async {
        if (u == null) return null;
        final datos = await u.getIdTokenResult();
        return CuentaWeb(uid: u.uid, correo: u.email ?? '', web: datos.claims?['canal'] == 'web');
      });

  @override
  Future<String?> tokenId() async => _auth.currentUser?.getIdToken(true);

  @override
  Future<void> canjear(String token) => _auth.signInWithCustomToken(token);

  @override
  Future<void> cerrar() => _auth.signOut();
}

final proveedorSesionWebRepositorio = Provider<SesionWebRepositorio>((ref) => SesionWebFirebase());
