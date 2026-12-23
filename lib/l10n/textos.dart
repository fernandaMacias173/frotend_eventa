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

  /// Pestaña y título de la sección de inicio.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get navInicio;

  /// No description provided for @navAgenda.
  ///
  /// In es, this message translates to:
  /// **'Agenda'**
  String get navAgenda;

  /// No description provided for @navCotizador.
  ///
  /// In es, this message translates to:
  /// **'Cotizador'**
  String get navCotizador;

  /// Etiqueta corta de la barra inferior.
  ///
  /// In es, this message translates to:
  /// **'Catálogo'**
  String get navCatalogo;

  /// Etiqueta corta de la barra inferior.
  ///
  /// In es, this message translates to:
  /// **'Clientes'**
  String get navClientes;

  /// No description provided for @tituloCatalogo.
  ///
  /// In es, this message translates to:
  /// **'Catálogo y Portafolio'**
  String get tituloCatalogo;

  /// No description provided for @tituloClientes.
  ///
  /// In es, this message translates to:
  /// **'Clientes y Finanzas'**
  String get tituloClientes;

  /// No description provided for @perfilNegocio.
  ///
  /// In es, this message translates to:
  /// **'Perfil del negocio'**
  String get perfilNegocio;

  /// No description provided for @menuSeguridad.
  ///
  /// In es, this message translates to:
  /// **'Seguridad'**
  String get menuSeguridad;

  /// No description provided for @menuSoporte.
  ///
  /// In es, this message translates to:
  /// **'Soporte'**
  String get menuSoporte;

  /// No description provided for @menuPrivacidad.
  ///
  /// In es, this message translates to:
  /// **'Privacidad y cuenta'**
  String get menuPrivacidad;

  /// No description provided for @menuAcercaDe.
  ///
  /// In es, this message translates to:
  /// **'Acerca de EventaFlex'**
  String get menuAcercaDe;

  /// No description provided for @menuCerrarSesion.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión'**
  String get menuCerrarSesion;

  /// No description provided for @menuGuia.
  ///
  /// In es, this message translates to:
  /// **'Cómo funciona esta sección'**
  String get menuGuia;

  /// No description provided for @menuPerfil.
  ///
  /// In es, this message translates to:
  /// **'Menú de perfil'**
  String get menuPerfil;

  /// No description provided for @menuTuCuenta.
  ///
  /// In es, this message translates to:
  /// **'Tu cuenta'**
  String get menuTuCuenta;

  /// No description provided for @volverA.
  ///
  /// In es, this message translates to:
  /// **'Volver a {seccion}'**
  String volverA(String seccion);

  /// No description provided for @guiaEntendido.
  ///
  /// In es, this message translates to:
  /// **'Entendido'**
  String get guiaEntendido;

  /// No description provided for @cambiarAModoClaro.
  ///
  /// In es, this message translates to:
  /// **'Cambiar a modo claro'**
  String get cambiarAModoClaro;

  /// No description provided for @cambiarAModoOscuro.
  ///
  /// In es, this message translates to:
  /// **'Cambiar a modo oscuro'**
  String get cambiarAModoOscuro;

  /// No description provided for @guiaInicio.
  ///
  /// In es, this message translates to:
  /// **'Aquí ves lo urgente del día: alertas, lo que te deben y cuánto vas ganando este mes. Toca una alerta para abrir el evento.'**
  String get guiaInicio;

  /// No description provided for @guiaAgenda.
  ///
  /// In es, this message translates to:
  /// **'Verde: hay espacio. Amarillo: casi lleno. Rojo: fecha bloqueada. Toca un día para ver sus eventos. Un Borrador no ocupa capacidad hasta que registras un anticipo.'**
  String get guiaAgenda;

  /// No description provided for @guiaCotizador.
  ///
  /// In es, this message translates to:
  /// **'Elige cliente y fecha y suma artículos: el total se calcula solo. Al guardar queda como Borrador; con el anticipo pasa a Reserva parcial y la fecha se bloquea.'**
  String get guiaCotizador;

  /// No description provided for @guiaCatalogo.
  ///
  /// In es, this message translates to:
  /// **'Crea tus artículos con su forma de cobro (unidad, hora, día o paquete). Desde aquí también generas el catálogo PDF para enviarlo por WhatsApp.'**
  String get guiaCatalogo;

  /// No description provided for @guiaClientes.
  ///
  /// In es, this message translates to:
  /// **'Tus clientes se clasifican solos en Nuevo, Recurrente o VIP según sus eventos. Abre uno para ver lo que te debe o cotizarle de nuevo.'**
  String get guiaClientes;

  /// No description provided for @guiaPerfil.
  ///
  /// In es, this message translates to:
  /// **'Datos del negocio, logo, cláusulas de garantía y límite de producción diaria. Lo que guardes aquí aparece en tus proformas y catálogos.'**
  String get guiaPerfil;

  /// El nombre es un dato del negocio y no se traduce.
  ///
  /// In es, this message translates to:
  /// **'Hola, {nombre}'**
  String saludoNegocio(String nombre);

  /// No description provided for @saludoNavidad.
  ///
  /// In es, this message translates to:
  /// **'Felices fiestas'**
  String get saludoNavidad;

  /// No description provided for @saludoSanValentin.
  ///
  /// In es, this message translates to:
  /// **'Feliz San Valentín'**
  String get saludoSanValentin;

  /// No description provided for @saludoDiaMadre.
  ///
  /// In es, this message translates to:
  /// **'Feliz Día de la Madre'**
  String get saludoDiaMadre;

  /// No description provided for @atajoCotizar.
  ///
  /// In es, this message translates to:
  /// **'Cotizar'**
  String get atajoCotizar;

  /// No description provided for @atajoCotizarDescripcion.
  ///
  /// In es, this message translates to:
  /// **'Nueva cotización'**
  String get atajoCotizarDescripcion;

  /// No description provided for @atajoArticulo.
  ///
  /// In es, this message translates to:
  /// **'Artículo'**
  String get atajoArticulo;

  /// No description provided for @atajoArticuloDescripcion.
  ///
  /// In es, this message translates to:
  /// **'Agregar artículo'**
  String get atajoArticuloDescripcion;

  /// No description provided for @atajoCliente.
  ///
  /// In es, this message translates to:
  /// **'Cliente'**
  String get atajoCliente;

  /// No description provided for @atajoClienteDescripcion.
  ///
  /// In es, this message translates to:
  /// **'Nuevo cliente'**
  String get atajoClienteDescripcion;

  /// No description provided for @atajoPerfil.
  ///
  /// In es, this message translates to:
  /// **'Perfil'**
  String get atajoPerfil;

  /// No description provided for @metricaPorCobrar.
  ///
  /// In es, this message translates to:
  /// **'Por cobrar (reservas)'**
  String get metricaPorCobrar;

  /// No description provided for @metricaPorCobrarVacia.
  ///
  /// In es, this message translates to:
  /// **'No tienes saldos por cobrar en tus reservas.'**
  String get metricaPorCobrarVacia;

  /// No description provided for @metricaPendientes.
  ///
  /// In es, this message translates to:
  /// **'Cotizaciones pendientes'**
  String get metricaPendientes;

  /// No description provided for @metricaPendientesVacia.
  ///
  /// In es, this message translates to:
  /// **'No tienes cotizaciones pendientes. Crea una en el Cotizador.'**
  String get metricaPendientesVacia;

  /// No description provided for @metricaClientes.
  ///
  /// In es, this message translates to:
  /// **'Clientes · VIP'**
  String get metricaClientes;

  /// No description provided for @metricaClientesVacia.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes clientes. Se agregan al cotizar o desde Clientes y Finanzas.'**
  String get metricaClientesVacia;

  /// No description provided for @proximosEventos.
  ///
  /// In es, this message translates to:
  /// **'Próximos eventos agendados ({cantidad})'**
  String proximosEventos(String cantidad);

  /// No description provided for @proximosVacio.
  ///
  /// In es, this message translates to:
  /// **'Sin eventos reservados por ahora. Registra un abono en la Agenda para reservar una fecha.'**
  String get proximosVacio;

  /// No description provided for @proximoDetalle.
  ///
  /// In es, this message translates to:
  /// **'{fecha} · Saldo {saldo}'**
  String proximoDetalle(String fecha, String saldo);

  /// No description provided for @gananciaNetaReal.
  ///
  /// In es, this message translates to:
  /// **'Ganancia Neta Real'**
  String get gananciaNetaReal;

  /// No description provided for @errorLeerGastos.
  ///
  /// In es, this message translates to:
  /// **'No pudimos leer los gastos: {error}'**
  String errorLeerGastos(String error);

  /// No description provided for @finanzasCobrado.
  ///
  /// In es, this message translates to:
  /// **'Cobrado'**
  String get finanzasCobrado;

  /// No description provided for @finanzasGastos.
  ///
  /// In es, this message translates to:
  /// **'Gastos'**
  String get finanzasGastos;

  /// No description provided for @alertasTitulo.
  ///
  /// In es, this message translates to:
  /// **'Alertas'**
  String get alertasTitulo;

  /// No description provided for @alertasVacio.
  ///
  /// In es, this message translates to:
  /// **'Todo en orden'**
  String get alertasVacio;

  /// No description provided for @alertasVacioDetalle.
  ///
  /// In es, this message translates to:
  /// **'No hay eventos ni cobros urgentes en los próximos días.'**
  String get alertasVacioDetalle;

  /// No description provided for @alertaConflictoStock.
  ///
  /// In es, this message translates to:
  /// **'Conflicto de stock el {fecha}'**
  String alertaConflictoStock(String fecha);

  /// No description provided for @alertaConflictoStockDetalle.
  ///
  /// In es, this message translates to:
  /// **'{articulo}: reservaste {usado} y solo tienes {total}.'**
  String alertaConflictoStockDetalle(
    String articulo,
    String usado,
    String total,
  );

  /// No description provided for @alertaUnArticulo.
  ///
  /// In es, this message translates to:
  /// **'Un artículo'**
  String get alertaUnArticulo;

  /// No description provided for @alertaConflictoProduccion.
  ///
  /// In es, this message translates to:
  /// **'Conflicto de producción el {fecha}'**
  String alertaConflictoProduccion(String fecha);

  /// No description provided for @alertaConflictoProduccionDetalle.
  ///
  /// In es, this message translates to:
  /// **'Hay {pedidos} pedidos y tu límite es {limite} por día.'**
  String alertaConflictoProduccionDetalle(String pedidos, String limite);

  /// No description provided for @alertaParaHoy.
  ///
  /// In es, this message translates to:
  /// **'Para hoy'**
  String get alertaParaHoy;

  /// No description provided for @alertaVencidoDesde.
  ///
  /// In es, this message translates to:
  /// **'Vencido desde el {fecha}'**
  String alertaVencidoDesde(String fecha);

  /// No description provided for @alertaCobrarSaldo.
  ///
  /// In es, this message translates to:
  /// **'Cobrar saldo de {cliente}: {monto}'**
  String alertaCobrarSaldo(String cliente, String monto);

  /// cuando va en minúscula: hoy, mañana, en 3 días.
  ///
  /// In es, this message translates to:
  /// **'Evento {cuando} ({fecha}).'**
  String alertaCobrarSaldoDetalle(String cuando, String fecha);

  /// No description provided for @alertaEventoProximo.
  ///
  /// In es, this message translates to:
  /// **'{cuando}: evento de {cliente}'**
  String alertaEventoProximo(String cuando, String cliente);

  /// No description provided for @cuandoHoy.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get cuandoHoy;

  /// No description provided for @cuandoManana.
  ///
  /// In es, this message translates to:
  /// **'Mañana'**
  String get cuandoManana;

  /// No description provided for @cuandoEnDias.
  ///
  /// In es, this message translates to:
  /// **'En {dias} días'**
  String cuandoEnDias(String dias);

  /// No description provided for @recordarSaldoWhatsapp.
  ///
  /// In es, this message translates to:
  /// **'Recordar el saldo por WhatsApp'**
  String get recordarSaldoWhatsapp;

  /// No description provided for @notificacionesActivadas.
  ///
  /// In es, this message translates to:
  /// **'Notificaciones activadas.'**
  String get notificacionesActivadas;

  /// No description provided for @notificacionesLuego.
  ///
  /// In es, this message translates to:
  /// **'Puedes activarlas luego en los ajustes del teléfono.'**
  String get notificacionesLuego;

  /// No description provided for @notificacionesActivar.
  ///
  /// In es, this message translates to:
  /// **'Activa las notificaciones'**
  String get notificacionesActivar;

  /// No description provided for @notificacionesActivarDetalle.
  ///
  /// In es, this message translates to:
  /// **'Para avisarte de eventos, cobros y recordatorios aunque la app esté cerrada.'**
  String get notificacionesActivarDetalle;

  /// No description provided for @botonActivar.
  ///
  /// In es, this message translates to:
  /// **'Activar'**
  String get botonActivar;

  /// No description provided for @botonNuevo.
  ///
  /// In es, this message translates to:
  /// **'Nuevo'**
  String get botonNuevo;

  /// No description provided for @botonReintentar.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get botonReintentar;

  /// No description provided for @noSePudoActualizar.
  ///
  /// In es, this message translates to:
  /// **'No se pudo actualizar. {error}'**
  String noSePudoActualizar(String error);

  /// No description provided for @noSePudoEliminar.
  ///
  /// In es, this message translates to:
  /// **'No se pudo eliminar. {error}'**
  String noSePudoEliminar(String error);

  /// No description provided for @recordatoriosTitulo.
  ///
  /// In es, this message translates to:
  /// **'Recordatorios'**
  String get recordatoriosTitulo;

  /// No description provided for @recordatoriosVacio.
  ///
  /// In es, this message translates to:
  /// **'Sin recordatorios pendientes.'**
  String get recordatoriosVacio;

  /// No description provided for @recordatorioVencido.
  ///
  /// In es, this message translates to:
  /// **'vencido'**
  String get recordatorioVencido;

  /// No description provided for @recordatorioEliminar.
  ///
  /// In es, this message translates to:
  /// **'Eliminar recordatorio'**
  String get recordatorioEliminar;

  /// No description provided for @recordatorioEliminado.
  ///
  /// In es, this message translates to:
  /// **'Recordatorio eliminado.'**
  String get recordatorioEliminado;

  /// No description provided for @recordatorioGuardado.
  ///
  /// In es, this message translates to:
  /// **'Recordatorio guardado.'**
  String get recordatorioGuardado;

  /// No description provided for @recordatorioNoGuardado.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar el recordatorio. {error}'**
  String recordatorioNoGuardado(String error);

  /// No description provided for @recordatorioNuevo.
  ///
  /// In es, this message translates to:
  /// **'Nuevo recordatorio'**
  String get recordatorioNuevo;

  /// No description provided for @recordatorioAyuda.
  ///
  /// In es, this message translates to:
  /// **'Te avisaremos con una notificación en el teléfono, aunque no tengas internet.'**
  String get recordatorioAyuda;

  /// No description provided for @recordatorioQue.
  ///
  /// In es, this message translates to:
  /// **'¿Qué tienes que recordar?'**
  String get recordatorioQue;

  /// No description provided for @recordatorioDia.
  ///
  /// In es, this message translates to:
  /// **'Día'**
  String get recordatorioDia;

  /// No description provided for @recordatorioHora.
  ///
  /// In es, this message translates to:
  /// **'Hora'**
  String get recordatorioHora;

  /// No description provided for @recordatorioEvento.
  ///
  /// In es, this message translates to:
  /// **'Evento (opcional)'**
  String get recordatorioEvento;

  /// No description provided for @recordatorioSinEvento.
  ///
  /// In es, this message translates to:
  /// **'Sin evento'**
  String get recordatorioSinEvento;

  /// No description provided for @recordatorioGuardar.
  ///
  /// In es, this message translates to:
  /// **'Guardar recordatorio'**
  String get recordatorioGuardar;

  /// Atajo: el texto elegido se guarda como título del recordatorio.
  ///
  /// In es, this message translates to:
  /// **'Comprar insumos'**
  String get recordatorioSugerencia1;

  /// No description provided for @recordatorioSugerencia2.
  ///
  /// In es, this message translates to:
  /// **'Confirmar diseño del pastel'**
  String get recordatorioSugerencia2;

  /// No description provided for @recordatorioSugerencia3.
  ///
  /// In es, this message translates to:
  /// **'Cobrar saldo pendiente del 50%'**
  String get recordatorioSugerencia3;

  /// No description provided for @recordatorioVacio.
  ///
  /// In es, this message translates to:
  /// **'Escribe qué tienes que recordar.'**
  String get recordatorioVacio;

  /// No description provided for @recordatorioMaximo.
  ///
  /// In es, this message translates to:
  /// **'Máximo {maximo} caracteres.'**
  String recordatorioMaximo(String maximo);

  /// No description provided for @entregasTitulo.
  ///
  /// In es, this message translates to:
  /// **'Hoy y mañana: entregas y retiros'**
  String get entregasTitulo;

  /// No description provided for @entregasVacio.
  ///
  /// In es, this message translates to:
  /// **'Nada que entregar ni recoger'**
  String get entregasVacio;

  /// No description provided for @entregasVacioDetalle.
  ///
  /// In es, this message translates to:
  /// **'Aquí verás los eventos reservados de hoy y mañana, y los alquileres por días que toca recoger.'**
  String get entregasVacioDetalle;

  /// No description provided for @movimientoEntrega.
  ///
  /// In es, this message translates to:
  /// **'Entrega · {cliente}'**
  String movimientoEntrega(String cliente);

  /// No description provided for @movimientoRetiro.
  ///
  /// In es, this message translates to:
  /// **'Retiro · {cliente}'**
  String movimientoRetiro(String cliente);

  /// No description provided for @checklistProgreso.
  ///
  /// In es, this message translates to:
  /// **'Checklist {hechas}/{total}'**
  String checklistProgreso(String hechas, String total);

  /// No description provided for @sinChecklist.
  ///
  /// In es, this message translates to:
  /// **'Sin checklist'**
  String get sinChecklist;

  /// No description provided for @cierreRecogido.
  ///
  /// In es, this message translates to:
  /// **'Recogido'**
  String get cierreRecogido;

  /// No description provided for @cierreCerrado.
  ///
  /// In es, this message translates to:
  /// **'Cerrado'**
  String get cierreCerrado;

  /// No description provided for @cierreMarcarRecogido.
  ///
  /// In es, this message translates to:
  /// **'Marcar recogido'**
  String get cierreMarcarRecogido;

  /// No description provided for @cierreMarcarCerrado.
  ///
  /// In es, this message translates to:
  /// **'Marcar cerrado'**
  String get cierreMarcarCerrado;

  /// No description provided for @cierreDeshacer.
  ///
  /// In es, this message translates to:
  /// **'{estado} · Deshacer'**
  String cierreDeshacer(String estado);

  /// No description provided for @avisarWhatsapp.
  ///
  /// In es, this message translates to:
  /// **'Avisar por WhatsApp'**
  String get avisarWhatsapp;

  /// No description provided for @conexionSinRed.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión. Tus cambios se guardan en el teléfono y se enviarán al volver la red.'**
  String get conexionSinRed;

  /// No description provided for @conexionSincronizando.
  ///
  /// In es, this message translates to:
  /// **'Conexión restablecida. Sincronizando tus cambios…'**
  String get conexionSincronizando;

  /// No description provided for @conexionSincronizado.
  ///
  /// In es, this message translates to:
  /// **'Todo sincronizado.'**
  String get conexionSincronizado;

  /// No description provided for @conexionPendiente.
  ///
  /// In es, this message translates to:
  /// **'Algunos cambios siguen pendientes; se enviarán automáticamente.'**
  String get conexionPendiente;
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
