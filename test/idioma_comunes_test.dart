// Mensajes comunes en español e inglés (DERCAS 19.8, v2.32): errores de
// Firebase y de red, bloqueo del teléfono y avisos compartidos. Se traducen
// en su origen con el idioma vigente; en español dicen lo mismo que antes.
import 'package:eventaflex/core/idioma.dart';
import 'package:eventaflex/core/plataforma.dart';
import 'package:eventaflex/core/utilidades/errores.dart';
import 'package:eventaflex/datos/repositorios/catalogo_repositorio.dart';
import 'package:eventaflex/datos/servicios/seguridad_servicio.dart';
import 'package:eventaflex/funciones/cotizador/acciones_evento.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() => IdiomaActual.usar('es'));

  FirebaseAuthException auth(String codigo) => FirebaseAuthException(code: codigo);
  FirebaseException firestore(String codigo) => FirebaseException(plugin: 'cloud_firestore', code: codigo);

  test('en español los mensajes son los de siempre', () {
    IdiomaActual.usar('es');
    expect(ErroresApp.mensajeFirebase(auth('wrong-password')), 'Correo o contraseña incorrectos.');
    expect(ErroresApp.mensajeFirebase(auth('invalid-credential')), 'Correo o contraseña incorrectos.');
    expect(ErroresApp.mensajeFirebase(auth('email-already-in-use')),
        'Ese correo ya está registrado. Inicia sesión o recupera tu contraseña.');
    expect(ErroresApp.mensajeFirebase(auth('otro')), 'Ocurrió un error de autenticación. Inténtalo de nuevo.');
    // Política de contraseñas de Firebase Auth (mínimo 8): mensaje claro, no el genérico.
    for (final codigo in ['weak-password', 'password-does-not-meet-requirements']) {
      expect(ErroresApp.mensajeFirebase(auth(codigo)), 'La contraseña es muy débil. Usa al menos 8 caracteres.');
    }
    expect(ErroresApp.mensajeFirebase(firestore('permission-denied')), 'No tienes permiso para realizar esta acción.');
    expect(ErroresApp.mensajeFirebase(firestore('unavailable')),
        'Sin conexión a internet. Verifica tu red e inténtalo de nuevo.');
    expect(ErroresApp.mensajeFirebase(firestore('aborted')), 'Ocurrió un error al guardar los datos. Inténtalo de nuevo.');
    expect(ErroresApp.mensajeFirebase(Exception('SocketException')),
        'Sin conexión a internet. Verifica tu red e inténtalo de nuevo.');
    expect(ErroresApp.mensajeFirebase(Exception('otra cosa')), 'Ocurrió un error. Inténtalo de nuevo.');
    expect(ControladorSeguridad.mensaje(ResultadoBloqueo.cancelado), 'No se confirmó tu identidad. Inténtalo de nuevo.');
    expect(textoSoloTelefono, 'Por ahora esto está solo en la app de tu teléfono.');
    expect(mensajeEscritura(ResultadoEscritura.pendiente, 'ok'),
        'Guardado en el dispositivo. Se sincronizará al volver la conexión.');
    expect(mensajeEscritura(ResultadoEscritura.sincronizado, 'ok'), 'ok');
  });

  test('en inglés siguen el idioma elegido', () {
    IdiomaActual.usar('en');
    expect(ErroresApp.mensajeFirebase(auth('wrong-password')), 'Incorrect email or password.');
    expect(ErroresApp.mensajeFirebase(auth('password-does-not-meet-requirements')),
        'The password is too weak. Use at least 8 characters.');
    expect(ErroresApp.mensajeFirebase(firestore('permission-denied')), "You don't have permission to do this.");
    expect(ErroresApp.mensajeFirebase(Exception('timeout')), 'No internet connection. Check your network and try again.');
    expect(ControladorSeguridad.mensaje(ResultadoBloqueo.noDisponible),
        "This phone doesn't have a fingerprint or PIN set up. Turn it on in the phone settings.");
    expect(textoSoloTelefono, "For now, this is only in your phone's app.");
    expect(mensajeEscritura(ResultadoEscritura.pendiente, 'ok'), startsWith('Saved on this device'));
  });
}
