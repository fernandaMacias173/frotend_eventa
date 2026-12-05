import 'package:flutter/foundation.dart';

import '../../core/utilidades/errores.dart';
import '../../datos/modelos/negocio.dart';
import '../../datos/repositorios/logo_repositorio.dart';
import '../../datos/repositorios/perfil_repositorio.dart';
import '../../logica/validacion_perfil.dart';

/// Estado de presentación; las reglas de validación viven en logica/.
class ControladorPerfil extends ChangeNotifier {
  ControladorPerfil(this.repositorio, {this.logos});
  final PerfilRepositorio repositorio;
  final LogoRepositorio? logos;
  Negocio? negocio;
  bool cargando = true;
  bool guardando = false;
  bool subiendoLogo = false;
  String? error;
  String? errorLogo;
  bool _cerrado = false;

  void _avisar() {
    if (!_cerrado) notifyListeners();
  }

  Future<void> cargar() async {
    cargando = true;
    error = null;
    _avisar();
    try {
      negocio = await repositorio.observar().first;
    } catch (fallo) {
      error = ErroresApp.mensajeFirebase(fallo);
    } finally {
      cargando = false;
      _avisar();
    }
  }

  Future<bool> guardar(CambiosPerfil cambios) async {
    if (guardando || !cambios.valido || negocio?.estado != 'activo') {
      return false;
    }
    guardando = true;
    error = null;
    _avisar();
    try {
      await repositorio.guardar(cambios);
      return true;
    } catch (fallo) {
      error = ErroresApp.mensajeFirebase(fallo);
      return false;
    } finally {
      guardando = false;
      _avisar();
    }
  }

  /// Sube el logo a Cloudinary y guarda su `secure_url` en `logoPath`.
  /// El logo de EventaFlex no se toca: es la marca fija de la plataforma.
  Future<bool> subirLogo(Uint8List bytes, String nombre) async {
    final actual = negocio;
    if (logos == null || subiendoLogo || actual?.estado != 'activo') {
      return false;
    }
    subiendoLogo = true;
    errorLogo = null;
    _avisar();
    try {
      final url = await logos!.subir(bytes: bytes, nombre: nombre);
      await repositorio.guardarLogo(url);
      negocio = actual!.conLogo(url);
      return true;
    } on LogoException catch (fallo) {
      errorLogo = fallo.mensaje;
      return false;
    } catch (fallo) {
      errorLogo = ErroresApp.mensajeFirebase(fallo);
      return false;
    } finally {
      subiendoLogo = false;
      _avisar();
    }
  }

  @override
  void dispose() {
    _cerrado = true;
    super.dispose();
  }
}
