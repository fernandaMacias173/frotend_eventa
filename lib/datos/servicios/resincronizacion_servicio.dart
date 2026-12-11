import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/painting.dart' show PaintingBinding;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../funciones/catalogo/pdf/catalogo_pdf.dart' show FotosPdf;
import '../../logica/soporte_remoto.dart';

/// Orden de soporte "limpiar caché y re-sincronizar" (DERCAS v2.27).
///
/// Al recibirla:
///  1. reconecta Firestore (corta y vuelve a abrir la red) para destrabar
///     escuchas atascadas;
///  2. vacía las cachés de imágenes en memoria;
///  3. espera a que se suban los cambios pendientes y, solo si lo logra,
///     deja marcado que la caché local de Firestore se borre al próximo
///     arranque (`clearPersistence` exige que Firestore no esté en uso).
///
/// Nunca borra cambios que aún no llegaron al servidor.
class Resincronizacion {
  Resincronizacion(this._firestore);

  final FirebaseFirestore _firestore;

  static const claveAplicada = 'soporte.resincronizacionAplicada';
  static const claveLimpiar = 'soporte.limpiarCacheAlIniciar';

  /// true si aplicó la orden ahora; false si ya estaba aplicada o es vieja.
  Future<bool> aplicar(Timestamp? orden) async {
    final p = await SharedPreferences.getInstance();
    final ordenMs = orden?.millisecondsSinceEpoch;
    if (!OrdenResincronizacion.debeAplicar(
      ordenMs: ordenMs,
      aplicadaMs: p.getInt(claveAplicada),
      ahoraMs: DateTime.now().millisecondsSinceEpoch,
    )) {
      return false;
    }
    await p.setInt(claveAplicada, ordenMs!);
    try {
      await _firestore.disableNetwork();
    } finally {
      await _firestore.enableNetwork();
    }
    PaintingBinding.instance.imageCache
      ..clear()
      ..clearLiveImages();
    FotosPdf.limpiar();
    try {
      await _firestore.waitForPendingWrites().timeout(const Duration(seconds: 20));
      await p.setBool(claveLimpiar, true);
    } catch (_) {
      // Quedan cambios sin subir: no se borra la caché para no perderlos.
    }
    return true;
  }

  /// Al arrancar, antes de cualquier uso de Firestore.
  static Future<void> limpiarSiCorresponde(FirebaseFirestore firestore) async {
    try {
      final p = await SharedPreferences.getInstance();
      if (p.getBool(claveLimpiar) != true) return;
      await firestore.clearPersistence();
      await p.remove(claveLimpiar);
    } catch (_) {
      // Si no se pudo, se intenta en el siguiente arranque.
    }
  }
}

final proveedorResincronizacion = Provider<Future<bool> Function(Timestamp?)>(
  (ref) => (orden) => Resincronizacion(FirebaseFirestore.instance).aplicar(orden),
);
