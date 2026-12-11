/// Texto listo para la lectura en voz alta de Flexi (v2.26). Lógica pura.
///
/// El sintetizador hace pausas raras con viñetas, asteriscos, emojis y
/// símbolos; aquí se dejan solo frases limpias y los montos se leen como
/// "25,50 dólares".
class TextoHablado {
  TextoHablado._();

  /// Tope por fragmento: Android rechaza textos muy largos (≈4000).
  static const maxFragmento = 3000;

  static String limpiar(String texto) {
    var t = texto;
    // Emojis y pictogramas (rangos Unicode de símbolos y banderas).
    t = t.replaceAll(RegExp(r'[\u{1F000}-\u{1FAFF}\u{2600}-\u{27BF}\u{FE0F}\u{200D}]', unicode: true), ' ');
    // Montos: "$1.234,50" → "1.234,50 dólares".
    t = t.replaceAllMapped(RegExp(r'\$\s?(\d[\d.]*(?:,\d{1,2})?)'), (m) => '${m[1]} dólares');
    // Viñetas y encabezados al inicio de línea.
    t = t.replaceAll(RegExp(r'^\s*(?:[-*•·#>]+|\d+[.)])\s+', multiLine: true), '');
    // Marcas de formato sueltas.
    t = t.replaceAll(RegExp(r'[*_#`~|<>\[\]{}]'), ' ');
    t = t.replaceAll(RegExp(r'\s*[·•→]\s*'), ', ');
    t = t.replaceAll('…', '.');
    t = t.replaceAll(RegExp(r'\s*/\s*(?=[a-záéíóú])'), ' por ');
    // Cada salto de línea es el fin de una frase (pausa natural, no corte).
    t = t.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).map((l) {
      return RegExp(r'[.!?:;,]$').hasMatch(l) ? l : '$l.';
    }).join(' ');
    t = t.replaceAll(RegExp(r'\s+([,.;:!?])'), r'$1');
    t = t.replaceAll(RegExp(r'([,.;:])\1+'), r'$1');
    return t.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  /// Fragmentos que respetan el final de las frases, ninguno más largo que
  /// [maxFragmento]. Lo normal es un solo fragmento (voz continua).
  static List<String> fragmentos(String texto, {int maximo = maxFragmento}) {
    final limpio = limpiar(texto);
    if (limpio.isEmpty) return const [];
    if (limpio.length <= maximo) return [limpio];
    final frases = RegExp(r'[^.!?]+[.!?]*\s*').allMatches(limpio).map((m) => m[0]!);
    final salida = <String>[];
    var actual = StringBuffer();
    for (final f in frases) {
      if (actual.length + f.length > maximo && actual.isNotEmpty) {
        salida.add(actual.toString().trim());
        actual = StringBuffer();
      }
      if (f.length > maximo) {
        for (var i = 0; i < f.length; i += maximo) {
          salida.add(f.substring(i, (i + maximo).clamp(0, f.length)).trim());
        }
      } else {
        actual.write(f);
      }
    }
    if (actual.isNotEmpty) salida.add(actual.toString().trim());
    return salida.where((s) => s.isNotEmpty).toList();
  }
}
