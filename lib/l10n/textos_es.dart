// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'textos.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class TextosEs extends Textos {
  TextosEs([String locale = 'es']) : super(locale);

  @override
  String get aparienciaTitulo => 'Apariencia';

  @override
  String get aparienciaModo => 'Modo';

  @override
  String get modoClaro => 'Claro';

  @override
  String get modoOscuro => 'Oscuro';

  @override
  String get modoAutomatico => 'Automático';

  @override
  String get aparienciaModoAyuda =>
      'Automático sigue la configuración de tu teléfono.';

  @override
  String get aparienciaEstiloTitulo => 'Estilo de tu escena';

  @override
  String get aparienciaEstiloSinRubro =>
      'Figuras que se mueven detrás de tu pantalla de Inicio.';

  @override
  String aparienciaEstiloSugerido(String rubro, String estilo) {
    return 'Sugerido para \"$rubro\": $estilo.';
  }

  @override
  String aparienciaEstiloVista(String nombre, String descripcion) {
    return '$nombre: $descripcion';
  }

  @override
  String get aparienciaSegunRubro => 'Según mi rubro';

  @override
  String get estiloDulce => 'Dulce';

  @override
  String get estiloDulceDescripcion =>
      'Chispas y ondas suaves. Repostería y bocaditos.';

  @override
  String get estiloRitmo => 'Ritmo';

  @override
  String get estiloRitmoDescripcion =>
      'Destellos y ondas rítmicas. Sonido, luces y foto.';

  @override
  String get estiloFloral => 'Floral';

  @override
  String get estiloFloralDescripcion =>
      'Pétalos y arcos finos. Decoración y bodas.';

  @override
  String get estiloGeometrico => 'Geométrico';

  @override
  String get estiloGeometricoDescripcion =>
      'Formas limpias. Mobiliario y carpas.';

  @override
  String get estiloCalido => 'Cálido';

  @override
  String get estiloCalidoDescripcion =>
      'Detalles cálidos. Catering y planificación.';

  @override
  String get aparienciaTemporada => 'Tema de temporada';

  @override
  String get aparienciaTemporadaAyuda =>
      'Detalles festivos en tu pantalla de Inicio en Navidad, San Valentín y Día de la Madre.';

  @override
  String aparienciaTemporadaSugerida(String temporada) {
    return 'Sugerido ahora: $temporada.';
  }

  @override
  String get aparienciaSegunFecha => 'Según la fecha';

  @override
  String get temporadaNavidad => 'Navidad y fin de año';

  @override
  String get temporadaSanValentin => 'San Valentín';

  @override
  String get temporadaDiaMadre => 'Día de la Madre';

  @override
  String get aparienciaAnimaciones => 'Animaciones del fondo';

  @override
  String get aparienciaAnimacionesAyuda =>
      'Si tu teléfono tiene activado \"Quitar animaciones\", la escena se queda quieta igual.';

  @override
  String get idiomaTitulo => 'Idioma';

  @override
  String get idiomaEspanol => 'Español';

  @override
  String get idiomaIngles => 'Inglés (English)';

  @override
  String get idiomaSistema => 'Igual que el teléfono';

  @override
  String get idiomaAyuda =>
      'Cambia los textos de la app. Los datos de tu negocio (productos, clientes, categorías) no se traducen.';
}
