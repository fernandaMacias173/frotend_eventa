/// Normalización del texto dictado o escrito (F13, DERCAS 19.6). Lógica pura.
class TextoVoz {
  TextoVoz._();

  static const _tildes = {'á': 'a', 'é': 'e', 'í': 'i', 'ó': 'o', 'ú': 'u', 'ü': 'u', 'ñ': 'n'};

  /// Minúsculas, sin tildes ni signos (se conservan dígitos, `,` `.` `:` `/`
  /// y `$` porque forman montos, horas y fechas) y con números en cifras.
  static String normalizar(String texto) {
    var t = texto.toLowerCase();
    t = t.split('').map((c) => _tildes[c] ?? c).join();
    t = t.replaceAll(RegExp(r'[¿?¡!;"“”()]'), ' ');
    // Coma o punto de puntuación (no decimal) → espacio.
    t = t.replaceAll(RegExp(r'(?<!\d)[,.]|[,.](?!\d)'), ' ');
    t = t.replaceAll(RegExp(r'\s+'), ' ').trim();
    return NumerosVoz.aCifras(coloquial(t));
  }

  /// Abreviaturas y errores típicos de dictado o de chat ("q", "pa",
  /// "kuanto", "qedan"), palabra por palabra.
  static const _palabras = {
    'q': 'que', 'k': 'que', 'ke': 'que', 'pa': 'para', 'xq': 'porque', 'pq': 'porque', 'porq': 'porque',
    'porfa': 'por favor', 'porfis': 'por favor', 'plis': 'por favor', 'pls': 'por favor',
    'tmb': 'tambien', 'tb': 'tambien', 'kiero': 'quiero', 'kuanto': 'cuanto', 'cuato': 'cuanto', 'cuanot': 'cuanto',
    'kuantos': 'cuantos', 'kuantas': 'cuantas', 'qedan': 'quedan', 'qeda': 'queda', 'kedan': 'quedan', 'keda': 'queda',
    'hoi': 'hoy', 'oy': 'hoy', 'maniana': 'manana', 'mnana': 'manana', 'manan': 'manana', 'ola': 'hola', 'holi': 'hola',
    'grax': 'gracias', 'grcs': 'gracias', 'd': 'de', 'ganao': 'ganado', 'pagao': 'pagado', 'cobrao': 'cobrado',
    'pasao': 'pasado', 'toy': 'estoy', 'sabdo': 'sabado', 'domigo': 'domingo',
  };

  /// Frases coloquiales de Ecuador llevadas a la forma que entiende el
  /// asistente ("¿qué más?" es un saludo; "plata" es dinero).
  static final _frases = <(RegExp, String)>[
    (RegExp(r'^(?:hola )?que mas(?: (?:mijo|mija|pana|veci))?$'), 'hola'),
    (RegExp(r'\bcomo (?:estamos|ando|voy|vamos|va) (?:de|con|la|el) (?:plata|dinero|billete|negocio)\b'), 'como voy este mes'),
    (RegExp(r'\bquien(?:es)? (?:me )?debe(?:n)?\b'), 'cuanto me deben'),
    (RegExp(r'\bcuanto (?:me )?queda (?:de|en) (?:la )?caja\b'), 'como va la caja'),
    (RegExp(r'\be (\w+(?:ado|ido))\b'), r'he $1'),
  ];

  static String coloquial(String t) {
    var r = t.split(' ').map((p) => _palabras[p] ?? p).join(' ');
    for (final (patron, forma) in _frases) {
      r = forma.contains(r'$1')
          ? r.replaceAllMapped(patron, (m) => forma.replaceAll(r'$1', m.group(1)!))
          : r.replaceAll(patron, forma);
    }
    return r;
  }

  /// Quita palabras vacías al inicio y al final ("el", "la", "de"...).
  static String recortar(String t) {
    const vacias = {'el', 'la', 'los', 'las', 'de', 'del', 'un', 'una', 'para', 'a', 'al', 'y', 'que', 'en', 'con', 'por'};
    final p = t.split(' ').where((e) => e.isNotEmpty).toList();
    while (p.isNotEmpty && vacias.contains(p.first)) {
      p.removeAt(0);
    }
    while (p.isNotEmpty && vacias.contains(p.last)) {
      p.removeLast();
    }
    return p.join(' ');
  }

