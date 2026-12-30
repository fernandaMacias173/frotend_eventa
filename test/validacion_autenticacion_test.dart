import 'package:eventaflex/logica/validacion_autenticacion.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Nombre y telefono obligatorios sin imponer formato no definido', () {
    expect(ValidacionAutenticacion.nombre('  '), isNotNull);
    expect(ValidacionAutenticacion.nombre('Mi negocio'), isNull);
    expect(ValidacionAutenticacion.telefono('  '), isNotNull);
    expect(ValidacionAutenticacion.telefono('+593 00 000 0000'), isNull);
  });
  test('Correo valida vacios y estructura basica', () {
    for (final correo in [
      null,
      '',
      'prueba',
      'a@',
      '@dominio.com',
      'a b@c.com',
    ]) {
      expect(ValidacionAutenticacion.correo(correo), isNotNull);
    }
    expect(ValidacionAutenticacion.correo(' prueba@example.com '), isNull);
  });
  test('Contraseña de registro valida minimo sin modificar su contenido', () {
    expect(ValidacionAutenticacion.contrasenaRegistro(null), isNotNull);
    expect(ValidacionAutenticacion.contrasenaRegistro('12345'), isNotNull);
    // Mínimo de 8, igual que la política de contraseñas de Firebase Auth.
    expect(ValidacionAutenticacion.contrasenaRegistro('1234567'), isNotNull);
    expect(ValidacionAutenticacion.contrasenaRegistro('12345678'), isNull);
    expect(ValidacionAutenticacion.contrasena(''), isNotNull);
  });
}
