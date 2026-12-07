import '../../core/utilidades/fechas.dart';

/// Fecha y hora encontradas en una frase, y la frase sin ellas.
class FechaHoraVoz {
  const FechaHoraVoz({
    this.fechaClave,
    this.hora,
    this.minuto = 0,
    this.horaAmbigua = false,
    required this.resto,
  });

  /// `AAAA-MM-DD` en hora de Ecuador, o null si no se dijo un día.
  final String? fechaClave;

  /// 0–23, o null si no se dijo hora.
  final int? hora;
  final int minuto;

  /// "a las 3" sin "de la tarde/mañana": puede ser 03:00 o 15:00.
  final bool horaAmbigua;

  /// Texto sin las expresiones de fecha y hora.
  final String resto;

  bool get tieneHora => hora != null && !horaAmbigua;
}

/// Fechas relativas en español (F13, DERCAS 19.6): hoy, mañana, pasado
/// mañana, días de la semana, "en N días", "el 15", "15 de diciembre",
/// "15/12" y horas ("a las 5 de la tarde", "15:30", "mediodía").
/// Trabaja con `fechaClave`, nunca con horas del dispositivo (DERCAS 22.2).
class FechasVoz {
  FechasVoz._();

  static const _dias = ['lunes', 'martes', 'miercoles', 'jueves', 'viernes', 'sabado', 'domingo'];
  static const _meses = [
    'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio', 'julio', 'agosto', 'septiembre', 'octubre',
    'noviembre', 'diciembre',
  ];

  static int _diaSemana(String clave) {
    final p = clave.split('-').map(int.parse).toList();
    return DateTime.utc(p[0], p[1], p[2]).weekday;
  }

  static bool _valida(int a, int m, int d) {
    final f = DateTime.utc(a, m, d);
    return f.year == a && f.month == m && f.day == d;
  }

  static String _clave(int a, int m, int d) =>
      '${a.toString().padLeft(4, '0')}-${m.toString().padLeft(2, '0')}-${d.toString().padLeft(2, '0')}';

  /// Día y mes sin año: este año, o el próximo si ya pasó.
  static String? _sinAnio(int d, int m, String hoy) {
    final anio = int.parse(hoy.substring(0, 4));
    if (!_valida(anio, m, d)) return null;
    final c = _clave(anio, m, d);
    return c.compareTo(hoy) >= 0 ? c : (_valida(anio + 1, m, d) ? _clave(anio + 1, m, d) : null);
  }

