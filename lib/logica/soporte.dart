/// Clasificación y validación de solicitudes de Soporte (DERCAS 22.1, v2.11).
/// Sin Flutter ni Firebase para poder probarla.
enum TipoProblema {
  acceso('Perdí acceso a mi cuenta/correo', 'acceso', PrioridadSoporte.critica),
  urgenciaEvento('Error urgente en evento de hoy', 'tecnico', PrioridadSoporte.critica),
  tecnico('Problema técnico', 'tecnico', PrioridadSoporte.media),
  consulta('Consulta general', 'consulta', PrioridadSoporte.baja);

  const TipoProblema(this.etiqueta, this.categoria, this.prioridad);

  final String etiqueta;

  /// Valor de `categoria` en Firestore.
  final String categoria;

  /// Prioridad automática: lo que impide trabajar hoy es crítico.
  final String prioridad;
}

class PrioridadSoporte {
  PrioridadSoporte._();

  static const critica = 'critica';
  static const media = 'media';
  static const baja = 'baja';
}

class OrigenSoporte {
  OrigenSoporte._();

  static const preLogin = 'pre_login';
  static const appAutenticada = 'app_autenticada';
}

/// Mismos límites que `firestore.rules` (v2.11).
class ValidacionSoporte {
  ValidacionSoporte._();

  static const minNombre = 2, maxNombre = 80;
  static const minCorreo = 5, maxCorreo = 100;
  static const minTelefono = 7, maxTelefono = 20;
  static const minMensaje = 10, maxMensaje = 500;

  static String? nombre(String? v) {
    final t = (v ?? '').trim();
    if (t.length < minNombre) return 'Escribe el nombre de tu negocio.';
    if (t.length > maxNombre) return 'Máximo $maxNombre caracteres.';
    return null;
  }

  static String? correo(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return 'Escribe el correo con el que te registraste.';
    if (t.length > maxCorreo) return 'Máximo $maxCorreo caracteres.';
    if (t.length < minCorreo || !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(t)) {
      return 'Revisa el correo: debe tener un formato como nombre@dominio.com.';
    }
    return null;
  }

  static String? telefono(String? v) {
    final t = (v ?? '').trim();
    final digitos = t.replaceAll(RegExp(r'\D'), '').length;
    if (t.isEmpty) return 'Escribe un teléfono o WhatsApp para contactarte.';
    if (t.length > maxTelefono) return 'Máximo $maxTelefono caracteres.';
    if (t.length < minTelefono || digitos < minTelefono || !RegExp(r'^[+\d\s()-]+$').hasMatch(t)) {
      return 'Revisa el número: usa solo dígitos, espacios, + o guiones.';
    }
    return null;
  }

  static String? mensaje(String? v) {
    final t = (v ?? '').trim();
    if (t.length < minMensaje) return 'Cuéntanos qué pasó (al menos $minMensaje caracteres).';
    if (t.length > maxMensaje) return 'Máximo $maxMensaje caracteres.';
    return null;
  }

  /// Referencia corta y legible del ticket a partir de su id de Firestore.
  static String referencia(String id) {
    final limpio = id.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toUpperCase();
    return limpio.length <= 6 ? limpio : limpio.substring(0, 6);
  }
}

/// Soporte interno del negocio con sesión (F8, v2.11): la persona elige la
/// categoría y el nivel de emergencia; se sugiere uno según la categoría.
class CategoriaSoporte {
  CategoriaSoporte._();

  static const etiquetas = <String, String>{
    'tecnico': 'Problema técnico',
    'cobro': 'Cobros o pagos',
    'acceso': 'Acceso a la cuenta',
    'consulta': 'Consulta general',
  };

  static const prioridades = <String, String>{
    PrioridadSoporte.critica: 'Crítica',
    PrioridadSoporte.media: 'Media',
    PrioridadSoporte.baja: 'Baja',
  };

  /// Qué significa cada nivel, para elegir con criterio.
  static const ayudaPrioridad = <String, String>{
    PrioridadSoporte.critica: 'No puedo trabajar o tengo un evento hoy.',
    PrioridadSoporte.media: 'Algo falla, pero puedo seguir trabajando.',
    PrioridadSoporte.baja: 'Duda o sugerencia, sin apuro.',
  };

  static String prioridadSugerida(String categoria) => switch (categoria) {
        'consulta' => PrioridadSoporte.baja,
        _ => PrioridadSoporte.media,
      };
}
