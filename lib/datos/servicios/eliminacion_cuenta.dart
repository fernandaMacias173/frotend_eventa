import 'dart:convert';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/textos_app.dart';

/// Borrado total de la cuenta (DERCAS 18 y 22.1 `Eliminaciones`, tarea B4).
///
/// Lo ejecuta el Worker de Cloudflare (decisión 2026-12-06, opción a): datos
/// en Firestore, imágenes en Cloudinary y, al final, el usuario de Auth. La
/// app solo lo pide, repite la llamada mientras avanza por lotes y limpia lo
/// que guardó en el teléfono.
abstract class EliminacionCuenta {
  bool get disponible;

  /// Pide el borrado total. Requiere una reautenticación reciente.
  Future<void> solicitar();
}

/// Error con mensaje para el dueño (español, sin detalles internos).
class ErrorEliminacion implements Exception {
  const ErrorEliminacion(this.mensaje);
  final String mensaje;
  @override
  String toString() => mensaje;
}

/// URL del Worker (HTTPS), definida al compilar:
/// `--dart-define=EVENTAFLEX_WORKER_URL=https://...`. Sin ella el borrado
/// automático no está disponible y la app ofrece la solicitud por correo.
const urlWorkerEventaFlex = String.fromEnvironment('EVENTAFLEX_WORKER_URL');

class EliminacionWorker implements EliminacionCuenta {
  EliminacionWorker({
    required String urlBase,
    required this.obtenerToken,
    required this.limpiarLocal,
    http.Client? cliente,
    this.maxLlamadas = 60,
    this.maxFallosSeguidos = 3,
    this.espera = const Duration(seconds: 2),
  })  : _base = Uri.tryParse(urlBase),
        _cliente = cliente ?? http.Client();

  final Uri? _base;
  /// ID token renovado tras la reautenticación.
  final Future<String?> Function() obtenerToken;

  /// Borra lo guardado en el teléfono al completar.
  final Future<void> Function() limpiarLocal;
  final http.Client _cliente;
  final int maxLlamadas;
  final int maxFallosSeguidos;
  final Duration espera;

  static String get _enCurso => textosActuales.borradoEnCurso;

  @override
  bool get disponible {
    final b = _base;
    return b != null && b.scheme == 'https' && b.host.isNotEmpty && !b.hasQuery;
  }

  @override
  Future<void> solicitar() async {
    if (!disponible) throw UnsupportedError(textosActuales.borradoNoConfigurado);
    // Token renovado tras la reautenticación: el Worker exige auth_time reciente.
    // Se usa el mismo en todas las llamadas (tras borrar Auth ya no se renueva).
    final token = await obtenerToken();
    if (token == null) throw ErrorEliminacion(textosActuales.sesionTerminada);
    final url = _base!.replace(path: '/cuenta/eliminar');
    var fallos = 0;
    for (var i = 0; i < maxLlamadas; i++) {
      http.Response r;
      try {
        r = await _cliente
            .post(url, headers: {'Authorization': 'Bearer $token'})
            .timeout(const Duration(seconds: 30));
      } catch (_) {
        if (++fallos >= maxFallosSeguidos) {
          throw ErrorEliminacion(textosActuales.borradoSinConexion(_enCurso));
        }
        await Future<void>.delayed(espera);
        continue;
      }
      if (r.statusCode == 200) {
        fallos = 0;
        final estado = _estado(r.body);
        if (estado == 'completada') {
          await limpiarLocal();
          return;
        }
        continue; // en_proceso: siguiente lote.
      }
      if (r.statusCode == 401) {
        throw ErrorEliminacion(textosActuales.borradoConfirma);
      }
      if (r.statusCode == 403) {
        throw ErrorEliminacion(textosActuales.borradoNoPermitido('soporteeventaflex@gmail.com'));
      }
      // 409 (otra llamada avanzó), 5xx o límites del servicio: reintentar.
      if (r.statusCode != 409 && ++fallos >= maxFallosSeguidos) throw ErrorEliminacion(_enCurso);
      await Future<void>.delayed(espera);
    }
    throw ErrorEliminacion(_enCurso);
  }

  static String? _estado(String cuerpo) {
    try {
      final datos = jsonDecode(cuerpo);
      return datos is Map ? datos['estado'] as String? : null;
    } catch (_) {
      return null;
    }
  }
}

/// Borra lo que la app guardó en el teléfono para este uid (DERCAS 24):
/// preferencias con el uid en la clave y las fotos locales del portafolio.
/// Las preferencias de apariencia no son datos del negocio y se conservan.
Future<void> limpiarDatosLocales(
  String uid, {
  Future<Directory> Function() carpetaBase = getApplicationDocumentsDirectory,
}) async {
  final p = await SharedPreferences.getInstance();
  for (final k in p.getKeys().where((k) => k.split('.').contains(uid)).toList()) {
    await p.remove(k);
  }
  try {
    final dir = Directory('${(await carpetaBase()).path}/portafolio/$uid');
    if (await dir.exists()) await dir.delete(recursive: true);
  } catch (_) {
    // Sin carpeta (o plataforma sin disco): nada que limpiar.
  }
}

// FirebaseAuth se usa solo al llamar (no al crear el proveedor).
final proveedorEliminacionCuenta = Provider<EliminacionCuenta>((ref) => EliminacionWorker(
      urlBase: urlWorkerEventaFlex,
      obtenerToken: () async => FirebaseAuth.instance.currentUser?.getIdToken(true),
      limpiarLocal: () async {
        final uid = FirebaseAuth.instance.currentUser?.uid;
        if (uid != null) await limpiarDatosLocales(uid);
      },
    ));
