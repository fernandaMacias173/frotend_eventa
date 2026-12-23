import '../idioma.dart';

/// Utilidad única de formato de dinero (centavos enteros, DERCAS 22.2).
///
/// Formato de Ecuador: coma decimal y punto para miles ($25,50 / $1.234,56).
/// v2.32 (19.8): con la app en inglés, punto decimal y coma para miles
/// ($25.50 / $1,234.56). El valor guardado siempre es el mismo.
class Dinero {
  Dinero._();

  /// Formatea centavos enteros a texto con 2 decimales.
  static String formatear(int centavos) {
    final negativo = centavos < 0;
    final absoluto = centavos.abs();
    final entero = absoluto ~/ 100;
    final decimales = (absoluto % 100).toString().padLeft(2, '0');
    return '${negativo ? '-' : ''}\$${_separarMiles(entero)}${_decimal()}$decimales';
  }

  /// Convierte lo que escribe el usuario a centavos enteros, sin `double`.
  /// Acepta "25", "25,5", "25,50", "1.234,56" y "$ 1.234,56" (en inglés,
  /// "25.5", "25.50" y "1,234.56").
  /// Devuelve null si el texto no es un monto válido no negativo.
  static int? aCentavos(String texto) {
    final miles = _miles();
    final decimal = _decimal();
    final limpio = texto.replaceAll(RegExp(r'[\s$]'), '');
    final formato = RegExp('^(\\d{1,3}(\\$miles\\d{3})+|\\d+)(\\$decimal\\d{1,2})?\$');
    if (!formato.hasMatch(limpio)) return null;
    final partes = limpio.split(decimal);
    final entero = int.parse(partes[0].replaceAll(miles, ''));
    final decimales = partes.length > 1 ? partes[1].padRight(2, '0') : '00';
    return entero * 100 + int.parse(decimales);
  }

  /// Texto editable sin símbolo: 123456 -> "1.234,56" ("1,234.56" en inglés).
  static String aTextoEditable(int centavos) => formatear(centavos).substring(1);

  static String _separarMiles(int numero) {
    final texto = numero.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < texto.length; i++) {
      if (i > 0 && (texto.length - i) % 3 == 0) buffer.write(_miles());
      buffer.write(texto[i]);
    }
    return buffer.toString();
  }

  static String _decimal() => IdiomaActual.ingles ? '.' : ',';
  static String _miles() => IdiomaActual.ingles ? ',' : '.';
}
