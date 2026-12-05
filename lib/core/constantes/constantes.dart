/// Constantes generales de la app.
class ConstantesApp {
  ConstantesApp._();

  /// Zona horaria de Ecuador (UTC-5).
  static const String zonaHoraria = 'America/Guayaquil';

  /// Formato de fechaClave (AAAA-MM-DD).
  static const String formatoFechaClave = 'yyyy-MM-dd';

  /// Nombre de la aplicacion.
  static const String nombreApp = 'EventaFlex';
}

/// Autoría y propiedad intelectual (Perfil > Acerca de EventaFlex, v2.16).
/// Un solo lugar para editar estos datos.
class InfoApp {
  InfoApp._();

  /// Versión que se muestra al dueño (pubspec: 1.0.0).
  static const String version = 'v1.0';
  static const String autora = 'Fernanda Macias';
  static const int anio = 2026;
  static const String derechos = '© $anio EventaFlex. Todos los derechos reservados.';

  /// Pie discreto de la pantalla de inicio de sesión.
  static const String pieAcceso = 'EventaFlex © $anio';
}
