/// Indicador de conexión y sincronización (DERCAS 16, v2.19 · F8).
///
/// Lógica pura: sin Flutter ni Firebase. Firestore guarda los cambios en el
/// teléfono sin red y los envía solo al volver; este estado solo informa al
/// dueño qué está pasando.
library;

enum EstadoConexion {
  /// Con red y sin nada que avisar: el indicador no se muestra.
  enLinea,

  /// Sin red: los cambios se guardan en el teléfono.
  sinConexion,

  /// La red volvió y se están enviando los cambios pendientes.
  sincronizando,

  /// Todo se envió; se muestra un momento y luego se oculta.
  sincronizado,

  /// La red volvió pero algunos cambios no se confirmaron a tiempo.
  pendiente;

  bool get visible => this != EstadoConexion.enLinea;

  String get mensaje => switch (this) {
    EstadoConexion.enLinea => '',
    EstadoConexion.sinConexion => 'Sin conexión. Tus cambios se guardan en el teléfono y se enviarán al volver la red.',
    EstadoConexion.sincronizando => 'Conexión restablecida. Sincronizando tus cambios…',
    EstadoConexion.sincronizado => 'Todo sincronizado.',
    EstadoConexion.pendiente => 'Algunos cambios siguen pendientes; se enviarán automáticamente.',
  };
}

abstract final class TransicionConexion {
  /// Nuevo estado al cambiar la red. Solo hay que sincronizar si antes se
  /// estuvo sin conexión (o con cambios pendientes).
  static EstadoConexion alCambiarRed(EstadoConexion actual, {required bool hayRed}) {
    if (!hayRed) return EstadoConexion.sinConexion;
    return switch (actual) {
      EstadoConexion.sinConexion || EstadoConexion.pendiente => EstadoConexion.sincronizando,
      _ => actual,
    };
  }

  /// Resultado de esperar los cambios pendientes de Firestore.
  static EstadoConexion alTerminarSincronizacion(EstadoConexion actual, {required bool exito}) {
    if (actual != EstadoConexion.sincronizando) return actual;
    return exito ? EstadoConexion.sincronizado : EstadoConexion.pendiente;
  }
}
