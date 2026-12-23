import '../idioma.dart';

/// Utilidad de fechas por fechaClave (zona horaria de Ecuador). v2.32
/// (19.8): los nombres de meses y días siguen el idioma de la app; la zona
/// horaria y `fechaClave` no cambian.
class Fechas {
  Fechas._();

  /// Convierte una fecha a fechaClave (AAAA-MM-DD) en hora de Ecuador.
  static String fechaClave(DateTime fecha) {
    final ecuador = fecha.toUtc().subtract(const Duration(hours: 5));
    final anio = ecuador.year.toString().padLeft(4, '0');
    final mes = ecuador.month.toString().padLeft(2, '0');
    final dia = ecuador.day.toString().padLeft(2, '0');
    return '$anio-$mes-$dia';
  }

  /// Hora `HH:mm` de un instante en hora de Ecuador.
  static String horaEcuador(DateTime instante) {
    final e = instante.toUtc().subtract(const Duration(hours: 5));
    return '${e.hour.toString().padLeft(2, '0')}:${e.minute.toString().padLeft(2, '0')}';
  }

  /// Día (AAAA-MM-DD) y hora de Ecuador → instante real.
  static DateTime instanteEcuador(String clave, int hora, int minuto) {
    final p = clave.split('-').map(int.parse).toList();
    return DateTime.utc(p[0], p[1], p[2], hora + 5, minuto);
  }

  /// fechaClave del momento actual.
  static String ahora() => fechaClave(DateTime.now());

  /// Día elegido en el calendario (año/mes/día) → instante a las 12:00 de
  /// Ecuador, para que `fechaClave` sea ese mismo día en cualquier zona.
  static DateTime mediodiaEcuador(DateTime dia) =>
      DateTime.utc(dia.year, dia.month, dia.day, 17);

  /// `AAAA-MM-DD` → `DD/MM/AAAA`.
  static String legible(String clave) {
    final p = clave.split('-');
    return p.length == 3 ? '${p[2]}/${p[1]}/${p[0]}' : clave;
  }

  static const _meses = [
    'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio', 'julio',
    'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre',
  ];

  static const _monthsEn = [
    'January', 'February', 'March', 'April', 'May', 'June', 'July',
    'August', 'September', 'October', 'November', 'December',
  ];

  /// `AAAA-MM-DD` → `15 de marzo de 2027` (`March 15, 2027` en inglés).
  static String larga(String clave) {
    final p = clave.split('-');
    if (p.length != 3) return clave;
    final mes = int.tryParse(p[1]) ?? 0;
    if (mes < 1 || mes > 12) return clave;
    if (IdiomaActual.ingles) return '${_monthsEn[mes - 1]} ${int.parse(p[2])}, ${p[0]}';
    return '${int.parse(p[2])} de ${_meses[mes - 1]} de ${p[0]}';
  }

  static const _dias = [
    'lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado', 'domingo',
  ];

  static const _daysEn = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday',
  ];

  /// Nombre del mes (1–12) con mayúscula inicial: `Diciembre` (`December`).
  static String nombreMes(int mes) {
    final i = (mes - 1).clamp(0, 11);
    if (IdiomaActual.ingles) return _monthsEn[i];
    final m = _meses[i];
    return '${m[0].toUpperCase()}${m.substring(1)}';
  }

  /// Inicial del día de la semana (`DateTime.monday` = 1 → `L`; `M` en inglés).
  static String inicialDia(int diaSemana) => (IdiomaActual.ingles
      ? const ['M', 'T', 'W', 'T', 'F', 'S', 'S']
      : const ['L', 'M', 'X', 'J', 'V', 'S', 'D'])[(diaSemana - 1).clamp(0, 6)];

  /// Día del calendario (sin hora) → `AAAA-MM-DD` del mismo día.
  static String claveDeDia(DateTime dia) =>
      fechaClave(mediodiaEcuador(dia));

  /// `AAAA-MM-DD` + [dias] → `AAAA-MM-DD` (calendario, sin horas ni zonas).
  static String sumarDias(String clave, int dias) {
    final p = clave.split('-').map(int.parse).toList();
    final d = DateTime.utc(p[0], p[1], p[2] + dias);
    return '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
  }

  /// `AAAA-MM-DD` → `Sábado 12 de diciembre` (`Saturday, December 12`).
  static String conDiaSemana(String clave) {
    final p = clave.split('-');
    if (p.length != 3) return clave;
    final d = DateTime.utc(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
    if (IdiomaActual.ingles) return '${_daysEn[d.weekday - 1]}, ${_monthsEn[d.month - 1]} ${d.day}';
    final nombre = _dias[d.weekday - 1];
    return '${nombre[0].toUpperCase()}${nombre.substring(1)} '
        '${d.day} de ${_meses[d.month - 1]}';
  }
}
