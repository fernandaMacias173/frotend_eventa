/// Utilidad de fechas por fechaClave (zona horaria de Ecuador).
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

  /// `AAAA-MM-DD` → `15 de marzo de 2027`.
  static String larga(String clave) {
    final p = clave.split('-');
    if (p.length != 3) return clave;
    final mes = int.tryParse(p[1]) ?? 0;
    if (mes < 1 || mes > 12) return clave;
    return '${int.parse(p[2])} de ${_meses[mes - 1]} de ${p[0]}';
  }
}
