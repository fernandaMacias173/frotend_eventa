import 'dart:convert';
import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../logica/logo_negocio.dart';
import '../servicios/preparar_imagen.dart';

/// Sube el logo comercial del negocio a Cloudinary (DERCAS 22.2, v2.5).
abstract class LogoRepositorio {
  /// Devuelve la `secure_url` de la imagen subida.
  Future<String> subir({
    required Uint8List bytes,
    required String nombre,
    DestinoImagen destino = LogoNegocio.logo,
  });
}

class LogoRepositorioCloudinary implements LogoRepositorio {
  LogoRepositorioCloudinary({FirebaseAuth? auth, http.Client? cliente})
    : _authInyectado = auth,
      _clienteInyectado = cliente;

  // Perezosos: no se toca Firebase ni la red hasta subir un logo.
  final FirebaseAuth? _authInyectado;
  final http.Client? _clienteInyectado;
  FirebaseAuth get _auth => _authInyectado ?? FirebaseAuth.instance;
  late final http.Client _cliente = _clienteInyectado ?? http.Client();

  @override
  Future<String> subir({
    required Uint8List bytes,
    required String nombre,
    DestinoImagen destino = LogoNegocio.logo,
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw FirebaseAuthException(code: 'user-token-expired');
    if (bytes.isEmpty) throw const LogoException('La imagen está vacía.');
    // v2.26: se mira el contenido real, no el nombre. El selector de Android
    // entrega fotos ya pasadas a JPG con nombre ".heic", ".avif", ".jfif" o
    // sin extensión; lo que no sea JPG, PNG o WEBP se convierte aquí.
    final lista = await prepararImagen(bytes, nombre, maxBytes: destino.maxBytes);
    if (lista == null) {
      throw const LogoException(
        'No pudimos abrir esa foto. Prueba con otra o toma una captura de pantalla de ella.',
      );
    }
    bytes = lista.bytes;
    nombre = lista.nombre;
    final error = LogoNegocio.validarArchivo(
      bytes: bytes.length,
      nombre: nombre,
      limite: destino.maxBytes,
    );
    if (error != null) throw LogoException(error);

    final solicitud =
        http.MultipartRequest('POST', Uri.parse(LogoNegocio.endpoint))
          ..fields['upload_preset'] = LogoNegocio.preset
          ..fields['folder'] = destino.carpeta
          ..fields['public_id'] = LogoNegocio.publicId(
            uid,
            DateTime.now(),
            destino,
          )
          ..files.add(
            http.MultipartFile.fromBytes('file', bytes, filename: nombre),
          );

    final http.Response respuesta;
    try {
      respuesta = await http.Response.fromStream(
        await _cliente.send(solicitud).timeout(const Duration(seconds: 60)),
      );
    } catch (_) {
      throw const LogoException(
        'No se pudo subir la imagen. Revisa tu conexión a internet e '
        'inténtalo de nuevo.',
      );
    }
    if (respuesta.statusCode == 400) {
      throw const LogoException(
        'La imagen no es válida. Elige otra en formato JPG o PNG.',
      );
    }
    if (respuesta.statusCode != 200) {
      throw const LogoException(
        'El servicio de imágenes no respondió. Inténtalo más tarde.',
      );
    }
    Object? url;
    try {
      url = (jsonDecode(respuesta.body) as Map<String, dynamic>)['secure_url'];
    } catch (_) {
      url = null;
    }
    if (url is! String || !LogoNegocio.urlValida(url, uid)) {
      throw const LogoException(
        'El servicio de imágenes devolvió una dirección no válida.',
      );
    }
    return url;
  }
}

/// Error del logo con mensaje listo para mostrar en español.
class LogoException implements Exception {
  const LogoException(this.mensaje);
  final String mensaje;

  @override
  String toString() => mensaje;
}

final proveedorLogoRepositorio = Provider<LogoRepositorio>(
  (ref) => LogoRepositorioCloudinary(),
);
