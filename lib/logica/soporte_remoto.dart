/// Soporte técnico remoto en la app (DERCAS v2.27). Lógica pura, sin
/// Flutter ni Firebase, para probarla con pruebas unitarias.
class CodigoSoporte {
  CodigoSoporte._();

  /// Igual que el Worker: sin guion ni espacios, en mayúsculas, 8 símbolos.
  static String? normalizar(String? valor) {
    final c = (valor ?? '').toUpperCase().replaceAll(RegExp(r'[\s-]'), '');
    return RegExp(r'^[A-Z2-9]{8}$').hasMatch(c) ? c : null;
  }

  static String? validar(String? valor) {
    if ((valor ?? '').trim().isEmpty) return 'Escribe el código que te envió soporte.';
    return normalizar(valor) == null ? 'El código tiene 8 letras y números, como K7PM-3QXD.' : null;
  }

  static String? confirmar(String? valor, String clave) =>
      valor != clave ? 'Las contraseñas no coinciden.' : null;
}

/// Orden de re-sincronización enviada por soporte (`Negocios.resincronizarEn`).
class OrdenResincronizacion {
  OrdenResincronizacion._();

  /// Una orden que el teléfono nunca vio solo se aplica si es reciente
  /// (por ejemplo, tras reinstalar la app no se repite una orden vieja).
  static const vigenciaSinHistorial = Duration(days: 7);

  /// ¿Hay que aplicar la orden [ordenMs]? [aplicadaMs]: la última aplicada en
  /// este teléfono (null si nunca).
  static bool debeAplicar({required int? ordenMs, required int? aplicadaMs, required int ahoraMs}) {
    if (ordenMs == null) return false;
    if (aplicadaMs == null) return ahoraMs - ordenMs <= vigenciaSinHistorial.inMilliseconds;
    return ordenMs > aplicadaMs;
  }
}

/// Reporte técnico clasificado (v2.27): el tipo sugiere la emergencia.
class SubtipoTecnico {
  SubtipoTecnico._();

  static const etiquetas = <String, String>{
    'sincronizacion': 'Mis datos no se sincronizan',
    'almacenamiento': 'Problema de almacenamiento o memoria',
    'red': 'Falla la conexión o la red',
    'otro': 'Otro problema técnico',
  };

  /// Datos que no se guardan = crítico; memoria = media; red = baja (suele
  /// ser del lado del teléfono o del proveedor).
  static String prioridad(String subtipo) => switch (subtipo) {
        'sincronizacion' => 'critica',
        'red' => 'baja',
        _ => 'media',
      };
}

/// "No tengo acceso a mi correo (Recuperar por WhatsApp)" (v2.27).
class RecuperacionWhatsapp {
  RecuperacionWhatsapp._();

  /// Correo o teléfono con que se registró el negocio.
  static String? validar(String? valor) {
    final t = (valor ?? '').trim();
    if (t.isEmpty) return 'Escribe el correo o el teléfono con que registraste tu negocio.';
    if (t.contains('@')) {
      return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(t) && t.length <= 100
          ? null
          : 'Revisa el correo: debe tener un formato como nombre@dominio.com.';
    }
    final digitos = t.replaceAll(RegExp(r'\D'), '').length;
    return digitos >= 7 && digitos <= 15 && RegExp(r'^[+\d\s()-]{7,20}$').hasMatch(t)
        ? null
        : 'Revisa el teléfono: usa solo dígitos, espacios, + o guiones.';
  }

  static String mensaje(String dato) =>
      'Hola, soporte de EventaFlex. No tengo acceso al correo de mi cuenta y necesito un '
      'código de recuperación. Mi negocio está registrado con: ${dato.trim()}';

  static Uri enlace(String numero, String mensaje) => Uri.https('wa.me', '/$numero', {'text': mensaje});
}
