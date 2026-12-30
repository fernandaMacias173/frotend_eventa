import 'package:firebase_auth/firebase_auth.dart';

import '../textos_app.dart';

/// Mensajes de error amigables para Firebase y red, en el idioma elegido
/// (DERCAS 19.8; en español dicen lo mismo que antes).
class ErroresApp {
  ErroresApp._();

  static String mensajeFirebase(Object error) {
    if (error is FirebaseAuthException) {
      return _mensajeAuth(error.code);
    }
    if (error is FirebaseException) {
      if (error.code == 'permission-denied') {
        return textosActuales.errorSinPermiso;
      }
      if (error.code == 'unavailable' || error.code == 'deadline-exceeded') {
        return textosActuales.errorSinConexion;
      }
      return textosActuales.errorGuardar;
    }
    final texto = error.toString().toLowerCase();
    if (texto.contains('network') ||
        texto.contains('socket') ||
        texto.contains('timeout') ||
        texto.contains('clientexception')) {
      return textosActuales.errorSinConexion;
    }
    return textosActuales.errorGeneral;
  }

  static String _mensajeAuth(String codigo) {
    switch (codigo) {
      case 'email-already-in-use':
        return textosActuales.errorCorreoEnUso;
      case 'invalid-email':
        return textosActuales.errorCorreoFormato;
      // La política de contraseñas de Firebase Auth exige 8 caracteres.
      case 'weak-password':
      case 'password-does-not-meet-requirements':
        return textosActuales.errorContrasenaDebil;
      // Mismo mensaje exista o no la cuenta (sin enumeración de correos).
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return textosActuales.errorCredenciales;
      case 'user-disabled':
        return textosActuales.errorCuentaDeshabilitada;
      case 'too-many-requests':
        return textosActuales.errorDemasiadosIntentos;
      case 'network-request-failed':
        return textosActuales.errorSinConexion;
      case 'operation-not-allowed':
        return textosActuales.errorRegistroDeshabilitado;
      default:
        return textosActuales.errorAutenticacion;
    }
  }
}
