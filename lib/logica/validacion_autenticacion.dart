/// Validaciones locales de formulario. No autentican ni conservan datos.
class ValidacionAutenticacion {
  ValidacionAutenticacion._();

  static String? nombre(String? valor) =>
      (valor ?? '').trim().isEmpty ? 'Escribe el nombre de tu negocio.' : null;

  // El DERCAS no restringe telefono a un pais ni a un formato especifico.
  static String? telefono(String? valor) => (valor ?? '').trim().isEmpty
      ? 'Escribe el teléfono de tu negocio.'
      : null;

  static String? correo(String? valor) {
    final correo = (valor ?? '').trim();
    if (correo.isEmpty) return 'Escribe tu correo electrónico.';
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(correo)) {
      return 'Revisa el correo: debe tener un formato como nombre@dominio.com.';
    }
    return null;
  }

  static String? contrasena(String? valor) =>
      (valor ?? '').isEmpty ? 'Escribe tu contraseña.' : null;

  static String? contrasenaRegistro(String? valor) {
    final vacio = contrasena(valor);
    if (vacio != null) return vacio;
    // Minimo tecnico predeterminado de Firebase Auth, no politica adicional.
    return valor!.length < 6 ? 'Usa al menos 6 caracteres.' : null;
  }
}