  /// Recupera de [original] (lo dictado o escrito, con tildes) las palabras
  /// de [normalizado] y las devuelve con mayúscula inicial: "carlos pérez"
  /// → "Carlos Pérez". Si no se encuentran, capitaliza [normalizado].
  static String restaurar(String original, String normalizado) {
    final buscadas = normalizado.split(' ').where((p) => p.isNotEmpty).toList();
    if (buscadas.isEmpty) return '';
    final tokens = original
        .replaceAll(RegExp(r'[¿?¡!;"“”()]'), ' ')
        .replaceAll(RegExp(r'(?<!\d)[,.]|[,.](?!\d)'), ' ')
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    String base(String p) => p.toLowerCase().split('').map((c) => _tildes[c] ?? c).join();
    for (var i = 0; i + buscadas.length <= tokens.length; i++) {
      var igual = true;
      for (var j = 0; j < buscadas.length && igual; j++) {
        igual = base(tokens[i + j]) == buscadas[j];
      }
      if (igual) {
        return [
          for (final p in tokens.sublist(i, i + buscadas.length))
            p.length <= 2 && i > 0 && {'de', 'del', 'la', 'y'}.contains(p.toLowerCase())
                ? p.toLowerCase()
                : '${p[0].toUpperCase()}${p.substring(1).toLowerCase()}',
        ].join(' ');
      }
    }
    return buscadas.map(capitalizar).join(' ');
  }

  /// Primera letra en mayúscula, para conceptos y títulos.
  static String capitalizar(String t) => t.isEmpty ? t : '${t[0].toUpperCase()}${t.substring(1)}';

  /// Palabra en singular aproximado, para comparar con el catálogo.
  static String singular(String palabra) {
    if (palabra.length > 4 && palabra.endsWith('es') && !palabra.endsWith('ces')) {
      return palabra.substring(0, palabra.length - 2);
    }
    if (palabra.endsWith('ces')) return '${palabra.substring(0, palabra.length - 3)}z';
    if (palabra.length > 3 && palabra.endsWith('s')) return palabra.substring(0, palabra.length - 1);
    return palabra;
  }
}

/// Números dichos en palabras → cifras ("cincuenta y cinco" → "55").
class NumerosVoz {
  NumerosVoz._();

  static const _unidades = {
    'cero': 0, 'un': 1, 'uno': 1, 'una': 1, 'dos': 2, 'tres': 3, 'cuatro': 4, 'cinco': 5, 'seis': 6,
    'siete': 7, 'ocho': 8, 'nueve': 9, 'diez': 10, 'once': 11, 'doce': 12, 'trece': 13, 'catorce': 14,
    'quince': 15, 'dieciseis': 16, 'diecisiete': 17, 'dieciocho': 18, 'diecinueve': 19, 'veinte': 20,
    'veintiun': 21, 'veintiuno': 21, 'veintiuna': 21, 'veintidos': 22, 'veintitres': 23, 'veinticuatro': 24,
    'veinticinco': 25, 'veintiseis': 26, 'veintisiete': 27, 'veintiocho': 28, 'veintinueve': 29,
  };
  static const _decenas = {
    'treinta': 30, 'cuarenta': 40, 'cincuenta': 50, 'sesenta': 60, 'setenta': 70, 'ochenta': 80, 'noventa': 90,
  };
  static const _centenas = {
    'cien': 100, 'ciento': 100, 'doscientos': 200, 'doscientas': 200, 'trescientos': 300, 'trescientas': 300,
    'cuatrocientos': 400, 'cuatrocientas': 400, 'quinientos': 500, 'quinientas': 500, 'seiscientos': 600,
    'seiscientas': 600, 'setecientos': 700, 'setecientas': 700, 'ochocientos': 800, 'ochocientas': 800,
    'novecientos': 900, 'novecientas': 900,
  };

  static int? _valor(String p) => _unidades[p] ?? _decenas[p] ?? _centenas[p];

  /// "un"/"una" solo son números si van seguidos de otro número o de "mil";
  /// así "un evento" o "una boda" no cambian.
  static String aCifras(String texto) {
    final p = texto.split(' ');
    final salida = <String>[];
    var i = 0;
    while (i < p.length) {
      final inicio = _valor(p[i]);
      final esArticulo = {'un', 'una', 'uno'}.contains(p[i]);
      final siguienteNumerico = i + 1 < p.length && (_valor(p[i + 1]) != null || p[i + 1] == 'mil');
      if (inicio == null && p[i] != 'mil' || esArticulo && !siguienteNumerico) {
        salida.add(p[i]);
        i++;
        continue;
      }
      var total = 0, actual = 0, j = i;
      while (j < p.length) {
        final w = p[j];
        if (w == 'mil') {
          total += (actual == 0 ? 1 : actual) * 1000;
          actual = 0;
        } else if (w == 'y' && j + 1 < p.length && _unidades.containsKey(p[j + 1]) && actual % 100 >= 30 && actual % 10 == 0) {
          // "treinta y cinco": la "y" une decenas y unidades.
        } else if (_valor(w) != null) {
          final v = _valor(w)!;
          // Dos unidades seguidas ("cinco diez") son números distintos.
          if (actual > 0 && actual % 100 != 0 && v < 100 && !(actual % 10 == 0 && v < 10 && actual % 100 >= 30)) break;
          actual += v;
        } else {
          break;
        }
        j++;
      }
      salida.add('${total + actual}');
      i = j;
    }
    return salida.join(' ');
  }
}
