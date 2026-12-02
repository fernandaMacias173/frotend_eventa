import 'package:firebase_auth/firebase_auth.dart';

/// Mensajes de error amigables en espanol para Firebase y red.
class ErroresApp {
  ErroresApp._();

  static String mensajeFirebase(Object error) {
    if (error is FirebaseAuthException) {
      return _mensajeAuth(error.code);
    }
    if (error is FirebaseException) {
      if (error.code == 'permission-denied') {
        return 'No tienes permiso para realizar esta accion.';
      }
      if (error.code == 'unavailable') {
        return 'Sin conexion a internet. Verifica tu red e intentalo de nuevo.';
      }
      return 'Ocurrio un error al guardar los datos. Intentalo de nuevo.';
    }
    final texto = error.toString().toLowerCase();
    if (texto.contains('network') || texto.contains('socket')) {
      return 'Sin conexion a internet. Verifica tu red e intentalo de nuevo.';
    }
    return 'Ocurrio un error. Intentalo de nuevo.';
  }

  static String _mensajeAuth(String codigo) {
    switch (codigo) {
      case 'email-already-in-use':
        return 'Ese correo ya esta registrado. Inicia sesion o recupera tu '
            'contrasena.';
      case 'invalid-email':
        return 'El correo no tiene un formato valido.';
      case 'weak-password':
        return 'La contrasena es muy debil. Usa al menos 6 caracteres.';
      case 'user-not-found':
        return 'No existe una cuenta con ese correo.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Correo o contrasena incorrectos.';
      case 'user-disabled':
        return 'Esta cuenta esta deshabilitada. Contacta soporte.';
      case 'too-many-requests':
        return 'Demasiados intentos. Espera un momento e intentalo de nuevo.';
      case 'network-request-failed':
        return 'Sin conexion a internet. Verifica tu red e intentalo de nuevo.';
      case 'operation-not-allowed':
        return 'El registro con correo y contrasena no esta habilitado.';
      default:
        return 'Ocurrio un error de autenticacion. Intentalo de nuevo.';
    }
  }
}
