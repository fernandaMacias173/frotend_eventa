// Textos de Autenticación en el idioma elegido (DERCAS 19.8, v2.32).
//
// Las validaciones de logica/ siguen decidiendo y devolviendo su mensaje en
// español; aquí solo se elige cómo se muestra. Los documentos legales no se
// traducen hasta su revisión legal (se muestra el aviso legalSoloEspanol).

import '../../l10n/textos.dart';
import '../../logica/soporte.dart';

final _maximo = RegExp(r'^Máximo (\d+) caracteres\.$');
final _mensajeCorto = RegExp(r'^Cuéntanos qué pasó \(al menos (\d+) caracteres\)\.$');

/// Mensaje de una validación de la lógica, en el idioma elegido.
String? mensajeValidacion(Textos t, String? mensaje) {
  if (mensaje == null) return null;
  final maximo = _maximo.firstMatch(mensaje);
  if (maximo != null) return t.recordatorioMaximo(maximo.group(1)!);
  final corto = _mensajeCorto.firstMatch(mensaje);
  if (corto != null) return t.soporteMensajeCorto(corto.group(1)!);
  return switch (mensaje) {
    'Escribe el nombre de tu negocio.' => t.authNombreVacio,
    'Escribe el teléfono de tu negocio.' => t.authTelefonoVacio,
    'Escribe tu correo electrónico.' => t.authCorreoVacio,
    'Revisa el correo: debe tener un formato como nombre@dominio.com.' => t.authCorreoInvalido,
    'Escribe tu contraseña.' => t.authContrasenaVacia,
    'Usa al menos 6 caracteres.' => t.authContrasenaCorta,
    'Escribe el correo con el que te registraste.' => t.authCorreoRegistrado,
    'Escribe un teléfono o WhatsApp para contactarte.' => t.soporteTelefonoVacio,
    'Revisa el número: usa solo dígitos, espacios, + o guiones.' => t.soporteTelefonoInvalido,
    'Escribe el código que te envió soporte.' => t.authCodigoVacio,
    'El código tiene 8 letras y números, como K7PM-3QXD.' => t.authCodigoInvalido,
    'Las contraseñas no coinciden.' => t.authNoCoinciden,
    'Escribe el correo o el teléfono con que registraste tu negocio.' => t.authDatoVacio,
    'Revisa el teléfono: usa solo dígitos, espacios, + o guiones.' => t.authTelefonoInvalido,
    _ => mensaje,
  };
}

/// Envuelve un validador de la lógica para mostrar su mensaje traducido.
String? Function(String?) validadorTraducido(Textos t, String? Function(String?) validar) =>
    (v) => mensajeValidacion(t, validar(v));

/// Nombre del tipo de problema de la ayuda de acceso.
String tipoProblema(Textos t, TipoProblema tipo) => switch (tipo) {
      TipoProblema.acceso => t.authTipoAcceso,
      TipoProblema.urgenciaEvento => t.authTipoUrgente,
      TipoProblema.tecnico => t.soporteCategoriaTecnico,
      TipoProblema.consulta => t.soporteCategoriaConsulta,
    };
