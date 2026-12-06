import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Estado de la red del teléfono y espera de los cambios pendientes de
/// Firestore (DERCAS 16, v2.19). `connectivity_plus` indica si hay una red
/// (Wi-Fi o datos), no si internet responde; por eso, al volver, se espera a
/// que Firestore confirme los cambios. Reemplazable en pruebas.
class ConexionServicio {
  const ConexionServicio();

  static bool _hayRed(List<ConnectivityResult> r) => r.any((x) => x != ConnectivityResult.none);

  /// Emite `true` con red y `false` sin red. Si el plugin no está disponible,
  /// supone que hay red para no bloquear nada.
  Stream<bool> hayRed() async* {
    final conectividad = Connectivity();
    try {
      yield _hayRed(await conectividad.checkConnectivity());
    } catch (_) {
      yield true;
      return;
    }
    yield* conectividad.onConnectivityChanged.map(_hayRed).handleError((_) {});
  }

  /// Espera a que el servidor confirme los cambios hechos sin conexión.
  /// `false` si no terminan en [limite] (seguirán enviándose solos).
  Future<bool> esperarSincronizacion({Duration limite = const Duration(seconds: 30)}) async {
    try {
      await FirebaseFirestore.instance.waitForPendingWrites().timeout(limite);
      return true;
    } catch (_) {
      return false;
    }
  }
}

final proveedorConexion = Provider<ConexionServicio>((ref) => const ConexionServicio());
