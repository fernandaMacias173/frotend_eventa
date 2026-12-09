import 'package:flutter/services.dart';

/// Hora `HH:mm` mientras se escribe: solo dígitos (máximo 4) y los dos
/// puntos se ponen solos, "1530" → "15:30".
class FormatoHora extends TextInputFormatter {
  const FormatoHora();

  /// "15:30" a partir de los dígitos escritos (o lo parcial: "1", "15:", "15:3").
  static String formatear(String texto) {
    var d = texto.replaceAll(RegExp(r'[^0-9]'), '');
    if (d.length > 4) d = d.substring(0, 4);
    if (d.length < 2) return d;
    // Con 2 dígitos se añade ":" solo si el usuario siguió escribiendo.
    return d.length == 2 ? d : '${d.substring(0, 2)}:${d.substring(2)}';
  }

  /// "HH:mm" de [hora] y [minuto], con ceros a la izquierda.
  static String de(int hora, int minuto) =>
      '${hora.toString().padLeft(2, '0')}:${minuto.toString().padLeft(2, '0')}';

  /// (hora, minuto) de un texto "HH:mm" válido, o null.
  static (int, int)? leer(String texto) {
    final m = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(texto.trim());
    if (m == null) return null;
    final h = int.parse(m.group(1)!), min = int.parse(m.group(2)!);
    return h < 24 && min < 60 ? (h, min) : null;
  }

  @override
  TextEditingValue formatEditUpdate(TextEditingValue anterior, TextEditingValue nuevo) {
    final texto = formatear(nuevo.text);
    return TextEditingValue(text: texto, selection: TextSelection.collapsed(offset: texto.length));
  }
}
