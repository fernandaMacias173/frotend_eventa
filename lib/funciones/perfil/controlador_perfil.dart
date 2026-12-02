import 'package:flutter/foundation.dart';

import '../../core/utilidades/errores.dart';
import '../../datos/modelos/negocio.dart';
import '../../datos/repositorios/perfil_repositorio.dart';
import '../../logica/validacion_perfil.dart';

/// Estado de presentación; las reglas de validación viven en logica/.
class ControladorPerfil extends ChangeNotifier {
  ControladorPerfil(this.repositorio);
  final PerfilRepositorio repositorio;
  Negocio? negocio;
  bool cargando = true;
  bool guardando = false;
  String? error;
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

  @override
  void dispose() {
    _cerrado = true;
    super.dispose();
  }
}