  /// [texto] ya normalizado con `TextoVoz.normalizar`. [hoy]: `AAAA-MM-DD`.
  static FechaHoraVoz extraer(String texto, String hoy) {
    var t = ' $texto ';
    String? fecha;
    int? hora;
    var minuto = 0;
    var ambigua = false;

    String quitar(Match m) {
      t = t.replaceRange(m.start, m.end, ' ');
      return m.group(0)!;
    }

    // --- Hora (primero, porque "de la mañana" no es el día de mañana) ---
    final mediodia = RegExp(r' (?:a(?:l)? )?medio ?dia ').firstMatch(t);
    final medianoche = RegExp(r' (?:a (?:la )?)?media ?noche ').firstMatch(t);
    if (mediodia != null) {
      quitar(mediodia);
      hora = 12;
    } else if (medianoche != null) {
      quitar(medianoche);
      hora = 0;
    } else {
      final h = RegExp(
        r' (?:a las?|a eso de las?|desde las?) (\d{1,2})(?:[:.h](\d{2})| y (media|cuarto)| (?:y )?(\d{1,2}) minutos)?'
        r'(?: ?(am|a m|pm|p m|de la manana|de la tarde|de la noche|de la madrugada|en la manana|en la tarde|en la noche|por la manana|por la tarde|por la noche|hrs|horas))? ',
      ).firstMatch(t);
      final hSola = h ?? RegExp(r' (\d{1,2}):(\d{2})()()(?: ?(am|pm))? ').firstMatch(t);
      if (hSola != null) {
        var hh = int.parse(hSola.group(1)!);
        final mm = hSola.group(2) != null
            ? int.parse(hSola.group(2)!)
            : switch (hSola.group(3)) { 'media' => 30, 'cuarto' => 15, _ => int.tryParse(hSola.group(4) ?? '') ?? 0 };
        final sufijo = hSola.group(5) ?? '';
        final tarde = RegExp(r'pm|p m|tarde|noche').hasMatch(sufijo);
        final manana = RegExp(r'am|a m|manana|madrugada').hasMatch(sufijo);
        if (hh <= 23 && mm <= 59) {
          quitar(hSola);
          if (tarde && hh < 12) hh += 12;
          if (manana && hh == 12) hh = 0;
          // Sin indicación, de 1 a 6 puede ser madrugada o tarde: se pregunta.
          ambigua = !tarde && !manana && hSola.group(2) == null && hh >= 1 && hh <= 6;
          hora = hh;
          minuto = mm;
        }
      }
    }

    // --- Día ---
    final expresiones = <RegExp, String? Function(Match)>{
      RegExp(r' pasado manana '): (_) => Fechas.sumarDias(hoy, 2),
      RegExp(r' (?:hoy|esta noche|esta tarde) '): (_) => hoy,
      RegExp(r' manana '): (_) => Fechas.sumarDias(hoy, 1),
      RegExp(r' (?:dentro de|en) (\d{1,3}) dias? '): (m) => Fechas.sumarDias(hoy, int.parse(m.group(1)!)),
      RegExp(r' (?:dentro de|en) una semana '): (_) => Fechas.sumarDias(hoy, 7),
      RegExp(r' (?:el )?(\d{1,2})/(\d{1,2})(?:/(\d{4}))? '): (m) {
        final d = int.parse(m.group(1)!), mes = int.parse(m.group(2)!);
        if (m.group(3) != null) {
          final a = int.parse(m.group(3)!);
          return _valida(a, mes, d) ? _clave(a, mes, d) : null;
        }
        return _sinAnio(d, mes, hoy);
      },
      RegExp(' (?:el )?(\\d{1,2}) de (${_meses.join('|')})(?: (?:del?|de) (\\d{4}))? '): (m) {
        final d = int.parse(m.group(1)!), mes = _meses.indexOf(m.group(2)!) + 1;
        if (m.group(3) != null) {
          final a = int.parse(m.group(3)!);
          return _valida(a, mes, d) ? _clave(a, mes, d) : null;
        }
        return _sinAnio(d, mes, hoy);
      },
      // "el sábado 12": manda el número del día (v2.22).
      RegExp(' (?:el |este |esta )?(?:${_dias.join('|')}) ([0-9]{1,2}) '): (m) {
        final d = int.parse(m.group(1)!);
        var a = int.parse(hoy.substring(0, 4)), mes = int.parse(hoy.substring(5, 7));
        for (var i = 0; i < 3; i++) {
          if (_valida(a, mes, d) && _clave(a, mes, d).compareTo(hoy) >= 0) return _clave(a, mes, d);
          mes++;
          if (mes > 12) {
            mes = 1;
            a++;
          }
        }
        return null;
      },
      RegExp(' (?:el |este |esta |el proximo |el otro |proximo )?(${_dias.join('|')})( que viene| proximo)? '): (m) {
        final objetivo = _dias.indexOf(m.group(1)!) + 1;
        final siguiente = m.group(0)!.contains('proximo') || m.group(2) != null || m.group(0)!.contains('otro');
        var dif = (objetivo - _diaSemana(hoy)) % 7;
        // "el sábado" siendo sábado = hoy; "el próximo sábado" = en 7 días.
        if (dif == 0 && siguiente) dif = 7;
        return Fechas.sumarDias(hoy, dif);
      },
      // "el 15" (sin mes): este mes, o el siguiente si ya pasó.
      RegExp(r' el (?:dia )?(\d{1,2}) '): (m) {
        final d = int.parse(m.group(1)!);
        var a = int.parse(hoy.substring(0, 4)), mes = int.parse(hoy.substring(5, 7));
        for (var i = 0; i < 3; i++) {
          if (_valida(a, mes, d) && _clave(a, mes, d).compareTo(hoy) >= 0) return _clave(a, mes, d);
          mes++;
          if (mes > 12) {
            mes = 1;
            a++;
          }
        }
        return null;
      },
    };
    for (final MapEntry(key: re, value: calcular) in expresiones.entries) {
      final m = re.firstMatch(t);
      if (m == null) continue;
      // Una fecha dicha pero imposible ("31 de febrero") no se reinterpreta
      // con otra regla: queda sin fecha y se pregunta.
      quitar(m);
      fecha = calcular(m);
      break;
    }
    return FechaHoraVoz(
      fechaClave: fecha,
      hora: hora,
      minuto: minuto,
      horaAmbigua: ambigua,
      resto: t.replaceAll(RegExp(r'\s+'), ' ').trim(),
    );
  }

  /// Aclara una hora ambigua con la respuesta "de la tarde"/"de la mañana".
  static int? aclararHora(int hora, String respuesta) {
    if (RegExp(r'tarde|noche|pm|p m').hasMatch(respuesta)) return hora < 12 ? hora + 12 : hora;
    if (RegExp(r'manana|madrugada|am|a m').hasMatch(respuesta)) return hora;
    return null;
  }
}
