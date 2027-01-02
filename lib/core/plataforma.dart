import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'textos_app.dart';

/// Qué funciones existen en el dispositivo actual (App Web, DERCAS 5.1, v2.30).
/// Las pantallas preguntan aquí en lugar de revisar `kIsWeb` por su cuenta,
/// y las pruebas pueden simular la web en el teléfono.
class Capacidades {
  const Capacidades({this.web = kIsWeb, this.sincronizacion = sincronizacionActiva});

  final bool web;

  /// v2.31: Maqueta y Portafolio sincronizados con Firestore y el Worker. Se
  /// enciende al compilar (`--dart-define=EVENTAFLEX_SINCRONIZACION=true`; con `=1` queda apagada) solo
  /// después de publicar las reglas y el Worker v2.31. Apagada, el teléfono
  /// sigue con sus archivos locales como hasta ahora.
  final bool sincronizacion;

  /// ¿Se muestran la Maqueta y el Portafolio? En el teléfono, siempre; en la
  /// web, solo con la sincronización encendida.
  bool get maquetaYPortafolio => !web || sincronizacion;

  /// Huella o PIN del teléfono (`local_auth`): no existe en el navegador.
  bool get bloqueoLocal => !web;

  /// Notificaciones locales programadas: solo Android e iOS.
  bool get notificaciones => !web;

  /// El borrado total pide la app móvil (Worker `/cuenta/eliminar`).
  bool get eliminarCuenta => !web;

  /// Maqueta y Portafolio guardan archivos en el teléfono. En la web llegan
  /// con la sincronización de la Etapa 5 (DERCAS 12.2 y 12.7).
  bool get archivosDelTelefono => !web;
}

const sincronizacionActiva = bool.fromEnvironment('EVENTAFLEX_SINCRONIZACION');

/// Excepción a la Maqueta por rubro (DERCAS 12.7, v2.36): con
/// `--dart-define=EVENTAFLEX_MAQUETA_TODOS_RUBROS=true` cualquier rubro tiene
/// la Maqueta completa. Apagado por defecto; no hay interruptor en la app.
const maquetaTodosLosRubros = bool.fromEnvironment('EVENTAFLEX_MAQUETA_TODOS_RUBROS');

final proveedorCapacidades = Provider<Capacidades>((ref) => const Capacidades());

/// Texto común de lo que todavía está solo en el teléfono.
String get textoSoloTelefono => textosActuales.soloAppTelefono;
