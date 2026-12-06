import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../logica/ubicacion.dart';

/// Motivo por el que no se pudo leer el GPS, con su mensaje en español.
enum FallaUbicacion {
  servicioApagado('La ubicación del teléfono está apagada. Actívala e inténtalo de nuevo.'),
  permisoDenegado('Sin permiso de ubicación. Puedes escribir la dirección a mano.'),
  permisoBloqueado('El permiso de ubicación está bloqueado. Actívalo en los ajustes de la app.'),
  sinSenal('No se pudo obtener la ubicación. Sal a un lugar abierto o escribe la dirección.');

  const FallaUbicacion(this.mensaje);
  final String mensaje;
}

class ErrorUbicacion implements Exception {
  const ErrorUbicacion(this.falla);
  final FallaUbicacion falla;

  @override
  String toString() => falla.mensaje;
}

/// Lectura puntual del GPS (F12, DERCAS 14.1). Solo se llama cuando el dueño
/// toca "Usar mi ubicación": pide el permiso **en primer plano** en ese
/// momento y no rastrea nada en segundo plano. Reemplazable en pruebas.
class UbicacionGps {
  const UbicacionGps();

  static const _limite = Duration(seconds: 20);

  Future<Coordenadas> actual() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const ErrorUbicacion(FallaUbicacion.servicioApagado);
    }
    var permiso = await Geolocator.checkPermission();
    if (permiso == LocationPermission.denied) {
      permiso = await Geolocator.requestPermission();
    }
    if (permiso == LocationPermission.deniedForever) {
      throw const ErrorUbicacion(FallaUbicacion.permisoBloqueado);
    }
    if (permiso != LocationPermission.whileInUse && permiso != LocationPermission.always) {
      throw const ErrorUbicacion(FallaUbicacion.permisoDenegado);
    }
    try {
      final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, timeLimit: _limite),
      );
      return Coordenadas.redondeadas(p.latitude, p.longitude);
    } catch (_) {
      throw const ErrorUbicacion(FallaUbicacion.sinSenal);
    }
  }

  /// Abre los ajustes que resuelven la falla (permiso o GPS apagado).
  Future<void> abrirAjustes(FallaUbicacion falla) async {
    if (falla == FallaUbicacion.servicioApagado) {
      await Geolocator.openLocationSettings();
    } else {
      await Geolocator.openAppSettings();
    }
  }
}

final proveedorUbicacionGps = Provider<UbicacionGps>((ref) => const UbicacionGps());
