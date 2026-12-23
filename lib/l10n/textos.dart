import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'textos_en.dart';
import 'textos_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of Textos
/// returned by `Textos.of(context)`.
///
/// Applications need to include `Textos.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/textos.dart';
///
/// return MaterialApp(
///   localizationsDelegates: Textos.localizationsDelegates,
///   supportedLocales: Textos.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the Textos.supportedLocales
/// property.
abstract class Textos {
  Textos(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static Textos of(BuildContext context) {
    return Localizations.of<Textos>(context, Textos)!;
  }

  static const LocalizationsDelegate<Textos> delegate = _TextosDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @aparienciaTitulo.
  ///
  /// In es, this message translates to:
  /// **'Apariencia'**
  String get aparienciaTitulo;

  /// No description provided for @aparienciaModo.
  ///
  /// In es, this message translates to:
  /// **'Modo'**
  String get aparienciaModo;

  /// No description provided for @modoClaro.
  ///
  /// In es, this message translates to:
  /// **'Claro'**
  String get modoClaro;

  /// No description provided for @modoOscuro.
  ///
  /// In es, this message translates to:
  /// **'Oscuro'**
  String get modoOscuro;

  /// No description provided for @modoAutomatico.
  ///
  /// In es, this message translates to:
  /// **'Automático'**
  String get modoAutomatico;

  /// No description provided for @aparienciaModoAyuda.
  ///
  /// In es, this message translates to:
  /// **'Automático sigue la configuración de tu teléfono.'**
  String get aparienciaModoAyuda;

  /// No description provided for @aparienciaEstiloTitulo.
  ///
  /// In es, this message translates to:
  /// **'Estilo de tu escena'**
  String get aparienciaEstiloTitulo;

  /// No description provided for @aparienciaEstiloSinRubro.
  ///
  /// In es, this message translates to:
  /// **'Figuras que se mueven detrás de tu pantalla de Inicio.'**
  String get aparienciaEstiloSinRubro;

  /// El rubro es un dato del negocio y no se traduce.
  ///
  /// In es, this message translates to:
  /// **'Sugerido para \"{rubro}\": {estilo}.'**
  String aparienciaEstiloSugerido(String rubro, String estilo);

  /// No description provided for @aparienciaEstiloVista.
  ///
  /// In es, this message translates to:
  /// **'{nombre}: {descripcion}'**
  String aparienciaEstiloVista(String nombre, String descripcion);

  /// No description provided for @aparienciaSegunRubro.
  ///
  /// In es, this message translates to:
  /// **'Según mi rubro'**
  String get aparienciaSegunRubro;

  /// No description provided for @estiloDulce.
  ///
  /// In es, this message translates to:
  /// **'Dulce'**
  String get estiloDulce;

  /// No description provided for @estiloDulceDescripcion.
  ///
  /// In es, this message translates to:
  /// **'Chispas y ondas suaves. Repostería y bocaditos.'**
  String get estiloDulceDescripcion;

  /// No description provided for @estiloRitmo.
  ///
  /// In es, this message translates to:
  /// **'Ritmo'**
  String get estiloRitmo;

  /// No description provided for @estiloRitmoDescripcion.
  ///
  /// In es, this message translates to:
  /// **'Destellos y ondas rítmicas. Sonido, luces y foto.'**
  String get estiloRitmoDescripcion;

  /// No description provided for @estiloFloral.
  ///
  /// In es, this message translates to:
  /// **'Floral'**
  String get estiloFloral;

  /// No description provided for @estiloFloralDescripcion.
  ///
  /// In es, this message translates to:
  /// **'Pétalos y arcos finos. Decoración y bodas.'**
  String get estiloFloralDescripcion;

  /// No description provided for @estiloGeometrico.
  ///
  /// In es, this message translates to:
  /// **'Geométrico'**
  String get estiloGeometrico;

  /// No description provided for @estiloGeometricoDescripcion.
  ///
  /// In es, this message translates to:
  /// **'Formas limpias. Mobiliario y carpas.'**
  String get estiloGeometricoDescripcion;

  /// No description provided for @estiloCalido.
  ///
  /// In es, this message translates to:
  /// **'Cálido'**
  String get estiloCalido;

  /// No description provided for @estiloCalidoDescripcion.
  ///
  /// In es, this message translates to:
  /// **'Detalles cálidos. Catering y planificación.'**
  String get estiloCalidoDescripcion;

  /// No description provided for @aparienciaTemporada.
  ///
  /// In es, this message translates to:
  /// **'Tema de temporada'**
  String get aparienciaTemporada;

  /// No description provided for @aparienciaTemporadaAyuda.
  ///
  /// In es, this message translates to:
  /// **'Detalles festivos en tu pantalla de Inicio en Navidad, San Valentín y Día de la Madre.'**
  String get aparienciaTemporadaAyuda;

  /// No description provided for @aparienciaTemporadaSugerida.
  ///
  /// In es, this message translates to:
  /// **'Sugerido ahora: {temporada}.'**
  String aparienciaTemporadaSugerida(String temporada);

  /// No description provided for @aparienciaSegunFecha.
  ///
  /// In es, this message translates to:
  /// **'Según la fecha'**
  String get aparienciaSegunFecha;

  /// No description provided for @temporadaNavidad.
  ///
  /// In es, this message translates to:
  /// **'Navidad y fin de año'**
  String get temporadaNavidad;

  /// No description provided for @temporadaSanValentin.
  ///
  /// In es, this message translates to:
  /// **'San Valentín'**
  String get temporadaSanValentin;

  /// No description provided for @temporadaDiaMadre.
  ///
  /// In es, this message translates to:
  /// **'Día de la Madre'**
  String get temporadaDiaMadre;

  /// No description provided for @aparienciaAnimaciones.
  ///
  /// In es, this message translates to:
  /// **'Animaciones del fondo'**
  String get aparienciaAnimaciones;

  /// No description provided for @aparienciaAnimacionesAyuda.
  ///
  /// In es, this message translates to:
  /// **'Si tu teléfono tiene activado \"Quitar animaciones\", la escena se queda quieta igual.'**
  String get aparienciaAnimacionesAyuda;

  /// No description provided for @idiomaTitulo.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get idiomaTitulo;

  /// No description provided for @idiomaEspanol.
  ///
  /// In es, this message translates to:
  /// **'Español'**
  String get idiomaEspanol;

  /// No description provided for @idiomaIngles.
  ///
  /// In es, this message translates to:
  /// **'Inglés (English)'**
  String get idiomaIngles;

  /// No description provided for @idiomaSistema.
  ///
  /// In es, this message translates to:
  /// **'Igual que el teléfono'**
  String get idiomaSistema;

  /// No description provided for @idiomaAyuda.
  ///
  /// In es, this message translates to:
  /// **'Cambia los textos de la app. Los datos de tu negocio (productos, clientes, categorías) no se traducen.'**
  String get idiomaAyuda;
}

class _TextosDelegate extends LocalizationsDelegate<Textos> {
  const _TextosDelegate();

  @override
  Future<Textos> load(Locale locale) {
    return SynchronousFuture<Textos>(lookupTextos(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_TextosDelegate old) => false;
}

Textos lookupTextos(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return TextosEn();
    case 'es':
      return TextosEs();
  }

  throw FlutterError(
    'Textos.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
