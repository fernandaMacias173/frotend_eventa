import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import 'eliminacion_cuenta.dart' show urlWorkerEventaFlex;

/// Fallo al leer, subir o borrar una imagen privada, con el mensaje para el dueño.
class ErrorImagenPrivada implements Exception {
  const ErrorImagenPrivada(this.mensaje);
  final String mensaje;
  @override
  String toString() => mensaje;
}

/// Imágenes privadas del Portafolio (JPEG) y la Maqueta (PNG) mediante el
/// Worker (DERCAS 22.2, v2.31). [ruta] es el `fotoPath` relativo, por ejemplo
/// `negocios/{uid}/portafolio/{id}.jpg`. Nunca hay URL pública.
abstract class ImagenesPrivadas {
  Future<Uint8List> leer(String ruta);

  /// Bytes ya descargados o recién subidos (para mostrar sin esperar).
  Uint8List? enCache(String ruta);
  Future<void> subir(String ruta, Uint8List bytes);
  Future<void> borrar(String ruta);
}

/// Ruta válida del contrato: solo Portafolio `.jpg` y Maqueta `.png`.
bool rutaImagenValida(String ruta) =>
    RegExp(r'^negocios/[A-Za-z0-9_-]{1,128}/(portafolio/[A-Za-z0-9_-]{1,128}\.jpg|maqueta/[A-Za-z0-9_-]{1,128}\.png)$')
        .hasMatch(ruta);

class ImagenesWorker implements ImagenesPrivadas {
  ImagenesWorker({required this.urlBase, required this.token, http.Client? cliente})
      : _cliente = cliente ?? http.Client();

  final String urlBase;

  /// ID token del dueño con sesión (null sin sesión).
  final Future<String?> Function() token;
  final http.Client _cliente;

  /// Caché en memoria de las últimas imágenes, para no descargarlas otra vez.
  static const maxCache = 120;
  final _cache = <String, Uint8List>{};

  Uri _uri(String ruta) {
    final base = Uri.tryParse(urlBase);
    if (base == null || base.scheme != 'https' || base.host.isEmpty || base.hasQuery) {
      throw const ErrorImagenPrivada('El servicio de imágenes no está configurado.');
    }
    if (!rutaImagenValida(ruta)) throw const ErrorImagenPrivada('Ruta de imagen no válida.');
    return Uri.parse('${urlBase.replaceAll(RegExp(r'/+$'), '')}/$ruta');
  }

  Future<Map<String, String>> _cabeceras([String? tipo]) async {
    final t = await token();
    if (t == null) throw const ErrorImagenPrivada('Tu sesión terminó. Vuelve a iniciar sesión.');
    return {'Authorization': 'Bearer $t', 'Content-Type': ?tipo};
  }

  static ErrorImagenPrivada _error(int codigo) => ErrorImagenPrivada(switch (codigo) {
        401 => 'Tu sesión terminó. Vuelve a iniciar sesión.',
        403 => 'No tienes permiso para ver o guardar esta imagen.',
        409 => 'Tu cuenta se está eliminando: ya no se guardan imágenes.',
        413 => 'La imagen es muy pesada (máximo 1 MB).',
        415 => 'El archivo no es una imagen válida.',
        _ => 'El servicio de imágenes no respondió. Inténtalo de nuevo.',
      });

  Future<http.Response> _enviar(Future<http.Response> Function() accion) async {
    try {
      return await accion().timeout(const Duration(seconds: 30));
    } on ErrorImagenPrivada {
      rethrow;
    } catch (_) {
      throw const ErrorImagenPrivada('Sin conexión a internet. Verifica tu red e inténtalo de nuevo.');
    }
  }

  @override
  Uint8List? enCache(String ruta) => _cache[ruta];

  @override
  Future<Uint8List> leer(String ruta) async {
    final enCache = _cache.remove(ruta);
    if (enCache != null) return _cache[ruta] = enCache;
    final uri = _uri(ruta);
    final cabeceras = await _cabeceras();
    final r = await _enviar(() => _cliente.get(uri, headers: cabeceras));
    if (r.statusCode != 200 || r.bodyBytes.isEmpty) throw _error(r.statusCode);
    _guardarEnCache(ruta, r.bodyBytes);
    return r.bodyBytes;
  }

  void _guardarEnCache(String ruta, Uint8List bytes) {
    _cache[ruta] = bytes;
    while (_cache.length > maxCache) {
      _cache.remove(_cache.keys.first);
    }
  }

  @override
  Future<void> subir(String ruta, Uint8List bytes) async {
    final uri = _uri(ruta);
    final cabeceras = await _cabeceras(ruta.endsWith('.png') ? 'image/png' : 'image/jpeg');
    final r = await _enviar(() => _cliente.put(uri, headers: cabeceras, body: bytes));
    if (r.statusCode != 200) throw _error(r.statusCode);
    _guardarEnCache(ruta, bytes);
  }

  @override
  Future<void> borrar(String ruta) async {
    final uri = _uri(ruta);
    final cabeceras = await _cabeceras();
    final r = await _enviar(() => _cliente.delete(uri, headers: cabeceras));
    _cache.remove(ruta);
    if (r.statusCode != 204 && r.statusCode != 200) throw _error(r.statusCode);
  }
}

final proveedorImagenesPrivadas = Provider<ImagenesPrivadas>((ref) => ImagenesWorker(
      urlBase: urlWorkerEventaFlex,
      token: () async => FirebaseAuth.instance.currentUser?.getIdToken(),
    ));
