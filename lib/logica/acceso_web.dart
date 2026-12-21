import 'dart:convert';

/// Respuesta de `POST /cuenta/sesion-web` del Worker (DERCAS 5.1 y 24.3,
/// v2.30). Solo [autorizada] abre la App Web.
enum MotivoAccesoWeb {
  autorizada,
  sinAccesoWeb,
  suspendido,
  enEliminacion,
  sinNegocio,
  cuentaNoPermitida,
  sesionVencida,
  demasiados,
  noDisponible,
  sinConexion,

  /// La sesión web ya abierta dejó de tener permiso (se quitó el acceso o se
  /// suspendió el negocio): las reglas rechazan la lectura.
  accesoPerdido,
}

class ResultadoSesionWeb {
  const ResultadoSesionWeb(this.motivo, {this.token, this.whatsapp});

  final MotivoAccesoWeb motivo;

  /// Custom token con `canal: 'web'`; solo con [MotivoAccesoWeb.autorizada].
  final String? token;

  /// WhatsApp de soporte (solo dígitos), cuando el Worker lo entrega.
  final String? whatsapp;

  /// Interpreta la respuesta del Worker. Todo lo inesperado cuenta como
  /// servicio no disponible: nunca se abre la web por una respuesta dudosa.
  static ResultadoSesionWeb desdeRespuesta(int codigo, String cuerpo) {
    Object? datos;
    try {
      datos = jsonDecode(cuerpo);
    } catch (_) {
      datos = null;
    }
    final mapa = datos is Map ? datos : const {};
    final numero = mapa['whatsapp'];
    final whatsapp = numero is String && RegExp(r'^\d{8,15}$').hasMatch(numero) ? numero : null;
    if (codigo == 200) {
      final token = mapa['token'];
      return mapa['estado'] == 'autorizada' && token is String && token.isNotEmpty
          ? ResultadoSesionWeb(MotivoAccesoWeb.autorizada, token: token)
          : const ResultadoSesionWeb(MotivoAccesoWeb.noDisponible);
    }
    if (codigo == 401) return const ResultadoSesionWeb(MotivoAccesoWeb.sesionVencida);
    if (codigo == 429) return const ResultadoSesionWeb(MotivoAccesoWeb.demasiados);
    if (codigo != 403) return const ResultadoSesionWeb(MotivoAccesoWeb.noDisponible);
    return switch (mapa['error']) {
      'sin_acceso_web' => ResultadoSesionWeb(MotivoAccesoWeb.sinAccesoWeb, whatsapp: whatsapp),
      'suspendido' => ResultadoSesionWeb(MotivoAccesoWeb.suspendido, whatsapp: whatsapp),
      'en_eliminacion' => const ResultadoSesionWeb(MotivoAccesoWeb.enEliminacion),
      'sin_negocio' => const ResultadoSesionWeb(MotivoAccesoWeb.sinNegocio),
      'cuenta_no_permitida' => const ResultadoSesionWeb(MotivoAccesoWeb.cuentaNoPermitida),
      // 403 sin motivo conocido (p. ej. origen no autorizado): no culpar a la cuenta.
      _ => const ResultadoSesionWeb(MotivoAccesoWeb.noDisponible),
    };
  }
}

/// Textos de la entrada web. Los motivos "de pantalla completa" muestran una
/// página propia; el resto es un aviso en el formulario de inicio de sesión.
class TextosAccesoWeb {
  TextosAccesoWeb._();

  static bool pantallaCompleta(MotivoAccesoWeb m) => switch (m) {
        MotivoAccesoWeb.sinAccesoWeb ||
        MotivoAccesoWeb.suspendido ||
        MotivoAccesoWeb.enEliminacion ||
        MotivoAccesoWeb.sinNegocio ||
        MotivoAccesoWeb.cuentaNoPermitida ||
        MotivoAccesoWeb.accesoPerdido =>
          true,
        _ => false,
      };

  static String titulo(MotivoAccesoWeb m) => switch (m) {
        MotivoAccesoWeb.sinAccesoWeb => 'El acceso web es una función de pago',
        MotivoAccesoWeb.suspendido => 'Tu negocio está suspendido',
        MotivoAccesoWeb.enEliminacion => 'Tu cuenta se está eliminando',
        MotivoAccesoWeb.sinNegocio => 'No encontramos tu negocio',
        MotivoAccesoWeb.accesoPerdido => 'Tu sesión web se cerró',
        _ => 'Esta cuenta no puede entrar aquí',
      };

  static String mensaje(MotivoAccesoWeb m) => switch (m) {
        MotivoAccesoWeb.sinAccesoWeb =>
          'Tu cuenta funciona en el teléfono como siempre. Para usar EventaFlex desde la computadora, '
              'escríbenos y activamos el acceso web de tu negocio.',
        MotivoAccesoWeb.suspendido =>
          'Mientras esté suspendido no puedes ver ni cambiar sus datos, ni aquí ni en el teléfono. '
              'Escríbenos para resolverlo.',
        MotivoAccesoWeb.enEliminacion =>
          'Pediste eliminar tu cuenta y el proceso está en curso. Ya no puedes entrar a sus datos.',
        MotivoAccesoWeb.sinNegocio =>
          'Tu cuenta no tiene un negocio registrado. Si la creaste hace poco, termina el registro en la '
              'app EventaFlex de tu teléfono.',
        MotivoAccesoWeb.accesoPerdido =>
          'Se quitó el acceso web de tu negocio o el negocio fue suspendido. Vuelve a iniciar sesión '
              'para ver el motivo.',
        _ => 'La App Web es solo para dueños de negocios con el acceso web activo.',
      };

  /// Aviso breve en el inicio de sesión para los motivos que no son de pantalla completa.
  static String aviso(MotivoAccesoWeb m) => switch (m) {
        MotivoAccesoWeb.sesionVencida => 'Por seguridad, vuelve a escribir tu correo y contraseña.',
        MotivoAccesoWeb.demasiados => 'Demasiados intentos. Espera un minuto e inténtalo de nuevo.',
        MotivoAccesoWeb.sinConexion => 'Sin conexión a internet. Verifica tu red e inténtalo de nuevo.',
        _ => 'No pudimos comprobar tu acceso web. Inténtalo de nuevo en unos minutos.',
      };

  static String mensajeWhatsapp(MotivoAccesoWeb m, String correo) {
    final cuenta = correo.trim().isEmpty ? '' : ' Mi cuenta es: ${correo.trim()}';
    return m == MotivoAccesoWeb.suspendido
        ? 'Hola, soporte de EventaFlex. Mi negocio aparece suspendido y necesito ayuda.$cuenta'
        : 'Hola, soporte de EventaFlex. Quiero activar el acceso web para mi negocio.$cuenta';
  }
}
