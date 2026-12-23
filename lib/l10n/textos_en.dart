// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'textos.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class TextosEn extends Textos {
  TextosEn([String locale = 'en']) : super(locale);

  @override
  String get aparienciaTitulo => 'Appearance';

  @override
  String get aparienciaModo => 'Mode';

  @override
  String get modoClaro => 'Light';

  @override
  String get modoOscuro => 'Dark';

  @override
  String get modoAutomatico => 'Automatic';

  @override
  String get aparienciaModoAyuda => 'Automatic follows your phone\'s settings.';

  @override
  String get aparienciaEstiloTitulo => 'Your scene style';

  @override
  String get aparienciaEstiloSinRubro =>
      'Shapes that move behind your Home screen.';

  @override
  String aparienciaEstiloSugerido(String rubro, String estilo) {
    return 'Suggested for \"$rubro\": $estilo.';
  }

  @override
  String aparienciaEstiloVista(String nombre, String descripcion) {
    return '$nombre: $descripcion';
  }

  @override
  String get aparienciaSegunRubro => 'Based on my business type';

  @override
  String get estiloDulce => 'Sweet';

  @override
  String get estiloDulceDescripcion =>
      'Sparkles and soft waves. Pastries and treats.';

  @override
  String get estiloRitmo => 'Rhythm';

  @override
  String get estiloRitmoDescripcion =>
      'Flashes and rhythmic waves. Sound, lights and photo.';

  @override
  String get estiloFloral => 'Floral';

  @override
  String get estiloFloralDescripcion =>
      'Petals and fine arches. Decoration and weddings.';

  @override
  String get estiloGeometrico => 'Geometric';

  @override
  String get estiloGeometricoDescripcion =>
      'Clean shapes. Furniture and tents.';

  @override
  String get estiloCalido => 'Warm';

  @override
  String get estiloCalidoDescripcion => 'Warm details. Catering and planning.';

  @override
  String get aparienciaTemporada => 'Seasonal theme';

  @override
  String get aparienciaTemporadaAyuda =>
      'Festive touches on your Home screen at Christmas, Valentine\'s Day and Mother\'s Day.';

  @override
  String aparienciaTemporadaSugerida(String temporada) {
    return 'Suggested now: $temporada.';
  }

  @override
  String get aparienciaSegunFecha => 'Based on the date';

  @override
  String get temporadaNavidad => 'Christmas and New Year';

  @override
  String get temporadaSanValentin => 'Valentine\'s Day';

  @override
  String get temporadaDiaMadre => 'Mother\'s Day';

  @override
  String get aparienciaAnimaciones => 'Background animations';

  @override
  String get aparienciaAnimacionesAyuda =>
      'If your phone has \"Remove animations\" turned on, the scene stays still anyway.';

  @override
  String get idiomaTitulo => 'Language';

  @override
  String get idiomaEspanol => 'Spanish (Español)';

  @override
  String get idiomaIngles => 'English';

  @override
  String get idiomaSistema => 'Same as phone';

  @override
  String get idiomaAyuda =>
      'Changes the app\'s text. Your business data (products, customers, categories) is not translated.';
}
