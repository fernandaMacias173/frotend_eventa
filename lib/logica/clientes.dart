/// Reglas puras de clientes y CRM (DERCAS 10 y 22.1). Sin Flutter ni Firebase.
class ReglasClientes {
  ReglasClientes._();

  static const maxNombre = 100;
  static const maxCorreo = 100;
  static const maxDireccion = 200;
  static const maxNotas = 500;

  /// Valor guardado en `categoria` → texto mostrado. `nuevo` se muestra
  /// como "Normal" (DERCAS 10, v2.7).
  static const etiquetas = <String, String>{
    'nuevo': 'Normal',
    'recurrente': 'Recurrente',
    'vip': 'VIP',
  };

  /// Categoría según eventos Confirmados o Finalizados y los umbrales del
  /// perfil. Con 0 eventos siempre es `nuevo` (DERCAS 10). Si el dueño lo
  /// marcó como VIP a mano (`esVipManual`, v2.24), es VIP sin importar los
  /// eventos; si no, manda la clasificación automática.
  static String categoria({
    required int totalEventos,
    required int umbralRecurrente,
    required int umbralVip,
    bool esVipManual = false,
  }) {
    if (esVipManual) return 'vip';
    if (totalEventos <= 0) return 'nuevo';
    if (totalEventos >= umbralVip) return 'vip';
    if (totalEventos >= (umbralRecurrente < 1 ? 1 : umbralRecurrente)) {
      return 'recurrente';
    }
    return 'nuevo';
  }

  /// Teléfono a formato internacional (`+593999999999`). Acepta números de
  /// Ecuador con 0 inicial ("099 123 4567"), con 593 o con + de otro país.
  static String? normalizarWhatsapp(String texto) {
    final limpio = texto.trim();
    if (!RegExp(r'^\+?[0-9\s\-()]+$').hasMatch(limpio)) return null;
    final digitos = limpio.replaceAll(RegExp(r'[^0-9]'), '');
    String resultado;
    if (limpio.startsWith('+')) {
      resultado = digitos;
    } else if (digitos.startsWith('593')) {
      resultado = digitos;
    } else if (digitos.startsWith('0') && digitos.length == 10) {
      resultado = '593${digitos.substring(1)}';
    } else if (digitos.length == 9 && digitos.startsWith('9')) {
      resultado = '593$digitos';
    } else {
      return null;
    }
    if (resultado.length < 8 || resultado.length > 15) return null;
    return '+$resultado';
  }

  static String? validarNombre(String? valor) {
    final texto = (valor ?? '').trim();
    if (texto.isEmpty) return 'Escribe el nombre del cliente.';
    if (texto.length > maxNombre) return 'Usa como máximo $maxNombre caracteres.';
    return null;
  }

  static String? validarWhatsapp(String? valor) =>
      normalizarWhatsapp(valor ?? '') == null
      ? 'Escribe un número válido, por ejemplo 0991234567.'
      : null;

  static String? validarCorreo(String? valor) {
    final texto = (valor ?? '').trim();
    if (texto.isEmpty) return null;
    if (texto.length > maxCorreo ||
        !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(texto)) {
      return 'Revisa el correo.';
    }
    return null;
  }

  /// Cédula (10 dígitos) o RUC (13 dígitos), opcional.
  static String? validarIdentificacion(String? valor) {
    final texto = (valor ?? '').trim();
    if (texto.isEmpty) return null;
    return RegExp(r'^([0-9]{10}|[0-9]{13})$').hasMatch(texto)
        ? null
        : 'La cédula tiene 10 dígitos y el RUC 13.';
  }

  static String? validarLargo(String? valor, int maximo) =>
      (valor ?? '').trim().length > maximo
      ? 'Usa como máximo $maximo caracteres.'
      : null;

  /// ¿Coincide con la búsqueda por nombre (sin tildes) o por teléfono?
  static bool coincide({
    required String nombre,
    required String whatsapp,
    required String busqueda,
  }) {
    final consulta = _sinTildes(busqueda.trim().toLowerCase());
    if (consulta.isEmpty) return true;
    if (_sinTildes(nombre.toLowerCase()).contains(consulta)) return true;
    final digitos = consulta.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitos.isEmpty) return false;
    final telefono = whatsapp.replaceAll(RegExp(r'[^0-9]'), '');
    // "0991..." debe encontrar "+593991...".
    final sinCero = digitos.startsWith('0') ? digitos.substring(1) : digitos;
    return telefono.contains(digitos) || telefono.contains(sinCero);
  }

  static String _sinTildes(String texto) {
    const con = 'áéíóúüñ';
    const sin = 'aeiouun';
    final buffer = StringBuffer();
    for (final c in texto.split('')) {
      final i = con.indexOf(c);
      buffer.write(i < 0 ? c : sin[i]);
    }
    return buffer.toString();
  }

  /// Enlaces externos abiertos por el usuario (RF-06, sin API de WhatsApp).
  static Uri enlaceWhatsapp(String whatsapp) =>
      Uri.parse('https://wa.me/${whatsapp.replaceAll(RegExp(r'[^0-9]'), '')}');

  static Uri enlaceLlamada(String whatsapp) => Uri(scheme: 'tel', path: whatsapp);
}
