/// Utilidad unica de formato de dinero (centavos enteros).
class Dinero {
  Dinero._();

  /// Formatea centavos enteros a texto con 2 decimales.
  static String formatear(int centavos) {
    final negativo = centavos < 0;
    final absoluto = centavos.abs();
    final entero = absoluto ~/ 100;
    final decimales = (absoluto % 100).toString().padLeft(2, '0');
    final conSeparador = _separarMiles(entero);
    return '${negativo ? '-' : ''}\$$conSeparador.$decimales';
  }

  static String _separarMiles(int numero) {
    final texto = numero.toString();
    final buffer = StringBuffer();
    int contador = 0;
    for (int i = texto.length - 1; i >= 0; i--) {
      buffer.write(texto[i]);
      contador++;
      if (contador == 3 && i != 0) {
        buffer.write(',');
        contador = 0;
      }
    }
    return buffer.toString().split('').reversed.join();
  }
}
