import 'package:firebase_auth/firebase_auth.dart';

/// Mensajes de error amigables en español para Firebase y red.
class ErroresApp {
  ErroresApp._();

  static String mensajeFirebase(Object error) {
    if (error is FirebaseAuthException) {
      return _mensajeAuth(error.code);
    }
    if (error is FirebaseException) {
      if (error.code == 'permission-denied') {
        return 'No tienes permiso para realizar esta acción.';
      }
      if (error.code == 'unavailable' || error.code == 'deadline-exceeded') {
        return 'Sin conexión a internet. Verifica tu red e inténtalo de nuevo.';
      }
      return 'Ocurrió un error al guardar los datos. Inténtalo de nuevo.';
    }
    final texto = error.toString().toLowerCase();
    if (texto.contains('network') ||
        texto.contains('socket') ||
        texto.contains('timeout') ||
        texto.contains('clientexception')) {
      return 'Sin conexión a internet. Verifica tu red e inténtalo de nuevo.';
    }
    return 'Ocurrió un error. Inténtalo de nuevo.';
  }

  static String _mensajeAuth(String codigo) {
    switch (codigo) {
      case 'email-already-in-use':
        return 'Ese correo ya está registrado. Inicia sesión o recupera tu '
            'contraseña.';
      case 'invalid-email':
        return 'El correo no tiene un formato válido.';
      case 'weak-password':
        return 'La contraseña es muy débil. Usa al menos 6 caracteres.';
      // Mismo mensaje exista o no la cuenta (sin enumeración de correos).
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Correo o contraseña incorrectos.';
      case 'user-disabled':
        return 'Esta cuenta está deshabilitada. Contacta soporte.';
      case 'too-many-requests':
        return 'Demasiados intentos. Espera un momento e inténtalo de nuevo.';
      case 'network-request-failed':
        return 'Sin conexión a internet. Verifica tu red e inténtalo de nuevo.';
      case 'operation-not-allowed':
        return 'El registro con correo y contraseña no está habilitado.';
      default:
        return 'Ocurrió un error de autenticación. Inténtalo de nuevo.';
    }
  }
}
