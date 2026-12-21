import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Qué funciones existen en el dispositivo actual (App Web, DERCAS 5.1, v2.30).
/// Las pantallas preguntan aquí en lugar de revisar `kIsWeb` por su cuenta,
/// y las pruebas pueden simular la web en el teléfono.
class Capacidades {
  const Capacidades({this.web = kIsWeb});

  final bool web;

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

final proveedorCapacidades = Provider<Capacidades>((ref) => const Capacidades());

/// Texto común de lo que todavía está solo en el teléfono.
const textoSoloTelefono = 'Por ahora esto está solo en la app de tu teléfono.';
