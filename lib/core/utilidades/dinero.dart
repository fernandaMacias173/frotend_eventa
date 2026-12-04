/// Utilidad única de formato de dinero (centavos enteros, DERCAS 22.2).
///
/// Formato de Ecuador: coma decimal y punto para miles ($25,50 / $1.234,56).
class Dinero {
  Dinero._();

  /// Formatea centavos enteros a texto con 2 decimales.
  static String formatear(int centavos) {
    final negativo = centavos < 0;
    final absoluto = centavos.abs();
    final entero = absoluto ~/ 100;
    final decimales = (absoluto % 100).toString().padLeft(2, '0');
    return '${negativo ? '-' : ''}\$${_separarMiles(entero)},$decimales';
  }

  static String _separarMiles(int numero) {
    final texto = numero.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < texto.length; i++) {
      if (i > 0 && (texto.length - i) % 3 == 0) buffer.write('.');
      buffer.write(texto[i]);
    }
    return buffer.toString();
  }
}
