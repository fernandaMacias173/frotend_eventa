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
}
