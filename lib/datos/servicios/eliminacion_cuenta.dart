import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Borrado total de la cuenta (DERCAS 18 y 22.1 `Eliminaciones`, tarea B4).
///
/// El borrado lo ejecuta el servidor (Worker B4): documento, subcolecciones,
/// Soporte, imágenes y, al final, el usuario de Auth. Mientras B4 no esté
/// implementado y verificado, [disponible] es `false` y la app no promete un
/// borrado automático (AGENTS 8.3): ofrece la solicitud por correo.
abstract class EliminacionCuenta {
  bool get disponible;

  /// Pide el borrado total. Requiere una reautenticación reciente.
  Future<void> solicitar();
}

class EliminacionPendienteB4 implements EliminacionCuenta {
  const EliminacionPendienteB4();

  @override
  bool get disponible => false;

  @override
  Future<void> solicitar() => throw UnsupportedError('El borrado total (B4) aún no está verificado.');
}

final proveedorEliminacionCuenta = Provider<EliminacionCuenta>((ref) => const EliminacionPendienteB4());
