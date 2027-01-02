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

  /// No description provided for @seguimientoPendientesAyuda.
  ///
  /// In es, this message translates to:
  /// **'Borradores y enviadas de todas las fechas, también de meses anteriores. Toca una para abrirla en el Cotizador.'**
  String get seguimientoPendientesAyuda;

  /// No description provided for @seguimientoPorCobrarAyuda.
  ///
  /// In es, this message translates to:
  /// **'Saldos de tus reservas parciales por cliente. Toca el cliente para ver su ficha o un evento para abrir su cotización.'**
  String get seguimientoPorCobrarAyuda;

  /// No description provided for @seguimientoFechaPasada.
  ///
  /// In es, this message translates to:
  /// **'La fecha ya pasó'**
  String get seguimientoFechaPasada;

  /// No description provided for @seguimientoSinCliente.
  ///
  /// In es, this message translates to:
  /// **'Sin cliente'**
  String get seguimientoSinCliente;

  /// No description provided for @seguimientoDetalle.
  ///
  /// In es, this message translates to:
  /// **'{fecha} · Total {total}'**
  String seguimientoDetalle(String fecha, String total);

  /// No description provided for @seguimientoSaldoEvento.
  ///
  /// In es, this message translates to:
  /// **'{fecha} · Saldo {saldo} de {total}'**
  String seguimientoSaldoEvento(String fecha, String saldo, String total);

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

  /// No description provided for @perfilSubtitulo.
  ///
  /// In es, this message translates to:
  /// **'Actualiza tus datos y las condiciones de tus servicios.'**
  String get perfilSubtitulo;

  /// No description provided for @perfilNoEncontrado.
  ///
  /// In es, this message translates to:
  /// **'No encontramos el perfil de tu negocio. No se creará uno automáticamente.'**
  String get perfilNoEncontrado;

  /// No description provided for @perfilSuspendido.
  ///
  /// In es, this message translates to:
  /// **'Tu negocio está suspendido. No puedes editar el perfil.'**
  String get perfilSuspendido;

  /// No description provided for @perfilNombre.
  ///
  /// In es, this message translates to:
  /// **'Nombre del negocio'**
  String get perfilNombre;

  /// No description provided for @perfilTelefono.
  ///
  /// In es, this message translates to:
  /// **'Teléfono del negocio'**
  String get perfilTelefono;

  /// No description provided for @perfilLimiteAyuda.
  ///
  /// In es, this message translates to:
  /// **'{ayuda} 0 si no aplica un límite.'**
  String perfilLimiteAyuda(String ayuda);

  /// No description provided for @perfilClausulas.
  ///
  /// In es, this message translates to:
  /// **'Cláusulas de garantía'**
  String get perfilClausulas;

  /// No description provided for @perfilSinClausulas.
  ///
  /// In es, this message translates to:
  /// **'Aún no has añadido cláusulas.'**
  String get perfilSinClausulas;

  /// No description provided for @perfilClausula.
  ///
  /// In es, this message translates to:
  /// **'Cláusula {numero}'**
  String perfilClausula(String numero);

  /// No description provided for @perfilQuitarClausula.
  ///
  /// In es, this message translates to:
  /// **'Quitar cláusula {numero}'**
  String perfilQuitarClausula(String numero);

  /// No description provided for @perfilAnadirClausula.
  ///
  /// In es, this message translates to:
  /// **'Añadir cláusula'**
  String get perfilAnadirClausula;

  /// No description provided for @perfilGuardando.
  ///
  /// In es, this message translates to:
  /// **'Guardando…'**
  String get perfilGuardando;

  /// No description provided for @perfilGuardar.
  ///
  /// In es, this message translates to:
  /// **'Guardar cambios'**
  String get perfilGuardar;

  /// No description provided for @perfilGuardado.
  ///
  /// In es, this message translates to:
  /// **'Perfil guardado.'**
  String get perfilGuardado;

  /// No description provided for @perfilCategoriasAplicadas.
  ///
  /// In es, this message translates to:
  /// **'Categorías del rubro aplicadas. Revísalas y toca Guardar.'**
  String get perfilCategoriasAplicadas;

  /// No description provided for @perfilCompletaCampo.
  ///
  /// In es, this message translates to:
  /// **'Completa este campo.'**
  String get perfilCompletaCampo;

  /// No description provided for @perfilLimiteInvalido.
  ///
  /// In es, this message translates to:
  /// **'Escribe un número entero mayor o igual a 0.'**
  String get perfilLimiteInvalido;

  /// No description provided for @logoTitulo.
  ///
  /// In es, this message translates to:
  /// **'Logo de tu negocio'**
  String get logoTitulo;

  /// No description provided for @logoAyuda.
  ///
  /// In es, this message translates to:
  /// **'Aparecerá en tu perfil, tu catálogo y tus proformas. PNG, JPG o WEBP de hasta 500 KB.'**
  String get logoAyuda;

  /// No description provided for @logoDelNegocio.
  ///
  /// In es, this message translates to:
  /// **'Logo del negocio'**
  String get logoDelNegocio;

  /// No description provided for @logoNoSeMuestra.
  ///
  /// In es, this message translates to:
  /// **'No se pudo mostrar el logo.'**
  String get logoNoSeMuestra;

  /// No description provided for @logoSinLogo.
  ///
  /// In es, this message translates to:
  /// **'Sin logo comercial.'**
  String get logoSinLogo;

  /// No description provided for @logoSubiendo.
  ///
  /// In es, this message translates to:
  /// **'Subiendo logo…'**
  String get logoSubiendo;

  /// No description provided for @logoCambiar.
  ///
  /// In es, this message translates to:
  /// **'Cambiar logo'**
  String get logoCambiar;

  /// No description provided for @logoElegir.
  ///
  /// In es, this message translates to:
  /// **'Elegir logo'**
  String get logoElegir;

  /// No description provided for @logoActualizado.
  ///
  /// In es, this message translates to:
  /// **'Logo actualizado.'**
  String get logoActualizado;

  /// No description provided for @logoNoActualizado.
  ///
  /// In es, this message translates to:
  /// **'No se pudo actualizar el logo.'**
  String get logoNoActualizado;

  /// No description provided for @logoSinGaleria.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir la galería.'**
  String get logoSinGaleria;

  /// No description provided for @rubroTitulo.
  ///
  /// In es, this message translates to:
  /// **'Rubro del negocio'**
  String get rubroTitulo;

  /// No description provided for @rubroElige.
  ///
  /// In es, this message translates to:
  /// **'Elige el rubro de tu negocio.'**
  String get rubroElige;

  /// No description provided for @rubroEscribe.
  ///
  /// In es, this message translates to:
  /// **'Escribe tu rubro'**
  String get rubroEscribe;

  /// No description provided for @rubroEligeOEscribe.
  ///
  /// In es, this message translates to:
  /// **'Elige o escribe el rubro de tu negocio.'**
  String get rubroEligeOEscribe;

  /// Solo cambia lo que se muestra: se guarda el nombre en español.
  ///
  /// In es, this message translates to:
  /// **'Eventos y Alquiler de Mobiliario'**
  String get rubroMobiliario;

  /// No description provided for @rubroReposteria.
  ///
  /// In es, this message translates to:
  /// **'Repostería y Postres'**
  String get rubroReposteria;

  /// No description provided for @rubroCatering.
  ///
  /// In es, this message translates to:
  /// **'Catering y Banquetes'**
  String get rubroCatering;

  /// No description provided for @rubroDecoracion.
  ///
  /// In es, this message translates to:
  /// **'Decoración'**
  String get rubroDecoracion;

  /// No description provided for @rubroOtro.
  ///
  /// In es, this message translates to:
  /// **'Otro personalizado'**
  String get rubroOtro;

  /// No description provided for @maximoCaracteres.
  ///
  /// In es, this message translates to:
  /// **'Usa como máximo {maximo} caracteres.'**
  String maximoCaracteres(String maximo);

  /// No description provided for @categoriasTitulo.
  ///
  /// In es, this message translates to:
  /// **'Categorías de tu negocio'**
  String get categoriasTitulo;

  /// No description provided for @categoriasAyuda.
  ///
  /// In es, this message translates to:
  /// **'Organizan tu catálogo y tu cotizador. Puedes crear las que necesites.'**
  String get categoriasAyuda;

  /// No description provided for @categoriasVacio.
  ///
  /// In es, this message translates to:
  /// **'Aún no has añadido categorías.'**
  String get categoriasVacio;

  /// No description provided for @categoriaQuitar.
  ///
  /// In es, this message translates to:
  /// **'Quitar {categoria}'**
  String categoriaQuitar(String categoria);

  /// No description provided for @categoriaNueva.
  ///
  /// In es, this message translates to:
  /// **'Nueva categoría'**
  String get categoriaNueva;

  /// No description provided for @categoriaAnadir.
  ///
  /// In es, this message translates to:
  /// **'Añadir categoría'**
  String get categoriaAnadir;

  /// No description provided for @categoriasSugeridas.
  ///
  /// In es, this message translates to:
  /// **'Añadir categorías sugeridas del rubro'**
  String get categoriasSugeridas;

  /// No description provided for @categoriaEscribe.
  ///
  /// In es, this message translates to:
  /// **'Escribe el nombre de la categoría.'**
  String get categoriaEscribe;

  /// No description provided for @categoriaMaximo.
  ///
  /// In es, this message translates to:
  /// **'Puedes tener hasta {maximo} categorías.'**
  String categoriaMaximo(String maximo);

  /// No description provided for @categoriaRepetida.
  ///
  /// In es, this message translates to:
  /// **'Esa categoría ya existe.'**
  String get categoriaRepetida;

  /// No description provided for @limiteMontajes.
  ///
  /// In es, this message translates to:
  /// **'Máximo de montajes por día'**
  String get limiteMontajes;

  /// No description provided for @limiteMontajesMobiliario.
  ///
  /// In es, this message translates to:
  /// **'Eventos que tu equipo puede montar y entregar el mismo día.'**
  String get limiteMontajesMobiliario;

  /// No description provided for @limiteMontajesDecoracion.
  ///
  /// In es, this message translates to:
  /// **'Decoraciones que puedes montar en sitio el mismo día.'**
  String get limiteMontajesDecoracion;

  /// No description provided for @limitePedidos.
  ///
  /// In es, this message translates to:
  /// **'Máximo de pedidos por día'**
  String get limitePedidos;

  /// No description provided for @limitePedidosAyuda.
  ///
  /// In es, this message translates to:
  /// **'Pedidos (tortas, postres, mesas dulces) que tu cocina puede preparar el mismo día.'**
  String get limitePedidosAyuda;

  /// No description provided for @limiteBanquetes.
  ///
  /// In es, this message translates to:
  /// **'Máximo de banquetes por día'**
  String get limiteBanquetes;

  /// No description provided for @limiteBanquetesAyuda.
  ///
  /// In es, this message translates to:
  /// **'Eventos que tu cocina y tu personal pueden atender el mismo día.'**
  String get limiteBanquetesAyuda;

  /// No description provided for @limiteServicios.
  ///
  /// In es, this message translates to:
  /// **'Máximo de pedidos o servicios por día'**
  String get limiteServicios;

  /// No description provided for @limiteServiciosAyuda.
  ///
  /// In es, this message translates to:
  /// **'Trabajos que puedes atender el mismo día.'**
  String get limiteServiciosAyuda;

  /// No description provided for @seguridadGuardada.
  ///
  /// In es, this message translates to:
  /// **'Preferencia de seguridad guardada.'**
  String get seguridadGuardada;

  /// No description provided for @seguridadSinSesion.
  ///
  /// In es, this message translates to:
  /// **'Inicia sesión para configurar la seguridad.'**
  String get seguridadSinSesion;

  /// No description provided for @seguridadTitulo.
  ///
  /// In es, this message translates to:
  /// **'Bloqueo con huella o PIN'**
  String get seguridadTitulo;

  /// No description provided for @seguridadAyuda.
  ///
  /// In es, this message translates to:
  /// **'Usa la huella, el rostro o el PIN/patrón que ya tiene tu teléfono. EventaFlex no guarda ni ve tu huella ni tu PIN.'**
  String get seguridadAyuda;

  /// No description provided for @seguridadNoDisponible.
  ///
  /// In es, this message translates to:
  /// **'Este teléfono no tiene huella ni PIN configurado. Actívalo en los ajustes del teléfono para usar el bloqueo.'**
  String get seguridadNoDisponible;

  /// No description provided for @seguridadBloquearApp.
  ///
  /// In es, this message translates to:
  /// **'Bloquear al abrir la app'**
  String get seguridadBloquearApp;

  /// No description provided for @seguridadBloquearAppAyuda.
  ///
  /// In es, this message translates to:
  /// **'Pide tu huella o PIN al entrar y tras 2 minutos fuera de la app.'**
  String get seguridadBloquearAppAyuda;

  /// No description provided for @seguridadFinanzas.
  ///
  /// In es, this message translates to:
  /// **'Proteger Finanzas'**
  String get seguridadFinanzas;

  /// No description provided for @seguridadFinanzasAyuda.
  ///
  /// In es, this message translates to:
  /// **'Oculta ganancias y la Caja del mes hasta confirmar tu identidad.'**
  String get seguridadFinanzasAyuda;

  /// No description provided for @seguridadNota.
  ///
  /// In es, this message translates to:
  /// **'Si el sensor falla, puedes cerrar sesión desde el candado y volver a entrar con tu contraseña. Esta preferencia es solo de este teléfono.'**
  String get seguridadNota;

  /// No description provided for @candadoTitulo.
  ///
  /// In es, this message translates to:
  /// **'EventaFlex está bloqueada'**
  String get candadoTitulo;

  /// No description provided for @candadoAyuda.
  ///
  /// In es, this message translates to:
  /// **'Usa tu huella o el PIN de tu teléfono para entrar.'**
  String get candadoAyuda;

  /// No description provided for @candadoDesbloquear.
  ///
  /// In es, this message translates to:
  /// **'Desbloquear'**
  String get candadoDesbloquear;

  /// No description provided for @candadoSalir.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión y entrar con contraseña'**
  String get candadoSalir;

  /// No description provided for @candadoFinanzas.
  ///
  /// In es, this message translates to:
  /// **'Finanzas protegidas'**
  String get candadoFinanzas;

  /// No description provided for @candadoFinanzasAyuda.
  ///
  /// In es, this message translates to:
  /// **'Ganancias y Caja del mes están ocultas. Desbloquéalas con tu huella o PIN.'**
  String get candadoFinanzasAyuda;

  /// No description provided for @candadoVerFinanzas.
  ///
  /// In es, this message translates to:
  /// **'Ver finanzas'**
  String get candadoVerFinanzas;

  /// No description provided for @acercaLema.
  ///
  /// In es, this message translates to:
  /// **'Cotiza, agenda y cobra tus eventos en un solo lugar.'**
  String get acercaLema;

  /// No description provided for @acercaVersion.
  ///
  /// In es, this message translates to:
  /// **'Versión'**
  String get acercaVersion;

  /// No description provided for @acercaAutoria.
  ///
  /// In es, this message translates to:
  /// **'Autoría'**
  String get acercaAutoria;

  /// No description provided for @acercaAnio.
  ///
  /// In es, this message translates to:
  /// **'Año'**
  String get acercaAnio;

  /// No description provided for @acercaDerechos.
  ///
  /// In es, this message translates to:
  /// **'© {anio} EventaFlex. Todos los derechos reservados.'**
  String acercaDerechos(String anio);

  /// No description provided for @acercaLicencias.
  ///
  /// In es, this message translates to:
  /// **'Montserrat se distribuye con licencia SIL Open Font License. Las librerías de código abierto conservan sus propias licencias.'**
  String get acercaLicencias;

  /// No description provided for @acercaVerLicencias.
  ///
  /// In es, this message translates to:
  /// **'Ver licencias de terceros'**
  String get acercaVerLicencias;

  /// No description provided for @legalDocumentos.
  ///
  /// In es, this message translates to:
  /// **'Documentos legales'**
  String get legalDocumentos;

  /// No description provided for @legalTerminos.
  ///
  /// In es, this message translates to:
  /// **'Términos y Condiciones'**
  String get legalTerminos;

  /// No description provided for @legalPrivacidad.
  ///
  /// In es, this message translates to:
  /// **'Política de Privacidad'**
  String get legalPrivacidad;

  /// Vacío en español: solo se muestra en inglés mientras la traducción legal esté pendiente (DERCAS 19.8).
  ///
  /// In es, this message translates to:
  /// **''**
  String get legalSoloEspanol;

  /// No description provided for @legalDerechos.
  ///
  /// In es, this message translates to:
  /// **'Para ejercer tus derechos (LOPDP) escribe a {correo}.'**
  String legalDerechos(String correo);

  /// No description provided for @legalCerrar.
  ///
  /// In es, this message translates to:
  /// **'Cerrar'**
  String get legalCerrar;

  /// No description provided for @eliminarTitulo.
  ///
  /// In es, this message translates to:
  /// **'Eliminar cuenta'**
  String get eliminarTitulo;

  /// No description provided for @eliminarSoloTelefono.
  ///
  /// In es, this message translates to:
  /// **'Para eliminar tu cuenta y todos tus datos, usa la app EventaFlex de tu teléfono: ahí te pediremos confirmar dos veces y tu contraseña.'**
  String get eliminarSoloTelefono;

  /// No description provided for @eliminarAyuda.
  ///
  /// In es, this message translates to:
  /// **'Borra tu negocio y todos tus datos de forma permanente. Te pediremos confirmar dos veces y tu contraseña.'**
  String get eliminarAyuda;

  /// No description provided for @eliminarBoton.
  ///
  /// In es, this message translates to:
  /// **'Eliminar mi cuenta y datos'**
  String get eliminarBoton;

  /// No description provided for @eliminarEnCurso.
  ///
  /// In es, this message translates to:
  /// **'Eliminando tus datos. No cierres la app hasta que termine.'**
  String get eliminarEnCurso;

  /// No description provided for @eliminarPregunta.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar tu cuenta y datos?'**
  String get eliminarPregunta;

  /// No description provided for @eliminarDetalle.
  ///
  /// In es, this message translates to:
  /// **'Se borrarán para siempre tu negocio, catálogo, clientes, eventos, pagos anotados, gastos, solicitudes de soporte, imágenes y tu usuario. No se puede deshacer.'**
  String get eliminarDetalle;

  /// No description provided for @botonCancelar.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get botonCancelar;

  /// No description provided for @botonContinuar.
  ///
  /// In es, this message translates to:
  /// **'Continuar'**
  String get botonContinuar;

  /// No description provided for @eliminarHecho.
  ///
  /// In es, this message translates to:
  /// **'Tu cuenta y todos tus datos se eliminaron.'**
  String get eliminarHecho;

  /// No description provided for @eliminarPorCorreo.
  ///
  /// In es, this message translates to:
  /// **'Solicitud por correo'**
  String get eliminarPorCorreo;

  /// El asunto se mantiene en español para que soporte lo reconozca.
  ///
  /// In es, this message translates to:
  /// **'El borrado automático desde la app todavía no está habilitado. Para eliminar tu cuenta y todos tus datos, escribe desde el correo de tu cuenta a {correo} con el asunto \"Eliminar mi cuenta\". Tus datos no se han borrado todavía.'**
  String eliminarPorCorreoDetalle(String correo);

  /// No description provided for @eliminarConfirmacion.
  ///
  /// In es, this message translates to:
  /// **'Confirmación final'**
  String get eliminarConfirmacion;

  /// La palabra es ELIMINAR en los dos idiomas.
  ///
  /// In es, this message translates to:
  /// **'Escribe {palabra} y tu contraseña para confirmar.'**
  String eliminarEscribePalabra(String palabra);

  /// No description provided for @eliminarPalabra.
  ///
  /// In es, this message translates to:
  /// **'Palabra de confirmación'**
  String get eliminarPalabra;

  /// No description provided for @contrasena.
  ///
  /// In es, this message translates to:
  /// **'Contraseña'**
  String get contrasena;

  /// No description provided for @eliminarDefinitivo.
  ///
  /// In es, this message translates to:
  /// **'Eliminar definitivamente'**
  String get eliminarDefinitivo;

  /// No description provided for @soporteEnviada.
  ///
  /// In es, this message translates to:
  /// **'Solicitud {referencia} enviada. Te responderemos aquí y por tus datos de contacto.'**
  String soporteEnviada(String referencia);

  /// No description provided for @soportePendiente.
  ///
  /// In es, this message translates to:
  /// **'Solicitud {referencia} guardada. Se enviará al volver la conexión.'**
  String soportePendiente(String referencia);

  /// No description provided for @soporteNoEnviada.
  ///
  /// In es, this message translates to:
  /// **'No se pudo enviar la solicitud. {error}'**
  String soporteNoEnviada(String error);

  /// No description provided for @soporteNueva.
  ///
  /// In es, this message translates to:
  /// **'Nueva solicitud'**
  String get soporteNueva;

  /// No description provided for @soporteTipo.
  ///
  /// In es, this message translates to:
  /// **'Tipo de problema'**
  String get soporteTipo;

  /// No description provided for @soporteQueFalla.
  ///
  /// In es, this message translates to:
  /// **'¿Qué está fallando?'**
  String get soporteQueFalla;

  /// No description provided for @soporteEmergencia.
  ///
  /// In es, this message translates to:
  /// **'Nivel de emergencia'**
  String get soporteEmergencia;

  /// No description provided for @soporteQuePaso.
  ///
  /// In es, this message translates to:
  /// **'¿Qué pasó?'**
  String get soporteQuePaso;

  /// No description provided for @soporteQuePasoAyuda.
  ///
  /// In es, this message translates to:
  /// **'Qué estabas haciendo, qué viste y desde cuándo.'**
  String get soporteQuePasoAyuda;

  /// No description provided for @soporteTelefono.
  ///
  /// In es, this message translates to:
  /// **'Teléfono o WhatsApp de contacto (opcional)'**
  String get soporteTelefono;

  /// No description provided for @soporteRespuestaCorreo.
  ///
  /// In es, this message translates to:
  /// **'Te responderemos aquí o al correo {correo}.'**
  String soporteRespuestaCorreo(String correo);

  /// No description provided for @soporteEnviar.
  ///
  /// In es, this message translates to:
  /// **'Enviar solicitud'**
  String get soporteEnviar;

  /// No description provided for @soporteTusSolicitudes.
  ///
  /// In es, this message translates to:
  /// **'Tus solicitudes'**
  String get soporteTusSolicitudes;

  /// No description provided for @soporteSinSolicitudes.
  ///
  /// In es, this message translates to:
  /// **'Aún no has enviado solicitudes.'**
  String get soporteSinSolicitudes;

  /// No description provided for @soporteEnviando.
  ///
  /// In es, this message translates to:
  /// **'Enviando…'**
  String get soporteEnviando;

  /// La respuesta la escribe soporte y no se traduce.
  ///
  /// In es, this message translates to:
  /// **'Respuesta: {respuesta}'**
  String soporteRespuesta(String respuesta);

  /// No description provided for @soporteTicket.
  ///
  /// In es, this message translates to:
  /// **'{estado} · {fecha} · Ref. {referencia}'**
  String soporteTicket(String estado, String fecha, String referencia);

  /// No description provided for @ticketAbierta.
  ///
  /// In es, this message translates to:
  /// **'Abierta'**
  String get ticketAbierta;

  /// No description provided for @ticketRespondida.
  ///
  /// In es, this message translates to:
  /// **'Respondida'**
  String get ticketRespondida;

  /// No description provided for @ticketCerrada.
  ///
  /// In es, this message translates to:
  /// **'Cerrada'**
  String get ticketCerrada;

  /// No description provided for @soporteCategoriaTecnico.
  ///
  /// In es, this message translates to:
  /// **'Problema técnico'**
  String get soporteCategoriaTecnico;

  /// No description provided for @soporteCategoriaCobro.
  ///
  /// In es, this message translates to:
  /// **'Cobros o pagos'**
  String get soporteCategoriaCobro;

  /// No description provided for @soporteCategoriaAcceso.
  ///
  /// In es, this message translates to:
  /// **'Acceso a la cuenta'**
  String get soporteCategoriaAcceso;

  /// No description provided for @soporteCategoriaConsulta.
  ///
  /// In es, this message translates to:
  /// **'Consulta general'**
  String get soporteCategoriaConsulta;

  /// No description provided for @soportePrioridadCritica.
  ///
  /// In es, this message translates to:
  /// **'Crítica'**
  String get soportePrioridadCritica;

  /// No description provided for @soportePrioridadMedia.
  ///
  /// In es, this message translates to:
  /// **'Media'**
  String get soportePrioridadMedia;

  /// No description provided for @soportePrioridadBaja.
  ///
  /// In es, this message translates to:
  /// **'Baja'**
  String get soportePrioridadBaja;

  /// No description provided for @soportePrioridadCriticaAyuda.
  ///
  /// In es, this message translates to:
  /// **'No puedo trabajar o tengo un evento hoy.'**
  String get soportePrioridadCriticaAyuda;

  /// No description provided for @soportePrioridadMediaAyuda.
  ///
  /// In es, this message translates to:
  /// **'Algo falla, pero puedo seguir trabajando.'**
  String get soportePrioridadMediaAyuda;

  /// No description provided for @soportePrioridadBajaAyuda.
  ///
  /// In es, this message translates to:
  /// **'Duda o sugerencia, sin apuro.'**
  String get soportePrioridadBajaAyuda;

  /// No description provided for @soporteMensajeCorto.
  ///
  /// In es, this message translates to:
  /// **'Cuéntanos qué pasó (al menos {minimo} caracteres).'**
  String soporteMensajeCorto(String minimo);

  /// No description provided for @soporteTelefonoVacio.
  ///
  /// In es, this message translates to:
  /// **'Escribe un teléfono o WhatsApp para contactarte.'**
  String get soporteTelefonoVacio;

  /// No description provided for @soporteTelefonoInvalido.
  ///
  /// In es, this message translates to:
  /// **'Revisa el número: usa solo dígitos, espacios, + o guiones.'**
  String get soporteTelefonoInvalido;

  /// No description provided for @notifRecordatorio.
  ///
  /// In es, this message translates to:
  /// **'Recordatorio de EventaFlex'**
  String get notifRecordatorio;

  /// No description provided for @notifEventoDe.
  ///
  /// In es, this message translates to:
  /// **'Evento de {cliente}'**
  String notifEventoDe(String cliente);

  /// No description provided for @notifVispera.
  ///
  /// In es, this message translates to:
  /// **'Mañana: evento de {cliente}'**
  String notifVispera(String cliente);

  /// No description provided for @notifVisperaDetalle.
  ///
  /// In es, this message translates to:
  /// **'Revisa la ficha logística en la Agenda.'**
  String get notifVisperaDetalle;

  /// No description provided for @notifSaldo.
  ///
  /// In es, this message translates to:
  /// **'Saldo pendiente de {cliente}'**
  String notifSaldo(String cliente);

  /// No description provided for @notifSaldoDetalle.
  ///
  /// In es, this message translates to:
  /// **'Cobra {monto} antes del evento del {fecha}.'**
  String notifSaldoDetalle(String monto, String fecha);

  /// No description provided for @subtipoSincronizacion.
  ///
  /// In es, this message translates to:
  /// **'Mis datos no se sincronizan'**
  String get subtipoSincronizacion;

  /// No description provided for @subtipoAlmacenamiento.
  ///
  /// In es, this message translates to:
  /// **'Problema de almacenamiento o memoria'**
  String get subtipoAlmacenamiento;

  /// No description provided for @subtipoRed.
  ///
  /// In es, this message translates to:
  /// **'Falla la conexión o la red'**
  String get subtipoRed;

  /// No description provided for @subtipoOtro.
  ///
  /// In es, this message translates to:
  /// **'Otro problema técnico'**
  String get subtipoOtro;

  /// No description provided for @estadoBorrador.
  ///
  /// In es, this message translates to:
  /// **'Borrador'**
  String get estadoBorrador;

  /// No description provided for @estadoEnviada.
  ///
  /// In es, this message translates to:
  /// **'Enviada'**
  String get estadoEnviada;

  /// No description provided for @estadoReservaParcial.
  ///
  /// In es, this message translates to:
  /// **'Reserva parcial'**
  String get estadoReservaParcial;

  /// No description provided for @estadoConfirmada.
  ///
  /// In es, this message translates to:
  /// **'Confirmada'**
  String get estadoConfirmada;

  /// No description provided for @estadoFinalizada.
  ///
  /// In es, this message translates to:
  /// **'Finalizada'**
  String get estadoFinalizada;

  /// No description provided for @estadoCancelada.
  ///
  /// In es, this message translates to:
  /// **'Cancelada'**
  String get estadoCancelada;

  /// No description provided for @filtroTodos.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get filtroTodos;

  /// No description provided for @nivelDisponible.
  ///
  /// In es, this message translates to:
  /// **'Disponible'**
  String get nivelDisponible;

  /// No description provided for @nivelCasiLleno.
  ///
  /// In es, this message translates to:
  /// **'Casi lleno'**
  String get nivelCasiLleno;

  /// No description provided for @nivelLleno.
  ///
  /// In es, this message translates to:
  /// **'Lleno'**
  String get nivelLleno;

  /// No description provided for @nivelConflicto.
  ///
  /// In es, this message translates to:
  /// **'Conflicto'**
  String get nivelConflicto;

  /// No description provided for @nivelPorcentaje.
  ///
  /// In es, this message translates to:
  /// **'{nivel} · {porcentaje} %'**
  String nivelPorcentaje(String nivel, String porcentaje);

  /// No description provided for @produccionDia.
  ///
  /// In es, this message translates to:
  /// **'Producción {pedidos}/{limite}'**
  String produccionDia(String pedidos, String limite);

  /// No description provided for @produccionDiaLlena.
  ///
  /// In es, this message translates to:
  /// **'Producción {pedidos}/{limite} · Lleno'**
  String produccionDiaLlena(String pedidos, String limite);

  /// No description provided for @diaSinEventos.
  ///
  /// In es, this message translates to:
  /// **'sin eventos'**
  String get diaSinEventos;

  /// No description provided for @diaAlquilerEnCurso.
  ///
  /// In es, this message translates to:
  /// **'{nivel}, alquiler en curso'**
  String diaAlquilerEnCurso(String nivel);

  /// No description provided for @diaUnEvento.
  ///
  /// In es, this message translates to:
  /// **'{nivel}, 1 evento'**
  String diaUnEvento(String nivel);

  /// No description provided for @diaEventos.
  ///
  /// In es, this message translates to:
  /// **'{nivel}, {cantidad} eventos'**
  String diaEventos(String nivel, String cantidad);

  /// No description provided for @etiquetaXv.
  ///
  /// In es, this message translates to:
  /// **'XV Años'**
  String get etiquetaXv;

  /// No description provided for @etiquetaBoda.
  ///
  /// In es, this message translates to:
  /// **'Boda'**
  String get etiquetaBoda;

  /// No description provided for @etiquetaBabyShower.
  ///
  /// In es, this message translates to:
  /// **'Baby shower'**
  String get etiquetaBabyShower;

  /// No description provided for @etiquetaRevelacion.
  ///
  /// In es, this message translates to:
  /// **'Revelación'**
  String get etiquetaRevelacion;

  /// No description provided for @etiquetaCumple.
  ///
  /// In es, this message translates to:
  /// **'Cumple'**
  String get etiquetaCumple;

  /// No description provided for @etiquetaBautizo.
  ///
  /// In es, this message translates to:
  /// **'Bautizo'**
  String get etiquetaBautizo;

  /// No description provided for @etiquetaComunion.
  ///
  /// In es, this message translates to:
  /// **'Comunión'**
  String get etiquetaComunion;

  /// No description provided for @etiquetaConfirmacion.
  ///
  /// In es, this message translates to:
  /// **'Confirmación'**
  String get etiquetaConfirmacion;

  /// No description provided for @etiquetaGraduacion.
  ///
  /// In es, this message translates to:
  /// **'Graduación'**
  String get etiquetaGraduacion;

  /// No description provided for @etiquetaAniversario.
  ///
  /// In es, this message translates to:
  /// **'Aniversario'**
  String get etiquetaAniversario;

  /// No description provided for @etiquetaDespedida.
  ///
  /// In es, this message translates to:
  /// **'Despedida'**
  String get etiquetaDespedida;

  /// No description provided for @etiquetaCorporativo.
  ///
  /// In es, this message translates to:
  /// **'Corporativo'**
  String get etiquetaCorporativo;

  /// No description provided for @etiquetaNavidad.
  ///
  /// In es, this message translates to:
  /// **'Navidad'**
  String get etiquetaNavidad;

  /// No description provided for @etiquetaPastel.
  ///
  /// In es, this message translates to:
  /// **'Pastel'**
  String get etiquetaPastel;

  /// No description provided for @etiquetaBocaditos.
  ///
  /// In es, this message translates to:
  /// **'Bocaditos'**
  String get etiquetaBocaditos;

  /// No description provided for @etiquetaCatering.
  ///
  /// In es, this message translates to:
  /// **'Catering'**
  String get etiquetaCatering;

  /// No description provided for @etiquetaFiesta.
  ///
  /// In es, this message translates to:
  /// **'Fiesta'**
  String get etiquetaFiesta;

  /// No description provided for @etiquetaEvento.
  ///
  /// In es, this message translates to:
  /// **'Evento'**
  String get etiquetaEvento;

  /// No description provided for @mesAnterior.
  ///
  /// In es, this message translates to:
  /// **'Mes anterior'**
  String get mesAnterior;

  /// No description provided for @mesSiguiente.
  ///
  /// In es, this message translates to:
  /// **'Mes siguiente'**
  String get mesSiguiente;

  /// No description provided for @semanaAnterior.
  ///
  /// In es, this message translates to:
  /// **'Semana anterior'**
  String get semanaAnterior;

  /// No description provided for @semanaSiguiente.
  ///
  /// In es, this message translates to:
  /// **'Semana siguiente'**
  String get semanaSiguiente;

  /// No description provided for @formatoMes.
  ///
  /// In es, this message translates to:
  /// **'Mes'**
  String get formatoMes;

  /// No description provided for @formatoSemana.
  ///
  /// In es, this message translates to:
  /// **'Semana'**
  String get formatoSemana;

  /// No description provided for @mesAnio.
  ///
  /// In es, this message translates to:
  /// **'{mes} {anio}'**
  String mesAnio(String mes, String anio);

  /// No description provided for @fechaPasada.
  ///
  /// In es, this message translates to:
  /// **'Fecha pasada'**
  String get fechaPasada;

  /// No description provided for @agendarEsteDia.
  ///
  /// In es, this message translates to:
  /// **'Agendar en este día'**
  String get agendarEsteDia;

  /// No description provided for @agendarOtroEsteDia.
  ///
  /// In es, this message translates to:
  /// **'Agendar otro evento en este día'**
  String get agendarOtroEsteDia;

  /// No description provided for @alquileresEnCurso.
  ///
  /// In es, this message translates to:
  /// **'Alquileres en curso'**
  String get alquileresEnCurso;

  /// No description provided for @desdeFecha.
  ///
  /// In es, this message translates to:
  /// **'Desde {fecha}'**
  String desdeFecha(String fecha);

  /// No description provided for @avisoConflictoDia.
  ///
  /// In es, this message translates to:
  /// **'Este día supera tu capacidad. Revisa las reservas y cancela o cambia de fecha alguna para resolverlo.'**
  String get avisoConflictoDia;

  /// No description provided for @vacioFiltro.
  ///
  /// In es, this message translates to:
  /// **'Ningún evento de este día tiene ese estado.'**
  String get vacioFiltro;

  /// No description provided for @vacioPasado.
  ///
  /// In es, this message translates to:
  /// **'No hubo eventos este día.'**
  String get vacioPasado;

  /// No description provided for @vacioLibre.
  ///
  /// In es, this message translates to:
  /// **'Día libre. Agenda un evento para empezar a cotizar.'**
  String get vacioLibre;

  /// No description provided for @unEvento.
  ///
  /// In es, this message translates to:
  /// **'1 evento'**
  String get unEvento;

  /// No description provided for @variosEventos.
  ///
  /// In es, this message translates to:
  /// **'{cantidad} eventos'**
  String variosEventos(String cantidad);

  /// No description provided for @unArticulo.
  ///
  /// In es, this message translates to:
  /// **'1 artículo'**
  String get unArticulo;

  /// No description provided for @variosArticulos.
  ///
  /// In es, this message translates to:
  /// **'{cantidad} artículos'**
  String variosArticulos(String cantidad);

  /// No description provided for @horaValor.
  ///
  /// In es, this message translates to:
  /// **'Hora: {hora}'**
  String horaValor(String hora);

  /// No description provided for @articulosReservados.
  ///
  /// In es, this message translates to:
  /// **'Artículos reservados'**
  String get articulosReservados;

  /// No description provided for @totalValor.
  ///
  /// In es, this message translates to:
  /// **'Total {monto}'**
  String totalValor(String monto);

  /// No description provided for @saldoValor.
  ///
  /// In es, this message translates to:
  /// **'Saldo {monto}'**
  String saldoValor(String monto);

  /// No description provided for @pagadoValor.
  ///
  /// In es, this message translates to:
  /// **'Pagado {monto}'**
  String pagadoValor(String monto);

  /// No description provided for @pagadoCompleto.
  ///
  /// In es, this message translates to:
  /// **'Pagado completo'**
  String get pagadoCompleto;

  /// No description provided for @cobradoPorcentaje.
  ///
  /// In es, this message translates to:
  /// **'Cobrado {porcentaje} %'**
  String cobradoPorcentaje(String porcentaje);

  /// No description provided for @verFichaCompleta.
  ///
  /// In es, this message translates to:
  /// **'Ver ficha completa'**
  String get verFichaCompleta;

  /// No description provided for @accionCobrar.
  ///
  /// In es, this message translates to:
  /// **'Cobrar'**
  String get accionCobrar;

  /// No description provided for @accionRuta.
  ///
  /// In es, this message translates to:
  /// **'Ruta'**
  String get accionRuta;

  /// No description provided for @hojaRuta.
  ///
  /// In es, this message translates to:
  /// **'Hoja de ruta'**
  String get hojaRuta;

  /// No description provided for @duracionDia.
  ///
  /// In es, this message translates to:
  /// **'{cantidad} día'**
  String duracionDia(String cantidad);

  /// No description provided for @duracionDias.
  ///
  /// In es, this message translates to:
  /// **'{cantidad} días'**
  String duracionDias(String cantidad);

  /// No description provided for @duracionHora.
  ///
  /// In es, this message translates to:
  /// **'{cantidad} hora'**
  String duracionHora(String cantidad);

  /// No description provided for @duracionHoras.
  ///
  /// In es, this message translates to:
  /// **'{cantidad} horas'**
  String duracionHoras(String cantidad);

  /// No description provided for @cancelarEventoPregunta.
  ///
  /// In es, this message translates to:
  /// **'¿Cancelar este evento?'**
  String get cancelarEventoPregunta;

  /// No description provided for @cancelarEventoDetalle.
  ///
  /// In es, this message translates to:
  /// **'Se libera la fecha y el stock. Los pagos quedan como historial.'**
  String get cancelarEventoDetalle;

  /// No description provided for @botonVolver.
  ///
  /// In es, this message translates to:
  /// **'Volver'**
  String get botonVolver;

  /// No description provided for @cancelarEvento.
  ///
  /// In es, this message translates to:
  /// **'Cancelar evento'**
  String get cancelarEvento;

  /// No description provided for @direccionValor.
  ///
  /// In es, this message translates to:
  /// **'Dirección: {direccion}'**
  String direccionValor(String direccion);

  /// No description provided for @ubicacionGpsValor.
  ///
  /// In es, this message translates to:
  /// **'Ubicación GPS: {coordenadas}'**
  String ubicacionGpsValor(String coordenadas);

  /// No description provided for @totalDosPuntos.
  ///
  /// In es, this message translates to:
  /// **'Total: {monto}'**
  String totalDosPuntos(String monto);

  /// No description provided for @pagadoYSaldo.
  ///
  /// In es, this message translates to:
  /// **'Pagado: {pagado} · Saldo: {saldo}'**
  String pagadoYSaldo(String pagado, String saldo);

  /// No description provided for @envioGratis.
  ///
  /// In es, this message translates to:
  /// **'Envío gratis / Cortesía'**
  String get envioGratis;

  /// No description provided for @incluyeTransporte.
  ///
  /// In es, this message translates to:
  /// **'Incluye transporte: {concepto} — {monto}'**
  String incluyeTransporte(String concepto, String monto);

  /// Nota que se guarda con el pago: se muestra traducida, se guarda en español.
  ///
  /// In es, this message translates to:
  /// **'Saldo'**
  String get pagoNotaSaldo;

  /// No description provided for @pagoNotaAbono.
  ///
  /// In es, this message translates to:
  /// **'Abono'**
  String get pagoNotaAbono;

  /// No description provided for @metodoEfectivo.
  ///
  /// In es, this message translates to:
  /// **'Efectivo'**
  String get metodoEfectivo;

  /// No description provided for @metodoTransferencia.
  ///
  /// In es, this message translates to:
  /// **'Transferencia'**
  String get metodoTransferencia;

  /// No description provided for @metodoSinEspecificar.
  ///
  /// In es, this message translates to:
  /// **'Sin especificar'**
  String get metodoSinEspecificar;

  /// No description provided for @comoLlegar.
  ///
  /// In es, this message translates to:
  /// **'Cómo llegar'**
  String get comoLlegar;

  /// No description provided for @hojaRutaChecklist.
  ///
  /// In es, this message translates to:
  /// **'Hoja de ruta y checklist'**
  String get hojaRutaChecklist;

  /// No description provided for @verProformaPdf.
  ///
  /// In es, this message translates to:
  /// **'Ver proforma PDF'**
  String get verProformaPdf;

  /// No description provided for @compartirProformaPdf.
  ///
  /// In es, this message translates to:
  /// **'Compartir proforma PDF'**
  String get compartirProformaPdf;

  /// No description provided for @marcarEnviada.
  ///
  /// In es, this message translates to:
  /// **'Marcar como enviada'**
  String get marcarEnviada;

  /// No description provided for @registrarAbono.
  ///
  /// In es, this message translates to:
  /// **'Registrar abono'**
  String get registrarAbono;

  /// No description provided for @registrarSaldoConfirmar.
  ///
  /// In es, this message translates to:
  /// **'Registrar saldo y confirmar ({monto})'**
  String registrarSaldoConfirmar(String monto);

  /// No description provided for @marcarFinalizado.
  ///
  /// In es, this message translates to:
  /// **'Marcar como finalizado'**
  String get marcarFinalizado;

  /// No description provided for @editarCotizacion.
  ///
  /// In es, this message translates to:
  /// **'Editar cotización'**
  String get editarCotizacion;

  /// No description provided for @agregarRecordatorio.
  ///
  /// In es, this message translates to:
  /// **'Agregar recordatorio'**
  String get agregarRecordatorio;

  /// No description provided for @sinWhatsappCliente.
  ///
  /// In es, this message translates to:
  /// **'Este cliente no tiene WhatsApp registrado. Agrégalo en Clientes.'**
  String get sinWhatsappCliente;

  /// No description provided for @noAbreWhatsapp.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir WhatsApp en este teléfono.'**
  String get noAbreWhatsapp;

  /// No description provided for @sinSaldoPendiente.
  ///
  /// In es, this message translates to:
  /// **'Este evento no tiene saldo pendiente.'**
  String get sinSaldoPendiente;

  /// No description provided for @cobrarA.
  ///
  /// In es, this message translates to:
  /// **'Cobrar a {cliente} · Saldo {monto}'**
  String cobrarA(String cliente, String monto);

  /// No description provided for @registrarSaldoCompleto.
  ///
  /// In es, this message translates to:
  /// **'Registrar saldo completo ({monto})'**
  String registrarSaldoCompleto(String monto);

  /// No description provided for @pasaAConfirmado.
  ///
  /// In es, this message translates to:
  /// **'El evento pasa a Confirmado.'**
  String get pasaAConfirmado;

  /// No description provided for @registrarUnAbono.
  ///
  /// In es, this message translates to:
  /// **'Registrar un abono'**
  String get registrarUnAbono;

  /// No description provided for @whatsappMensajeListo.
  ///
  /// In es, this message translates to:
  /// **'Abre el chat con un mensaje listo para revisar y enviar.'**
  String get whatsappMensajeListo;

  /// No description provided for @montoEtiqueta.
  ///
  /// In es, this message translates to:
  /// **'Monto'**
  String get montoEtiqueta;

  /// No description provided for @saldoPendienteValor.
  ///
  /// In es, this message translates to:
  /// **'Saldo pendiente: {monto}'**
  String saldoPendienteValor(String monto);

  /// No description provided for @montoMayorCero.
  ///
  /// In es, this message translates to:
  /// **'Escribe un monto mayor que 0.'**
  String get montoMayorCero;

  /// No description provided for @botonRegistrar.
  ///
  /// In es, this message translates to:
  /// **'Registrar'**
  String get botonRegistrar;

  /// No description provided for @cierreSinSesion.
  ///
  /// In es, this message translates to:
  /// **'Inicia sesión para guardar el cierre en este teléfono.'**
  String get cierreSinSesion;

  /// No description provided for @cierreHecho.
  ///
  /// In es, this message translates to:
  /// **'{estado}: {cliente}.'**
  String cierreHecho(String estado, String cliente);

  /// No description provided for @cierreReabierto.
  ///
  /// In es, this message translates to:
  /// **'Se reabrió el evento de {cliente}.'**
  String cierreReabierto(String cliente);

  /// No description provided for @noGuardaTelefono.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar en el teléfono.'**
  String get noGuardaTelefono;

  /// No description provided for @gpsAjustes.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get gpsAjustes;

  /// No description provided for @gpsBuscando.
  ///
  /// In es, this message translates to:
  /// **'Buscando ubicación…'**
  String get gpsBuscando;

  /// No description provided for @gpsUsar.
  ///
  /// In es, this message translates to:
  /// **'Usar mi ubicación actual (GPS)'**
  String get gpsUsar;

  /// No description provided for @gpsAyuda.
  ///
  /// In es, this message translates to:
  /// **'Opcional. Úsalo estando en el lugar de entrega; no se rastrea tu ubicación.'**
  String get gpsAyuda;

  /// No description provided for @gpsValor.
  ///
  /// In es, this message translates to:
  /// **'GPS: {coordenadas}'**
  String gpsValor(String coordenadas);

  /// No description provided for @gpsActualizar.
  ///
  /// In es, this message translates to:
  /// **'Volver a tomar la ubicación'**
  String get gpsActualizar;

  /// No description provided for @gpsQuitar.
  ///
  /// In es, this message translates to:
  /// **'Quitar coordenadas'**
  String get gpsQuitar;

  /// No description provided for @gpsApagado.
  ///
  /// In es, this message translates to:
  /// **'La ubicación del teléfono está apagada. Actívala e inténtalo de nuevo.'**
  String get gpsApagado;

  /// No description provided for @gpsSinPermiso.
  ///
  /// In es, this message translates to:
  /// **'Sin permiso de ubicación. Puedes escribir la dirección a mano.'**
  String get gpsSinPermiso;

  /// No description provided for @gpsBloqueado.
  ///
  /// In es, this message translates to:
  /// **'El permiso de ubicación está bloqueado. Actívalo en los ajustes de la app.'**
  String get gpsBloqueado;

  /// No description provided for @gpsSinSenal.
  ///
  /// In es, this message translates to:
  /// **'No se pudo obtener la ubicación. Sal a un lugar abierto o escribe la dirección.'**
  String get gpsSinSenal;

  /// No description provided for @rutaSinDestino.
  ///
  /// In es, this message translates to:
  /// **'Agrega una dirección o la ubicación GPS para trazar la ruta.'**
  String get rutaSinDestino;

  /// No description provided for @rutaAlGps.
  ///
  /// In es, this message translates to:
  /// **'Ruta al punto GPS guardado.'**
  String get rutaAlGps;

  /// No description provided for @rutaBuscando.
  ///
  /// In es, this message translates to:
  /// **'Ruta buscando: {busqueda}'**
  String rutaBuscando(String busqueda);

  /// No description provided for @abrirEn.
  ///
  /// In es, this message translates to:
  /// **'Abrir en {app}'**
  String abrirEn(String app);

  /// No description provided for @noAbreMapa.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir {app}. Revisa que tengas un navegador o la app instalada.'**
  String noAbreMapa(String app);

  /// No description provided for @noGuardaTelefonoHoja.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar en el teléfono. Los cambios se perderán al salir.'**
  String get noGuardaTelefonoHoja;

  /// No description provided for @maximoTareas.
  ///
  /// In es, this message translates to:
  /// **'Máximo {maximo} tareas.'**
  String maximoTareas(String maximo);

  /// No description provided for @tareaEscribe.
  ///
  /// In es, this message translates to:
  /// **'Escribe la tarea.'**
  String get tareaEscribe;

  /// No description provided for @horaFormato.
  ///
  /// In es, this message translates to:
  /// **'Usa el formato 24 h, por ejemplo 15:30.'**
  String get horaFormato;

  /// No description provided for @editarTarea.
  ///
  /// In es, this message translates to:
  /// **'Editar tarea'**
  String get editarTarea;

  /// No description provided for @botonGuardar.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get botonGuardar;

  /// No description provided for @horaLlegada.
  ///
  /// In es, this message translates to:
  /// **'Hora de llegada'**
  String get horaLlegada;

  /// No description provided for @horaEscribir.
  ///
  /// In es, this message translates to:
  /// **'Escribir'**
  String get horaEscribir;

  /// No description provided for @horaListo.
  ///
  /// In es, this message translates to:
  /// **'Listo'**
  String get horaListo;

  /// No description provided for @indicacionesAyudante.
  ///
  /// In es, this message translates to:
  /// **'Indicaciones para el ayudante'**
  String get indicacionesAyudante;

  /// No description provided for @indicacionesAyuda.
  ///
  /// In es, this message translates to:
  /// **'Solo datos operativos: sin precios, pagos ni ganancias.'**
  String get indicacionesAyuda;

  /// No description provided for @compartirWhatsappOtra.
  ///
  /// In es, this message translates to:
  /// **'Compartir por WhatsApp u otra app'**
  String get compartirWhatsappOtra;

  /// No description provided for @indicacionesAsunto.
  ///
  /// In es, this message translates to:
  /// **'Indicaciones del evento'**
  String get indicacionesAsunto;

  /// No description provided for @noAbreCompartir.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir el menú de compartir.'**
  String get noAbreCompartir;

  /// No description provided for @sinSesionChecklist.
  ///
  /// In es, this message translates to:
  /// **'Sin sesión: el checklist no se guardará.'**
  String get sinSesionChecklist;

  /// No description provided for @horaLlegadaOpcional.
  ///
  /// In es, this message translates to:
  /// **'Hora de llegada (opcional)'**
  String get horaLlegadaOpcional;

  /// No description provided for @elegirEnReloj.
  ///
  /// In es, this message translates to:
  /// **'Elegir en el reloj'**
  String get elegirEnReloj;

  /// No description provided for @checklistOperativo.
  ///
  /// In es, this message translates to:
  /// **'Checklist operativo'**
  String get checklistOperativo;

  /// No description provided for @sinTareasAyuda.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay tareas. Empieza con las sugeridas según los artículos del evento o escribe las tuyas.'**
  String get sinTareasAyuda;

  /// No description provided for @usarTareasSugeridas.
  ///
  /// In es, this message translates to:
  /// **'Usar tareas sugeridas'**
  String get usarTareasSugeridas;

  /// No description provided for @quitarTarea.
  ///
  /// In es, this message translates to:
  /// **'Quitar tarea'**
  String get quitarTarea;

  /// No description provided for @nuevaTarea.
  ///
  /// In es, this message translates to:
  /// **'Nueva tarea'**
  String get nuevaTarea;

  /// No description provided for @agregarTarea.
  ///
  /// In es, this message translates to:
  /// **'Agregar tarea'**
  String get agregarTarea;

  /// No description provided for @enviarIndicaciones.
  ///
  /// In es, this message translates to:
  /// **'Enviar indicaciones al ayudante'**
  String get enviarIndicaciones;

  /// No description provided for @sinTareas.
  ///
  /// In es, this message translates to:
  /// **'Sin tareas todavía'**
  String get sinTareas;

  /// No description provided for @tareasListas.
  ///
  /// In es, this message translates to:
  /// **'{hechas} de {total} listas ({porcentaje} %)'**
  String tareasListas(String hechas, String total, String porcentaje);

  /// No description provided for @nuevaCotizacion.
  ///
  /// In es, this message translates to:
  /// **'Nueva cotización'**
  String get nuevaCotizacion;

  /// No description provided for @fechaEvento.
  ///
  /// In es, this message translates to:
  /// **'Fecha del evento'**
  String get fechaEvento;

  /// No description provided for @horaServicio.
  ///
  /// In es, this message translates to:
  /// **'Hora de servicio'**
  String get horaServicio;

  /// No description provided for @horaServicioSinDefinir.
  ///
  /// In es, this message translates to:
  /// **'Sin definir: toca para elegirla'**
  String get horaServicioSinDefinir;

  /// No description provided for @quitarHoraServicio.
  ///
  /// In es, this message translates to:
  /// **'Quitar la hora de servicio'**
  String get quitarHoraServicio;

  /// No description provided for @sueleIrConEsto.
  ///
  /// In es, this message translates to:
  /// **'Suele ir con esto'**
  String get sueleIrConEsto;

  /// No description provided for @ventaPromedioArriba.
  ///
  /// In es, this message translates to:
  /// **'Tu venta promedio es {monto}: esta cotización va por encima.'**
  String ventaPromedioArriba(String monto);

  /// No description provided for @ventaPromedioAbajo.
  ///
  /// In es, this message translates to:
  /// **'Tu venta promedio es {monto}. Un complemento puede acercarla.'**
  String ventaPromedioAbajo(String monto);

  /// No description provided for @maquetaUnaUnidad.
  ///
  /// In es, this message translates to:
  /// **'Se añadió 1 unidad desde la maqueta. Revisa el resumen.'**
  String get maquetaUnaUnidad;

  /// No description provided for @maquetaUnidades.
  ///
  /// In es, this message translates to:
  /// **'Se añadieron {cantidad} unidades desde la maqueta. Revisa el resumen.'**
  String maquetaUnidades(String cantidad);

  /// No description provided for @piezasPrecioPropio.
  ///
  /// In es, this message translates to:
  /// **'Piezas con precio propio'**
  String get piezasPrecioPropio;

  /// No description provided for @precioCadaUno.
  ///
  /// In es, this message translates to:
  /// **'{monto} c/u'**
  String precioCadaUno(String monto);

  /// No description provided for @precioCadaUnoTope.
  ///
  /// In es, this message translates to:
  /// **'{monto} c/u · tope {tope}'**
  String precioCadaUnoTope(String monto, String tope);

  /// No description provided for @agotadoEtiqueta.
  ///
  /// In es, this message translates to:
  /// **'Agotado'**
  String get agotadoEtiqueta;

  /// No description provided for @unaUnidadMenos.
  ///
  /// In es, this message translates to:
  /// **'Una unidad menos'**
  String get unaUnidadMenos;

  /// No description provided for @unaUnidadMas.
  ///
  /// In es, this message translates to:
  /// **'Una unidad más'**
  String get unaUnidadMas;

  /// No description provided for @agotadoTope.
  ///
  /// In es, this message translates to:
  /// **'Agotado: llegaste al tope'**
  String get agotadoTope;

  /// No description provided for @quitarDeCotizacion.
  ///
  /// In es, this message translates to:
  /// **'Quitar de la cotización'**
  String get quitarDeCotizacion;

  /// No description provided for @eligeCliente.
  ///
  /// In es, this message translates to:
  /// **'Elige el cliente.'**
  String get eligeCliente;

  /// No description provided for @eligeFechaEvento.
  ///
  /// In es, this message translates to:
  /// **'Elige la fecha del evento.'**
  String get eligeFechaEvento;

  /// No description provided for @agregaArticulo.
  ///
  /// In es, this message translates to:
  /// **'Agrega al menos un artículo.'**
  String get agregaArticulo;

  /// No description provided for @revisaDescuento.
  ///
  /// In es, this message translates to:
  /// **'Revisa el descuento (ej.: 10,50).'**
  String get revisaDescuento;

  /// No description provided for @totalCambiaEstado.
  ///
  /// In es, this message translates to:
  /// **'Con ese total el pedido pasaría a {estado}. Ya está pagado {monto}: ajusta los artículos o el envío.'**
  String totalCambiaEstado(String estado, String monto);

  /// No description provided for @cotizacionActualizada.
  ///
  /// In es, this message translates to:
  /// **'Cotización actualizada.'**
  String get cotizacionActualizada;

  /// No description provided for @cotizacionGuardadaBorrador.
  ///
  /// In es, this message translates to:
  /// **'Cotización guardada como Borrador.'**
  String get cotizacionGuardadaBorrador;

  /// No description provided for @transporteEnvio.
  ///
  /// In es, this message translates to:
  /// **'Transporte / Envío'**
  String get transporteEnvio;

  /// No description provided for @sinEnvio.
  ///
  /// In es, this message translates to:
  /// **'Sin envío'**
  String get sinEnvio;

  /// No description provided for @envioGratisCorto.
  ///
  /// In es, this message translates to:
  /// **'Gratis'**
  String get envioGratisCorto;

  /// No description provided for @zonaConcepto.
  ///
  /// In es, this message translates to:
  /// **'Zona o concepto'**
  String get zonaConcepto;

  /// No description provided for @envioMontoInvalido.
  ///
  /// In es, this message translates to:
  /// **'Escribe el monto del envío (mayor que 0).'**
  String get envioMontoInvalido;

  /// No description provided for @envioMontoAlto.
  ///
  /// In es, this message translates to:
  /// **'El monto del envío es demasiado alto.'**
  String get envioMontoAlto;

  /// No description provided for @envioSinConcepto.
  ///
  /// In es, this message translates to:
  /// **'Escribe el concepto o la zona del envío.'**
  String get envioSinConcepto;

  /// No description provided for @envioConceptoLargo.
  ///
  /// In es, this message translates to:
  /// **'El concepto admite hasta {maximo} caracteres.'**
  String envioConceptoLargo(String maximo);

  /// No description provided for @seccionCliente.
  ///
  /// In es, this message translates to:
  /// **'1. Cliente'**
  String get seccionCliente;

  /// No description provided for @elegirCrearCliente.
  ///
  /// In es, this message translates to:
  /// **'Elegir o crear cliente'**
  String get elegirCrearCliente;

  /// No description provided for @cotizacionPara.
  ///
  /// In es, this message translates to:
  /// **'Cotización para: {cliente}'**
  String cotizacionPara(String cliente);

  /// No description provided for @quitarCliente.
  ///
  /// In es, this message translates to:
  /// **'Quitar cliente'**
  String get quitarCliente;

  /// No description provided for @seccionFechaLugar.
  ///
  /// In es, this message translates to:
  /// **'2. Fecha y lugar'**
  String get seccionFechaLugar;

  /// No description provided for @elegirFechaEvento.
  ///
  /// In es, this message translates to:
  /// **'Elegir fecha del evento'**
  String get elegirFechaEvento;

  /// No description provided for @direccionEvento.
  ///
  /// In es, this message translates to:
  /// **'Dirección del evento'**
  String get direccionEvento;

  /// No description provided for @seccionArticulos.
  ///
  /// In es, this message translates to:
  /// **'3. Artículos del catálogo'**
  String get seccionArticulos;

  /// No description provided for @maquetaVisual.
  ///
  /// In es, this message translates to:
  /// **'Maqueta visual'**
  String get maquetaVisual;

  /// No description provided for @seccionResumen.
  ///
  /// In es, this message translates to:
  /// **'4. Resumen'**
  String get seccionResumen;

  /// No description provided for @descuentoGeneral.
  ///
  /// In es, this message translates to:
  /// **'Descuento general (opcional)'**
  String get descuentoGeneral;

  /// No description provided for @subtotalProductos.
  ///
  /// In es, this message translates to:
  /// **'Subtotal productos'**
  String get subtotalProductos;

  /// No description provided for @descuentoEtiqueta.
  ///
  /// In es, this message translates to:
  /// **'Descuento'**
  String get descuentoEtiqueta;

  /// No description provided for @totalEtiqueta.
  ///
  /// In es, this message translates to:
  /// **'Total'**
  String get totalEtiqueta;

  /// No description provided for @notasOpcional.
  ///
  /// In es, this message translates to:
  /// **'Notas (opcional)'**
  String get notasOpcional;

  /// No description provided for @guardarCambios.
  ///
  /// In es, this message translates to:
  /// **'Guardar cambios'**
  String get guardarCambios;

  /// No description provided for @guardarCotizacion.
  ///
  /// In es, this message translates to:
  /// **'Guardar cotización'**
  String get guardarCotizacion;

  /// No description provided for @cotizacionGuardadaEstado.
  ///
  /// In es, this message translates to:
  /// **'Cotización guardada · {estado}'**
  String cotizacionGuardadaEstado(String estado);

  /// No description provided for @enviarWhatsapp.
  ///
  /// In es, this message translates to:
  /// **'Enviar por WhatsApp'**
  String get enviarWhatsapp;

  /// No description provided for @verPdf.
  ///
  /// In es, this message translates to:
  /// **'Ver PDF'**
  String get verPdf;

  /// No description provided for @compartirPdf.
  ///
  /// In es, this message translates to:
  /// **'Compartir PDF'**
  String get compartirPdf;

  /// No description provided for @limiteProduccionAlcanzado.
  ///
  /// In es, this message translates to:
  /// **'Límite de producción alcanzado: ya hay {pedidos} de {limite} pedidos ese día.'**
  String limiteProduccionAlcanzado(String pedidos, String limite);

  /// No description provided for @stockInsuficiente.
  ///
  /// In es, this message translates to:
  /// **'Stock insuficiente de \"{articulo}\": quedan {cantidad} disponibles ese día.'**
  String stockInsuficiente(String articulo, String cantidad);

  /// No description provided for @capacidadSuperada.
  ///
  /// In es, this message translates to:
  /// **'Capacidad superada'**
  String get capacidadSuperada;

  /// No description provided for @pagoNoRegistradoCapacidad.
  ///
  /// In es, this message translates to:
  /// **'{alerta}\n\nNo se registró el pago para no sobrevender la fecha.'**
  String pagoNoRegistradoCapacidad(String alerta);

  /// No description provided for @sinClausulasGarantia.
  ///
  /// In es, this message translates to:
  /// **'Aún no configuraste cláusulas de garantía: la página 2 saldrá sin ellas.'**
  String get sinClausulasGarantia;

  /// No description provided for @pdfNoGenerado.
  ///
  /// In es, this message translates to:
  /// **'No se pudo generar el PDF. Inténtalo de nuevo.'**
  String get pdfNoGenerado;

  /// No description provided for @estadoNuevo.
  ///
  /// In es, this message translates to:
  /// **'Estado: {estado}.'**
  String estadoNuevo(String estado);

  /// No description provided for @pagoRegistradoEstado.
  ///
  /// In es, this message translates to:
  /// **'Pago registrado. Estado: {estado}.'**
  String pagoRegistradoEstado(String estado);

  /// No description provided for @registrarPagoDe.
  ///
  /// In es, this message translates to:
  /// **'Registrar pago de {monto}'**
  String registrarPagoDe(String monto);

  /// No description provided for @comoPagoCliente.
  ///
  /// In es, this message translates to:
  /// **'¿Cómo te pagó el cliente?'**
  String get comoPagoCliente;

  /// No description provided for @comboInactivo.
  ///
  /// In es, this message translates to:
  /// **'Los artículos de \"{combo}\" ya no están activos en tu catálogo.'**
  String comboInactivo(String combo);

  /// No description provided for @comboAgregado.
  ///
  /// In es, this message translates to:
  /// **'Se agregó \"{combo}\".'**
  String comboAgregado(String combo);

  /// No description provided for @comboAgregadoOmitidos.
  ///
  /// In es, this message translates to:
  /// **'Se agregó \"{combo}\". {cantidad} artículo(s) ya no están activos y se omitieron.'**
  String comboAgregadoOmitidos(String combo, String cantidad);

  /// No description provided for @comboGuardado.
  ///
  /// In es, this message translates to:
  /// **'Combo \"{combo}\" guardado en este teléfono.'**
  String comboGuardado(String combo);

  /// No description provided for @comboEliminarPregunta.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar \"{combo}\"?'**
  String comboEliminarPregunta(String combo);

  /// No description provided for @comboEliminarDetalle.
  ///
  /// In es, this message translates to:
  /// **'Solo se borra el combo. Tus cotizaciones y tu catálogo no cambian.'**
  String get comboEliminarDetalle;

  /// No description provided for @botonEliminar.
  ///
  /// In es, this message translates to:
  /// **'Eliminar'**
  String get botonEliminar;

  /// No description provided for @comboEliminado.
  ///
  /// In es, this message translates to:
  /// **'Combo eliminado.'**
  String get comboEliminado;

  /// No description provided for @articuloRetirado.
  ///
  /// In es, this message translates to:
  /// **'artículo retirado'**
  String get articuloRetirado;

  /// No description provided for @comboMantenPresionado.
  ///
  /// In es, this message translates to:
  /// **'Mantén presionado para eliminarlo.'**
  String get comboMantenPresionado;

  /// No description provided for @guardarSeleccionCombo.
  ///
  /// In es, this message translates to:
  /// **'Guardar selección como combo'**
  String get guardarSeleccionCombo;

  /// No description provided for @nuevoCombo.
  ///
  /// In es, this message translates to:
  /// **'Nuevo combo'**
  String get nuevoCombo;

  /// No description provided for @comboEligePrimero.
  ///
  /// In es, this message translates to:
  /// **'Elige primero los artículos del combo y luego guárdalo.'**
  String get comboEligePrimero;

  /// No description provided for @guardarComoCombo.
  ///
  /// In es, this message translates to:
  /// **'Guardar como combo'**
  String get guardarComoCombo;

  /// No description provided for @nombreCombo.
  ///
  /// In es, this message translates to:
  /// **'Nombre del combo'**
  String get nombreCombo;

  /// No description provided for @nombreComboEjemplo.
  ///
  /// In es, this message translates to:
  /// **'Ej. Combo Básico'**
  String get nombreComboEjemplo;

  /// No description provided for @nombreComboAyuda.
  ///
  /// In es, this message translates to:
  /// **'Guarda los artículos y cantidades elegidos.'**
  String get nombreComboAyuda;

  /// No description provided for @sinArticulosCategoria.
  ///
  /// In es, this message translates to:
  /// **'No hay artículos activos en esta categoría. Agrégalos en Catálogo.'**
  String get sinArticulosCategoria;

  /// No description provided for @restarValor.
  ///
  /// In es, this message translates to:
  /// **'Restar {que}'**
  String restarValor(String que);

  /// No description provided for @sumarValor.
  ///
  /// In es, this message translates to:
  /// **'Sumar {que}'**
  String sumarValor(String que);

  /// No description provided for @contadorCantidad.
  ///
  /// In es, this message translates to:
  /// **'cantidad'**
  String get contadorCantidad;

  /// No description provided for @contadorDias.
  ///
  /// In es, this message translates to:
  /// **'días'**
  String get contadorDias;

  /// No description provided for @contadorHoras.
  ///
  /// In es, this message translates to:
  /// **'horas'**
  String get contadorHoras;

  /// No description provided for @diasEtiqueta.
  ///
  /// In es, this message translates to:
  /// **'Días'**
  String get diasEtiqueta;

  /// No description provided for @horasEtiqueta.
  ///
  /// In es, this message translates to:
  /// **'Horas'**
  String get horasEtiqueta;

  /// No description provided for @agregarArticulo.
  ///
  /// In es, this message translates to:
  /// **'Agregar {articulo}'**
  String agregarArticulo(String articulo);

  /// No description provided for @verArticulo.
  ///
  /// In es, this message translates to:
  /// **'Ver {articulo}'**
  String verArticulo(String articulo);

  /// No description provided for @subtotalValor.
  ///
  /// In es, this message translates to:
  /// **'Subtotal: {monto}'**
  String subtotalValor(String monto);

  /// No description provided for @subtotalVolumen.
  ///
  /// In es, this message translates to:
  /// **'Subtotal: {monto} (−{porcentaje} % por volumen)'**
  String subtotalVolumen(String monto, String porcentaje);

  /// No description provided for @sinStockDia.
  ///
  /// In es, this message translates to:
  /// **'Sin stock ese día'**
  String get sinStockDia;

  /// No description provided for @ultimasDia.
  ///
  /// In es, this message translates to:
  /// **'Últimas {cantidad} ese día'**
  String ultimasDia(String cantidad);

  /// No description provided for @libresDia.
  ///
  /// In es, this message translates to:
  /// **'{cantidad} libres ese día'**
  String libresDia(String cantidad);

  /// No description provided for @sufijoDia.
  ///
  /// In es, this message translates to:
  /// **' / día'**
  String get sufijoDia;

  /// No description provided for @sufijoHora.
  ///
  /// In es, this message translates to:
  /// **' / hora'**
  String get sufijoHora;

  /// No description provided for @sufijoPaquete.
  ///
  /// In es, this message translates to:
  /// **' / paquete'**
  String get sufijoPaquete;

  /// No description provided for @sufijoUnidad.
  ///
  /// In es, this message translates to:
  /// **' c/u'**
  String get sufijoUnidad;

  /// No description provided for @modalidadPorEvento.
  ///
  /// In es, this message translates to:
  /// **'Por evento'**
  String get modalidadPorEvento;

  /// No description provided for @modalidadPorDiaNoche.
  ///
  /// In es, this message translates to:
  /// **'Por día / noche'**
  String get modalidadPorDiaNoche;

  /// No description provided for @modalidadPorUnidadPorcion.
  ///
  /// In es, this message translates to:
  /// **'Por unidad / porción'**
  String get modalidadPorUnidadPorcion;

  /// No description provided for @modalidadPorPersona.
  ///
  /// In es, this message translates to:
  /// **'Por persona / platillo'**
  String get modalidadPorPersona;

  /// No description provided for @modalidadPaqueteTematico.
  ///
  /// In es, this message translates to:
  /// **'Paquete temático'**
  String get modalidadPaqueteTematico;

  /// No description provided for @modalidadPorEventoUnidad.
  ///
  /// In es, this message translates to:
  /// **'Por evento / unidad'**
  String get modalidadPorEventoUnidad;

  /// No description provided for @modalidadPorJornada.
  ///
  /// In es, this message translates to:
  /// **'Por jornada / noche'**
  String get modalidadPorJornada;

  /// No description provided for @modalidadPaqueteOtro.
  ///
  /// In es, this message translates to:
  /// **'Paquete (comida, piscina…)'**
  String get modalidadPaqueteOtro;

  /// No description provided for @modalidadPorUnidad.
  ///
  /// In es, this message translates to:
  /// **'Por unidad'**
  String get modalidadPorUnidad;

  /// No description provided for @modalidadPorDia.
  ///
  /// In es, this message translates to:
  /// **'Por día'**
  String get modalidadPorDia;

  /// No description provided for @modalidadPorHoras.
  ///
  /// In es, this message translates to:
  /// **'Por horas'**
  String get modalidadPorHoras;

  /// No description provided for @modalidadPorPaquete.
  ///
  /// In es, this message translates to:
  /// **'Por paquete'**
  String get modalidadPorPaquete;

  /// No description provided for @eligeElCliente.
  ///
  /// In es, this message translates to:
  /// **'Elige el cliente'**
  String get eligeElCliente;

  /// No description provided for @buscarNombreTelefono.
  ///
  /// In es, this message translates to:
  /// **'Buscar por nombre o teléfono'**
  String get buscarNombreTelefono;

  /// No description provided for @crearClienteNuevo.
  ///
  /// In es, this message translates to:
  /// **'Crear cliente nuevo'**
  String get crearClienteNuevo;

  /// No description provided for @sinClientesCoinciden.
  ///
  /// In es, this message translates to:
  /// **'No hay clientes que coincidan.'**
  String get sinClientesCoinciden;

  /// No description provided for @categoriaNormal.
  ///
  /// In es, this message translates to:
  /// **'Normal'**
  String get categoriaNormal;

  /// No description provided for @categoriaRecurrente.
  ///
  /// In es, this message translates to:
  /// **'Recurrente'**
  String get categoriaRecurrente;

  /// No description provided for @categoriaVip.
  ///
  /// In es, this message translates to:
  /// **'VIP'**
  String get categoriaVip;

  /// No description provided for @filtroVip.
  ///
  /// In es, this message translates to:
  /// **'VIP'**
  String get filtroVip;

  /// No description provided for @filtroRecurrentes.
  ///
  /// In es, this message translates to:
  /// **'Recurrentes'**
  String get filtroRecurrentes;

  /// No description provided for @filtroNormales.
  ///
  /// In es, this message translates to:
  /// **'Normales'**
  String get filtroNormales;

  /// No description provided for @eliminarClientePregunta.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar cliente?'**
  String get eliminarClientePregunta;

  /// No description provided for @eliminarClienteDetalle.
  ///
  /// In es, this message translates to:
  /// **'Se eliminarán los datos de \"{cliente}\".'**
  String eliminarClienteDetalle(String cliente);

  /// No description provided for @eliminadoDispositivo.
  ///
  /// In es, this message translates to:
  /// **'Eliminado en el dispositivo. Se sincronizará al volver la conexión.'**
  String get eliminadoDispositivo;

  /// No description provided for @guardadoDispositivo.
  ///
  /// In es, this message translates to:
  /// **'Guardado en el dispositivo. Se sincronizará al volver la conexión.'**
  String get guardadoDispositivo;

  /// No description provided for @clienteEliminado.
  ///
  /// In es, this message translates to:
  /// **'Cliente eliminado.'**
  String get clienteEliminado;

  /// No description provided for @noAbreWhatsappCorto.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir WhatsApp.'**
  String get noAbreWhatsappCorto;

  /// No description provided for @noAbreTelefono.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir el teléfono.'**
  String get noAbreTelefono;

  /// No description provided for @limpiarBusqueda.
  ///
  /// In es, this message translates to:
  /// **'Limpiar búsqueda'**
  String get limpiarBusqueda;

  /// No description provided for @sinClientes.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes clientes. Toca \"Nuevo\" para registrar el primero.'**
  String get sinClientes;

  /// No description provided for @sinClientesFiltro.
  ///
  /// In es, this message translates to:
  /// **'Ningún cliente coincide con la búsqueda o el filtro.'**
  String get sinClientesFiltro;

  /// No description provided for @accionCotizar.
  ///
  /// In es, this message translates to:
  /// **'Cotizar'**
  String get accionCotizar;

  /// No description provided for @whatsappA.
  ///
  /// In es, this message translates to:
  /// **'WhatsApp a {cliente}'**
  String whatsappA(String cliente);

  /// No description provided for @llamarA.
  ///
  /// In es, this message translates to:
  /// **'Llamar a {cliente}'**
  String llamarA(String cliente);

  /// No description provided for @editarA.
  ///
  /// In es, this message translates to:
  /// **'Editar {cliente}'**
  String editarA(String cliente);

  /// No description provided for @eliminarA.
  ///
  /// In es, this message translates to:
  /// **'Eliminar {cliente}'**
  String eliminarA(String cliente);

  /// No description provided for @clienteActualizado.
  ///
  /// In es, this message translates to:
  /// **'Cliente actualizado.'**
  String get clienteActualizado;

  /// No description provided for @clienteCreado.
  ///
  /// In es, this message translates to:
  /// **'Cliente creado.'**
  String get clienteCreado;

  /// No description provided for @editarCliente.
  ///
  /// In es, this message translates to:
  /// **'Editar cliente'**
  String get editarCliente;

  /// No description provided for @nuevoCliente.
  ///
  /// In es, this message translates to:
  /// **'Nuevo cliente'**
  String get nuevoCliente;

  /// No description provided for @nombreCompleto.
  ///
  /// In es, this message translates to:
  /// **'Nombre completo'**
  String get nombreCompleto;

  /// No description provided for @telefonoWhatsapp.
  ///
  /// In es, this message translates to:
  /// **'Teléfono / WhatsApp'**
  String get telefonoWhatsapp;

  /// No description provided for @telefonoAyuda.
  ///
  /// In es, this message translates to:
  /// **'Ej.: 0991234567 (se guarda como +593991234567)'**
  String get telefonoAyuda;

  /// No description provided for @correoOpcional.
  ///
  /// In es, this message translates to:
  /// **'Correo (opcional)'**
  String get correoOpcional;

  /// No description provided for @identificacionOpcional.
  ///
  /// In es, this message translates to:
  /// **'Cédula o RUC (opcional)'**
  String get identificacionOpcional;

  /// No description provided for @direccionReferenciaOpcional.
  ///
  /// In es, this message translates to:
  /// **'Dirección o referencia (opcional)'**
  String get direccionReferenciaOpcional;

  /// No description provided for @clienteVip.
  ///
  /// In es, this message translates to:
  /// **'Cliente VIP'**
  String get clienteVip;

  /// No description provided for @vipManual.
  ///
  /// In es, this message translates to:
  /// **'Marcado a mano: siempre será VIP.'**
  String get vipManual;

  /// No description provided for @vipAutomatico.
  ///
  /// In es, this message translates to:
  /// **'Automático: será VIP con {umbral} eventos confirmados o finalizados (lleva {total}).'**
  String vipAutomatico(String umbral, String total);

  /// No description provided for @avisoDatosCliente.
  ///
  /// In es, this message translates to:
  /// **'Registra solo los datos que tu cliente te autorizó a guardar.'**
  String get avisoDatosCliente;

  /// No description provided for @clienteSinNombre.
  ///
  /// In es, this message translates to:
  /// **'Escribe el nombre del cliente.'**
  String get clienteSinNombre;

  /// No description provided for @telefonoInvalido.
  ///
  /// In es, this message translates to:
  /// **'Escribe un número válido, por ejemplo 0991234567.'**
  String get telefonoInvalido;

  /// No description provided for @revisaCorreo.
  ///
  /// In es, this message translates to:
  /// **'Revisa el correo.'**
  String get revisaCorreo;

  /// No description provided for @identificacionInvalida.
  ///
  /// In es, this message translates to:
  /// **'La cédula tiene 10 dígitos y el RUC 13.'**
  String get identificacionInvalida;

  /// No description provided for @topeMes.
  ///
  /// In es, this message translates to:
  /// **'Tope del mes: {monto}.'**
  String topeMes(String monto);

  /// No description provided for @topeSoloSesion.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar en el teléfono. Se usará solo en esta sesión.'**
  String get topeSoloSesion;

  /// No description provided for @cajaDe.
  ///
  /// In es, this message translates to:
  /// **'Caja de {mes}'**
  String cajaDe(String mes);

  /// No description provided for @ajustar.
  ///
  /// In es, this message translates to:
  /// **'Ajustar'**
  String get ajustar;

  /// No description provided for @noLeeGastos.
  ///
  /// In es, this message translates to:
  /// **'No pudimos leer los gastos: {error}'**
  String noLeeGastos(String error);

  /// No description provided for @cobradoEsteMes.
  ///
  /// In es, this message translates to:
  /// **'Cobrado este mes'**
  String get cobradoEsteMes;

  /// No description provided for @gastadoSinTope.
  ///
  /// In es, this message translates to:
  /// **'Gastado {monto} · sin tope'**
  String gastadoSinTope(String monto);

  /// No description provided for @disponibleValor.
  ///
  /// In es, this message translates to:
  /// **'Disponible {monto}'**
  String disponibleValor(String monto);

  /// No description provided for @excedidoValor.
  ///
  /// In es, this message translates to:
  /// **'Excedido {monto}'**
  String excedidoValor(String monto);

  /// No description provided for @verDetalle.
  ///
  /// In es, this message translates to:
  /// **'Ver detalle'**
  String get verDetalle;

  /// No description provided for @llevasGastos.
  ///
  /// In es, this message translates to:
  /// **'Llevas {monto} en gastos. Fija un tope y te avisamos antes de pasarte.'**
  String llevasGastos(String monto);

  /// No description provided for @fijarTopeMes.
  ///
  /// In es, this message translates to:
  /// **'Fijar tope del mes'**
  String get fijarTopeMes;

  /// No description provided for @gastadoPorcentajeTope.
  ///
  /// In es, this message translates to:
  /// **'Gastado {porcentaje} % del tope'**
  String gastadoPorcentajeTope(String porcentaje);

  /// No description provided for @gastadoPorcentaje.
  ///
  /// In es, this message translates to:
  /// **'Gastado · {porcentaje} %'**
  String gastadoPorcentaje(String porcentaje);

  /// No description provided for @disponibleEtiqueta.
  ///
  /// In es, this message translates to:
  /// **'Disponible'**
  String get disponibleEtiqueta;

  /// No description provided for @excedidoEtiqueta.
  ///
  /// In es, this message translates to:
  /// **'Excedido'**
  String get excedidoEtiqueta;

  /// No description provided for @topeEtiqueta.
  ///
  /// In es, this message translates to:
  /// **'Tope'**
  String get topeEtiqueta;

  /// No description provided for @topePasado.
  ///
  /// In es, this message translates to:
  /// **'Te pasaste del tope por {monto}.'**
  String topePasado(String monto);

  /// No description provided for @topeCasi.
  ///
  /// In es, this message translates to:
  /// **'Ya usaste el {porcentaje} % del tope. Quedan {monto}.'**
  String topeCasi(String porcentaje, String monto);

  /// No description provided for @porCategoria.
  ///
  /// In es, this message translates to:
  /// **'Por categoría'**
  String get porCategoria;

  /// No description provided for @sinGastosMes.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay gastos registrados este mes.'**
  String get sinGastosMes;

  /// No description provided for @cajaReposicion.
  ///
  /// In es, this message translates to:
  /// **'Reposición de mobiliario'**
  String get cajaReposicion;

  /// No description provided for @cajaPasajes.
  ///
  /// In es, this message translates to:
  /// **'Pasajes y fletes'**
  String get cajaPasajes;

  /// No description provided for @cajaAyudantes.
  ///
  /// In es, this message translates to:
  /// **'Pago de ayudantes'**
  String get cajaAyudantes;

  /// No description provided for @cajaInsumos.
  ///
  /// In es, this message translates to:
  /// **'Insumos'**
  String get cajaInsumos;

  /// No description provided for @cajaOtros.
  ///
  /// In es, this message translates to:
  /// **'Otros'**
  String get cajaOtros;

  /// No description provided for @topeGastosMes.
  ///
  /// In es, this message translates to:
  /// **'Tope de gastos del mes'**
  String get topeGastosMes;

  /// No description provided for @montoMaximo.
  ///
  /// In es, this message translates to:
  /// **'Monto máximo'**
  String get montoMaximo;

  /// No description provided for @soloEsteTelefono.
  ///
  /// In es, this message translates to:
  /// **'Se guarda solo en este teléfono.'**
  String get soloEsteTelefono;

  /// No description provided for @topeMayorCero.
  ///
  /// In es, this message translates to:
  /// **'Escribe un tope mayor que 0.'**
  String get topeMayorCero;

  /// No description provided for @topeAlto.
  ///
  /// In es, this message translates to:
  /// **'El tope es demasiado alto.'**
  String get topeAlto;

  /// No description provided for @pagoAyudanteRegistrado.
  ///
  /// In es, this message translates to:
  /// **'Pago a ayudante registrado.'**
  String get pagoAyudanteRegistrado;

  /// No description provided for @gastoRegistrado.
  ///
  /// In es, this message translates to:
  /// **'Gasto registrado.'**
  String get gastoRegistrado;

  /// No description provided for @gastoNoGuardado.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar el gasto. {error}'**
  String gastoNoGuardado(String error);

  /// No description provided for @noSeEliminoError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo eliminar. {error}'**
  String noSeEliminoError(String error);

  /// No description provided for @gastosEvento.
  ///
  /// In es, this message translates to:
  /// **'Gastos del evento'**
  String get gastosEvento;

  /// No description provided for @totalCobrado.
  ///
  /// In es, this message translates to:
  /// **'Total cobrado'**
  String get totalCobrado;

  /// No description provided for @gastosOperativos.
  ///
  /// In es, this message translates to:
  /// **'Gastos operativos'**
  String get gastosOperativos;

  /// No description provided for @ayudantesEtiqueta.
  ///
  /// In es, this message translates to:
  /// **'Ayudantes'**
  String get ayudantesEtiqueta;

  /// No description provided for @totalGastos.
  ///
  /// In es, this message translates to:
  /// **'Total gastos'**
  String get totalGastos;

  /// No description provided for @registrarGasto.
  ///
  /// In es, this message translates to:
  /// **'Registrar gasto'**
  String get registrarGasto;

  /// No description provided for @pagoAyudante.
  ///
  /// In es, this message translates to:
  /// **'Pago a ayudante'**
  String get pagoAyudante;

  /// No description provided for @sinGastosEvento.
  ///
  /// In es, this message translates to:
  /// **'Este evento no tiene gastos registrados.'**
  String get sinGastosEvento;

  /// No description provided for @gastosCerrados.
  ///
  /// In es, this message translates to:
  /// **'Los gastos de un evento cerrado ya no se modifican.'**
  String get gastosCerrados;

  /// No description provided for @sinCobrosNiGastos.
  ///
  /// In es, this message translates to:
  /// **'Aún sin cobros ni gastos'**
  String get sinCobrosNiGastos;

  /// No description provided for @perdidaSinCobros.
  ///
  /// In es, this message translates to:
  /// **'Pérdida: aún sin cobros'**
  String get perdidaSinCobros;

  /// No description provided for @perdidaMargen.
  ///
  /// In es, this message translates to:
  /// **'Pérdida · margen {margen} %'**
  String perdidaMargen(String margen);

  /// No description provided for @margenEtiqueta.
  ///
  /// In es, this message translates to:
  /// **'Margen {margen} %'**
  String margenEtiqueta(String margen);

  /// No description provided for @gastosSinRegistrar.
  ///
  /// In es, this message translates to:
  /// **'Gastos sin registrar; {detalle}'**
  String gastosSinRegistrar(String detalle);

  /// No description provided for @gastosRegistrados.
  ///
  /// In es, this message translates to:
  /// **'Gastos registrados; {detalle}'**
  String gastosRegistrados(String detalle);

  /// No description provided for @nuevoGasto.
  ///
  /// In es, this message translates to:
  /// **'Nuevo gasto'**
  String get nuevoGasto;

  /// No description provided for @ayudaPagoAyudante.
  ///
  /// In es, this message translates to:
  /// **'Personal de apoyo para este evento. Se resta de la ganancia.'**
  String get ayudaPagoAyudante;

  /// No description provided for @ayudaGasto.
  ///
  /// In es, this message translates to:
  /// **'Elige la categoría y escribe el detalle. Se resta de la ganancia del evento.'**
  String get ayudaGasto;

  /// No description provided for @nombreAyudante.
  ///
  /// In es, this message translates to:
  /// **'Nombre del ayudante'**
  String get nombreAyudante;

  /// No description provided for @tareaConcepto.
  ///
  /// In es, this message translates to:
  /// **'Tarea o concepto'**
  String get tareaConcepto;

  /// No description provided for @conceptoEtiqueta.
  ///
  /// In es, this message translates to:
  /// **'Concepto'**
  String get conceptoEtiqueta;

  /// No description provided for @tareaEjemplo.
  ///
  /// In es, this message translates to:
  /// **'Mesero, montaje…'**
  String get tareaEjemplo;

  /// No description provided for @conceptoEjemplo.
  ///
  /// In es, this message translates to:
  /// **'Harina y fondant, flete…'**
  String get conceptoEjemplo;

  /// No description provided for @fechaGasto.
  ///
  /// In es, this message translates to:
  /// **'Fecha del gasto'**
  String get fechaGasto;

  /// No description provided for @registrarPago.
  ///
  /// In es, this message translates to:
  /// **'Registrar pago'**
  String get registrarPago;

  /// No description provided for @gastoSinConcepto.
  ///
  /// In es, this message translates to:
  /// **'Escribe el concepto del gasto.'**
  String get gastoSinConcepto;

  /// No description provided for @ayudanteSinNombre.
  ///
  /// In es, this message translates to:
  /// **'Escribe el nombre del ayudante.'**
  String get ayudanteSinNombre;

  /// No description provided for @montoAlto.
  ///
  /// In es, this message translates to:
  /// **'El monto es demasiado alto.'**
  String get montoAlto;

  /// No description provided for @conceptoConCategoria.
  ///
  /// In es, this message translates to:
  /// **'Con la categoría, el concepto admite {libre} caracteres.'**
  String conceptoConCategoria(String libre);

  /// No description provided for @gastoFlete.
  ///
  /// In es, this message translates to:
  /// **'Flete / Transporte'**
  String get gastoFlete;

  /// No description provided for @gastoPersonalMontaje.
  ///
  /// In es, this message translates to:
  /// **'Personal / Montaje'**
  String get gastoPersonalMontaje;

  /// No description provided for @gastoDanos.
  ///
  /// In es, this message translates to:
  /// **'Daños / Reposición'**
  String get gastoDanos;

  /// No description provided for @gastoLavanderia.
  ///
  /// In es, this message translates to:
  /// **'Lavandería / Limpieza'**
  String get gastoLavanderia;

  /// No description provided for @gastoOtros.
  ///
  /// In es, this message translates to:
  /// **'Otros'**
  String get gastoOtros;

  /// No description provided for @gastoHarina.
  ///
  /// In es, this message translates to:
  /// **'Harina e ingredientes'**
  String get gastoHarina;

  /// No description provided for @gastoEmpaques.
  ///
  /// In es, this message translates to:
  /// **'Empaques / Cajas'**
  String get gastoEmpaques;

  /// No description provided for @gastoGas.
  ///
  /// In es, this message translates to:
  /// **'Gas / Servicios'**
  String get gastoGas;

  /// No description provided for @gastoDelivery.
  ///
  /// In es, this message translates to:
  /// **'Delivery / Pasaje'**
  String get gastoDelivery;

  /// No description provided for @gastoAyudantes.
  ///
  /// In es, this message translates to:
  /// **'Ayudantes'**
  String get gastoAyudantes;

  /// No description provided for @gastoInsumosAlimentos.
  ///
  /// In es, this message translates to:
  /// **'Insumos / Alimentos'**
  String get gastoInsumosAlimentos;

  /// No description provided for @gastoBebidas.
  ///
  /// In es, this message translates to:
  /// **'Bebidas / Hielo'**
  String get gastoBebidas;

  /// No description provided for @gastoMenaje.
  ///
  /// In es, this message translates to:
  /// **'Menaje / Desechables'**
  String get gastoMenaje;

  /// No description provided for @gastoMeseros.
  ///
  /// In es, this message translates to:
  /// **'Personal / Meseros'**
  String get gastoMeseros;

  /// No description provided for @gastoTransporte.
  ///
  /// In es, this message translates to:
  /// **'Transporte'**
  String get gastoTransporte;

  /// No description provided for @gastoGlobos.
  ///
  /// In es, this message translates to:
  /// **'Globos / Flores / Insumos'**
  String get gastoGlobos;

  /// No description provided for @gastoPersonalDeMontaje.
  ///
  /// In es, this message translates to:
  /// **'Personal de montaje'**
  String get gastoPersonalDeMontaje;

  /// No description provided for @gastoReposicion.
  ///
  /// In es, this message translates to:
  /// **'Reposición'**
  String get gastoReposicion;

  /// No description provided for @gastoLimpieza.
  ///
  /// In es, this message translates to:
  /// **'Limpieza / Mantenimiento'**
  String get gastoLimpieza;

  /// No description provided for @gastoServicios.
  ///
  /// In es, this message translates to:
  /// **'Servicios / Piscina'**
  String get gastoServicios;

  /// No description provided for @gastoInsumosComida.
  ///
  /// In es, this message translates to:
  /// **'Insumos / Comida'**
  String get gastoInsumosComida;

  /// No description provided for @gastoSeguridad.
  ///
  /// In es, this message translates to:
  /// **'Personal / Seguridad'**
  String get gastoSeguridad;

  /// No description provided for @gastoTipoInsumos.
  ///
  /// In es, this message translates to:
  /// **'Insumos'**
  String get gastoTipoInsumos;

  /// No description provided for @gastoTipoDanos.
  ///
  /// In es, this message translates to:
  /// **'Daños'**
  String get gastoTipoDanos;

  /// No description provided for @gastoTipoOtro.
  ///
  /// In es, this message translates to:
  /// **'Otro'**
  String get gastoTipoOtro;

  /// No description provided for @gastoTipoAyudante.
  ///
  /// In es, this message translates to:
  /// **'Ayudante'**
  String get gastoTipoAyudante;

  /// No description provided for @eliminarArticuloPregunta.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar artículo?'**
  String get eliminarArticuloPregunta;

  /// No description provided for @eliminarArticuloDetalle.
  ///
  /// In es, this message translates to:
  /// **'Se eliminará \"{articulo}\" de tu catálogo.'**
  String eliminarArticuloDetalle(String articulo);

  /// No description provided for @articuloEliminado.
  ///
  /// In es, this message translates to:
  /// **'Artículo eliminado.'**
  String get articuloEliminado;

  /// No description provided for @pestanaProductos.
  ///
  /// In es, this message translates to:
  /// **'Productos / Servicios'**
  String get pestanaProductos;

  /// No description provided for @pestanaProductosCorta.
  ///
  /// In es, this message translates to:
  /// **'Productos /\nServicios'**
  String get pestanaProductosCorta;

  /// No description provided for @pestanaPortafolio.
  ///
  /// In es, this message translates to:
  /// **'Portafolio (Trabajos Realizados)'**
  String get pestanaPortafolio;

  /// No description provided for @pestanaPortafolioCorta.
  ///
  /// In es, this message translates to:
  /// **'Portafolio\n(Trabajos Realizados)'**
  String get pestanaPortafolioCorta;

  /// No description provided for @generarCatalogoPdf.
  ///
  /// In es, this message translates to:
  /// **'Generar Catálogo PDF'**
  String get generarCatalogoPdf;

  /// No description provided for @crearFlyer.
  ///
  /// In es, this message translates to:
  /// **'Crear Flyer Publicitario (1 Imagen)'**
  String get crearFlyer;

  /// No description provided for @tarjetasEstados.
  ///
  /// In es, this message translates to:
  /// **'Tarjetas para Estados (1:1)'**
  String get tarjetasEstados;

  /// No description provided for @sinCategoriasCatalogo.
  ///
  /// In es, this message translates to:
  /// **'Para crear artículos, primero define las categorías de tu negocio en tu perfil.'**
  String get sinCategoriasCatalogo;

  /// No description provided for @irAlPerfil.
  ///
  /// In es, this message translates to:
  /// **'Ir al perfil'**
  String get irAlPerfil;

  /// No description provided for @sinArticulos.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes artículos. Toca \"Nuevo\" para crear el primero.'**
  String get sinArticulos;

  /// No description provided for @sinArticulosEn.
  ///
  /// In es, this message translates to:
  /// **'No hay artículos en \"{categoria}\".'**
  String sinArticulosEn(String categoria);

  /// No description provided for @articuloActivado.
  ///
  /// In es, this message translates to:
  /// **'Artículo activado.'**
  String get articuloActivado;

  /// No description provided for @articuloDesactivado.
  ///
  /// In es, this message translates to:
  /// **'Artículo desactivado.'**
  String get articuloDesactivado;

  /// No description provided for @activo.
  ///
  /// In es, this message translates to:
  /// **'Activo'**
  String get activo;

  /// No description provided for @inactivo.
  ///
  /// In es, this message translates to:
  /// **'Inactivo'**
  String get inactivo;

  /// No description provided for @filtroTodas.
  ///
  /// In es, this message translates to:
  /// **'Todas'**
  String get filtroTodas;

  /// No description provided for @categoriaValor.
  ///
  /// In es, this message translates to:
  /// **'Categoría {categoria}'**
  String categoriaValor(String categoria);

  /// No description provided for @noAbreGaleria.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir la galería.'**
  String get noAbreGaleria;

  /// No description provided for @comboMaxFotos.
  ///
  /// In es, this message translates to:
  /// **'Un combo lleva máximo {maximo} fotos.'**
  String comboMaxFotos(String maximo);

  /// No description provided for @fotoAgregadaUna.
  ///
  /// In es, this message translates to:
  /// **'Foto agregada. Puedes sumar 1 más con \"Agregar otra foto\".'**
  String get fotoAgregadaUna;

  /// No description provided for @fotoAgregadaVarias.
  ///
  /// In es, this message translates to:
  /// **'Foto agregada. Puedes sumar {cantidad} más con \"Agregar otra foto\".'**
  String fotoAgregadaVarias(String cantidad);

  /// No description provided for @cambiosGuardados.
  ///
  /// In es, this message translates to:
  /// **'Cambios guardados.'**
  String get cambiosGuardados;

  /// No description provided for @articuloCreado.
  ///
  /// In es, this message translates to:
  /// **'Artículo creado.'**
  String get articuloCreado;

  /// No description provided for @editarArticulo.
  ///
  /// In es, this message translates to:
  /// **'Editar artículo'**
  String get editarArticulo;

  /// No description provided for @nuevoArticulo.
  ///
  /// In es, this message translates to:
  /// **'Nuevo artículo'**
  String get nuevoArticulo;

  /// No description provided for @agregarFotosHasta.
  ///
  /// In es, this message translates to:
  /// **'Agregar fotos (hasta {maximo})'**
  String agregarFotosHasta(String maximo);

  /// No description provided for @comboCompleto.
  ///
  /// In es, this message translates to:
  /// **'Combo completo ({maximo}/{maximo})'**
  String comboCompleto(String maximo);

  /// No description provided for @agregarOtraFoto.
  ///
  /// In es, this message translates to:
  /// **'Agregar otra foto ({cantidad}/{maximo})'**
  String agregarOtraFoto(String cantidad, String maximo);

  /// No description provided for @soloCombosVariasFotos.
  ///
  /// In es, this message translates to:
  /// **'Solo los Combos llevan varias fotos: al guardar se queda la principal.'**
  String get soloCombosVariasFotos;

  /// No description provided for @cambiarFoto.
  ///
  /// In es, this message translates to:
  /// **'Cambiar foto'**
  String get cambiarFoto;

  /// No description provided for @anadirFotoOpcional.
  ///
  /// In es, this message translates to:
  /// **'Añadir foto (opcional)'**
  String get anadirFotoOpcional;

  /// No description provided for @quitarFoto.
  ///
  /// In es, this message translates to:
  /// **'Quitar foto'**
  String get quitarFoto;

  /// No description provided for @nombreEtiqueta.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get nombreEtiqueta;

  /// No description provided for @descripcionOpcional.
  ///
  /// In es, this message translates to:
  /// **'Descripción (opcional)'**
  String get descripcionOpcional;

  /// No description provided for @eligeCategoria.
  ///
  /// In es, this message translates to:
  /// **'Elige una categoría.'**
  String get eligeCategoria;

  /// No description provided for @categoriaEtiqueta.
  ///
  /// In es, this message translates to:
  /// **'Categoría'**
  String get categoriaEtiqueta;

  /// No description provided for @precioInvalido.
  ///
  /// In es, this message translates to:
  /// **'Escribe un precio válido, por ejemplo 1.234,56'**
  String get precioInvalido;

  /// No description provided for @precioUnitario.
  ///
  /// In es, this message translates to:
  /// **'Precio unitario'**
  String get precioUnitario;

  /// No description provided for @precioAyuda.
  ///
  /// In es, this message translates to:
  /// **'Usa coma para los centavos: 25,50'**
  String get precioAyuda;

  /// No description provided for @capacidadDisponible.
  ///
  /// In es, this message translates to:
  /// **'Capacidad disponible'**
  String get capacidadDisponible;

  /// No description provided for @controlStock.
  ///
  /// In es, this message translates to:
  /// **'Stock físico (unidades)'**
  String get controlStock;

  /// No description provided for @controlProduccion.
  ///
  /// In es, this message translates to:
  /// **'Producción (cupo diario del perfil)'**
  String get controlProduccion;

  /// No description provided for @controlNinguno.
  ///
  /// In es, this message translates to:
  /// **'Sin límite'**
  String get controlNinguno;

  /// No description provided for @unidadesStock.
  ///
  /// In es, this message translates to:
  /// **'Unidades en stock'**
  String get unidadesStock;

  /// No description provided for @inactivosAyuda.
  ///
  /// In es, this message translates to:
  /// **'Los inactivos no aparecen en el cotizador.'**
  String get inactivosAyuda;

  /// No description provided for @ayudaCobroAlquiler.
  ///
  /// In es, this message translates to:
  /// **'Por día o por hora: al cotizar indicarás la duración.'**
  String get ayudaCobroAlquiler;

  /// No description provided for @ayudaCobroFijo.
  ///
  /// In es, this message translates to:
  /// **'Precio fijo: al cotizar solo indicas la cantidad.'**
  String get ayudaCobroFijo;

  /// No description provided for @comoCobras.
  ///
  /// In es, this message translates to:
  /// **'¿Cómo cobras este artículo?'**
  String get comoCobras;

  /// No description provided for @articuloSinNombre.
  ///
  /// In es, this message translates to:
  /// **'Escribe el nombre del artículo o servicio.'**
  String get articuloSinNombre;

  /// No description provided for @stockInvalido.
  ///
  /// In es, this message translates to:
  /// **'Escribe una cantidad entera mayor o igual a 0.'**
  String get stockInvalido;

  /// No description provided for @ordenNoGuardado.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar el nuevo orden. Intenta de nuevo.'**
  String get ordenNoGuardado;

  /// No description provided for @fotoNoEncontrada.
  ///
  /// In es, this message translates to:
  /// **'No se encontró la foto en este teléfono.'**
  String get fotoNoEncontrada;

  /// No description provided for @eliminarTrabajoPregunta.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar trabajo?'**
  String get eliminarTrabajoPregunta;

  /// No description provided for @eliminarTrabajoDetalle.
  ///
  /// In es, this message translates to:
  /// **'Se eliminará \"{trabajo}\" y su foto de este teléfono.'**
  String eliminarTrabajoDetalle(String trabajo);

  /// No description provided for @trabajoEliminado.
  ///
  /// In es, this message translates to:
  /// **'Trabajo eliminado.'**
  String get trabajoEliminado;

  /// No description provided for @noSeEliminoReintenta.
  ///
  /// In es, this message translates to:
  /// **'No se pudo eliminar. Intenta de nuevo.'**
  String get noSeEliminoReintenta;

  /// No description provided for @trabajosEnTelefono.
  ///
  /// In es, this message translates to:
  /// **'Tus trabajos realizados están guardados en tu teléfono. {aviso}'**
  String trabajosEnTelefono(String aviso);

  /// No description provided for @soloAppTelefono.
  ///
  /// In es, this message translates to:
  /// **'Por ahora esto está solo en la app de tu teléfono.'**
  String get soloAppTelefono;

  /// No description provided for @agregarTrabajo.
  ///
  /// In es, this message translates to:
  /// **'Agregar trabajo'**
  String get agregarTrabajo;

  /// No description provided for @vitrinaTitulo.
  ///
  /// In es, this message translates to:
  /// **'Tu vitrina de trabajos'**
  String get vitrinaTitulo;

  /// No description provided for @vitrinaMensaje.
  ///
  /// In es, this message translates to:
  /// **'Guarda fotos de tus mejores eventos (sin precio) para mostrarlas a tus clientes. Toca \"Agregar trabajo\" para subir la primera.'**
  String get vitrinaMensaje;

  /// No description provided for @ordenarAyuda.
  ///
  /// In es, this message translates to:
  /// **'Mantén presionado o arrastra el asa para ordenar: los primeros salen destacados en el catálogo PDF y en el flyer.'**
  String get ordenarAyuda;

  /// No description provided for @unTrabajoTelefono.
  ///
  /// In es, this message translates to:
  /// **'1 trabajo · Las fotos se guardan solo en este teléfono.'**
  String get unTrabajoTelefono;

  /// No description provided for @trabajosTelefono.
  ///
  /// In es, this message translates to:
  /// **'{cantidad} trabajos · Las fotos se guardan solo en este teléfono.'**
  String trabajosTelefono(String cantidad);

  /// No description provided for @opciones.
  ///
  /// In es, this message translates to:
  /// **'Opciones'**
  String get opciones;

  /// No description provided for @editar.
  ///
  /// In es, this message translates to:
  /// **'Editar'**
  String get editar;

  /// No description provided for @compartirFoto.
  ///
  /// In es, this message translates to:
  /// **'Compartir foto'**
  String get compartirFoto;

  /// No description provided for @arrastrarOrdenar.
  ///
  /// In es, this message translates to:
  /// **'Arrastrar para ordenar'**
  String get arrastrarOrdenar;

  /// No description provided for @imagenNoAbre.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir esa imagen. Prueba con una foto JPG o PNG.'**
  String get imagenNoAbre;

  /// No description provided for @eligeFotoTrabajo.
  ///
  /// In es, this message translates to:
  /// **'Elige la foto del trabajo.'**
  String get eligeFotoTrabajo;

  /// No description provided for @trabajoActualizado.
  ///
  /// In es, this message translates to:
  /// **'Trabajo actualizado.'**
  String get trabajoActualizado;

  /// No description provided for @trabajoGuardado.
  ///
  /// In es, this message translates to:
  /// **'Trabajo guardado en tu portafolio.'**
  String get trabajoGuardado;

  /// No description provided for @trabajoNoGuardadoRed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar el trabajo. Revisa tu conexión e inténtalo de nuevo.'**
  String get trabajoNoGuardadoRed;

  /// No description provided for @trabajoNoGuardadoEspacio.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar en este teléfono. Revisa el espacio disponible.'**
  String get trabajoNoGuardadoEspacio;

  /// No description provided for @tituloBreve.
  ///
  /// In es, this message translates to:
  /// **'Título breve'**
  String get tituloBreve;

  /// No description provided for @tituloBreveEjemplo.
  ///
  /// In es, this message translates to:
  /// **'Ej.: Boda en jardín, 120 invitados'**
  String get tituloBreveEjemplo;

  /// No description provided for @categoriaEjemplo.
  ///
  /// In es, this message translates to:
  /// **'Ej.: Bodas'**
  String get categoriaEjemplo;

  /// No description provided for @fechaEventoOpcional.
  ///
  /// In es, this message translates to:
  /// **'Fecha del evento (opcional)'**
  String get fechaEventoOpcional;

  /// No description provided for @elegirFecha.
  ///
  /// In es, this message translates to:
  /// **'Elegir fecha'**
  String get elegirFecha;

  /// No description provided for @quitarFecha.
  ///
  /// In es, this message translates to:
  /// **'Quitar fecha'**
  String get quitarFecha;

  /// No description provided for @editarTrabajo.
  ///
  /// In es, this message translates to:
  /// **'Editar trabajo'**
  String get editarTrabajo;

  /// No description provided for @nuevoTrabajo.
  ///
  /// In es, this message translates to:
  /// **'Nuevo trabajo'**
  String get nuevoTrabajo;

  /// No description provided for @elegirFotoEvento.
  ///
  /// In es, this message translates to:
  /// **'Elegir foto del evento'**
  String get elegirFotoEvento;

  /// No description provided for @elegirFotoTrabajo.
  ///
  /// In es, this message translates to:
  /// **'Elegir foto del trabajo'**
  String get elegirFotoTrabajo;

  /// No description provided for @noProductosActivos.
  ///
  /// In es, this message translates to:
  /// **'No tienes productos activos. Agrega o activa artículos en Catálogo para crear el PDF.'**
  String get noProductosActivos;

  /// No description provided for @marcaUnProducto.
  ///
  /// In es, this message translates to:
  /// **'Marca al menos un producto para crear el catálogo.'**
  String get marcaUnProducto;

  /// No description provided for @catalogoNoGenerado.
  ///
  /// In es, this message translates to:
  /// **'No se pudo generar el catálogo. Intenta de nuevo.'**
  String get catalogoNoGenerado;

  /// No description provided for @catalogoPdf.
  ///
  /// In es, this message translates to:
  /// **'Catálogo PDF'**
  String get catalogoPdf;

  /// No description provided for @productos.
  ///
  /// In es, this message translates to:
  /// **'Productos'**
  String get productos;

  /// No description provided for @todoCatalogo.
  ///
  /// In es, this message translates to:
  /// **'Todo el catálogo'**
  String get todoCatalogo;

  /// No description provided for @seleccion.
  ///
  /// In es, this message translates to:
  /// **'Selección'**
  String get seleccion;

  /// No description provided for @productosMarcados.
  ///
  /// In es, this message translates to:
  /// **'{marcados} de {total} productos marcados.'**
  String productosMarcados(String marcados, String total);

  /// No description provided for @incluyeProductos.
  ///
  /// In es, this message translates to:
  /// **'Incluye tus {total} productos activos.'**
  String incluyeProductos(String total);

  /// No description provided for @mostrarPrecios.
  ///
  /// In es, this message translates to:
  /// **'Mostrar precios'**
  String get mostrarPrecios;

  /// No description provided for @preciosAyuda.
  ///
  /// In es, this message translates to:
  /// **'Se leen del catálogo al generar el PDF.'**
  String get preciosAyuda;

  /// No description provided for @incluirPortafolio.
  ///
  /// In es, this message translates to:
  /// **'Incluir trabajos del Portafolio'**
  String get incluirPortafolio;

  /// No description provided for @incluirUnTrabajo.
  ///
  /// In es, this message translates to:
  /// **'Agrega la sección \"Trabajos realizados\" con tu trabajo.'**
  String get incluirUnTrabajo;

  /// No description provided for @incluirTrabajos.
  ///
  /// In es, this message translates to:
  /// **'Agrega la sección \"Trabajos realizados\" con tus {cantidad} trabajos (en tu orden).'**
  String incluirTrabajos(String cantidad);

  /// No description provided for @incluirPrimerosTrabajos.
  ///
  /// In es, this message translates to:
  /// **'Agrega la sección \"Trabajos realizados\" con tus {cantidad} primeros trabajos (en tu orden).'**
  String incluirPrimerosTrabajos(String cantidad);

  /// No description provided for @tituloPortada.
  ///
  /// In es, this message translates to:
  /// **'Título de portada (opcional)'**
  String get tituloPortada;

  /// No description provided for @tituloPortadaEjemplo.
  ///
  /// In es, this message translates to:
  /// **'Ej.: Propuesta para Boda'**
  String get tituloPortadaEjemplo;

  /// No description provided for @siVacio.
  ///
  /// In es, this message translates to:
  /// **'Si lo dejas vacío: \"{texto}\".'**
  String siVacio(String texto);

  /// No description provided for @plantilla.
  ///
  /// In es, this message translates to:
  /// **'Plantilla'**
  String get plantilla;

  /// No description provided for @vistaPrevia.
  ///
  /// In es, this message translates to:
  /// **'Vista previa'**
  String get vistaPrevia;

  /// No description provided for @compartir.
  ///
  /// In es, this message translates to:
  /// **'Compartir'**
  String get compartir;

  /// No description provided for @quitarTodos.
  ///
  /// In es, this message translates to:
  /// **'Quitar todos'**
  String get quitarTodos;

  /// No description provided for @marcarTodos.
  ///
  /// In es, this message translates to:
  /// **'Marcar todos'**
  String get marcarTodos;

  /// No description provided for @plantillaMenta.
  ///
  /// In es, this message translates to:
  /// **'Editorial Menta'**
  String get plantillaMenta;

  /// No description provided for @plantillaMentaDetalle.
  ///
  /// In es, this message translates to:
  /// **'Limpia y moderna: tarjetas en 2 columnas.'**
  String get plantillaMentaDetalle;

  /// No description provided for @plantillaGala.
  ///
  /// In es, this message translates to:
  /// **'Gala Nocturna'**
  String get plantillaGala;

  /// No description provided for @plantillaGalaDetalle.
  ///
  /// In es, this message translates to:
  /// **'Elegante, en Azul noche con bordes finos. Ideal para bodas.'**
  String get plantillaGalaDetalle;

  /// No description provided for @plantillaFestiva.
  ///
  /// In es, this message translates to:
  /// **'Festiva Coral'**
  String get plantillaFestiva;

  /// No description provided for @plantillaFestivaDetalle.
  ///
  /// In es, this message translates to:
  /// **'Cálida y vibrante. Ideal para pastelería y fiestas.'**
  String get plantillaFestivaDetalle;

  /// No description provided for @plantillaTemporada.
  ///
  /// In es, this message translates to:
  /// **'Temporada y Festividades'**
  String get plantillaTemporada;

  /// No description provided for @plantillaTemporadaDetalle.
  ///
  /// In es, this message translates to:
  /// **'Motivos de la temporada activa (copos, corazones o flores) en la paleta oficial.'**
  String get plantillaTemporadaDetalle;

  /// No description provided for @maxFotosFlyer.
  ///
  /// In es, this message translates to:
  /// **'Puedes elegir hasta {maximo} fotos.'**
  String maxFotosFlyer(String maximo);

  /// No description provided for @fotoNoCarga.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar \"{foto}\". Revisa tu conexión e intenta de nuevo.'**
  String fotoNoCarga(String foto);

  /// No description provided for @fechasAviso.
  ///
  /// In es, this message translates to:
  /// **'Fechas del aviso'**
  String get fechasAviso;

  /// No description provided for @cargandoFotos.
  ///
  /// In es, this message translates to:
  /// **'Cargando fotos…'**
  String get cargandoFotos;

  /// No description provided for @imagenNoCreada.
  ///
  /// In es, this message translates to:
  /// **'No se pudo crear la imagen. Intenta de nuevo.'**
  String get imagenNoCreada;

  /// No description provided for @flyerPublicitario.
  ///
  /// In es, this message translates to:
  /// **'Flyer publicitario'**
  String get flyerPublicitario;

  /// No description provided for @sugeridaTemporada.
  ///
  /// In es, this message translates to:
  /// **'Sugerida (★) según la temporada activa.'**
  String get sugeridaTemporada;

  /// No description provided for @sugeridaRubro.
  ///
  /// In es, this message translates to:
  /// **'Sugerida (★) según tu rubro.'**
  String get sugeridaRubro;

  /// No description provided for @tipoAnuncio.
  ///
  /// In es, this message translates to:
  /// **'Tipo de anuncio'**
  String get tipoAnuncio;

  /// No description provided for @anuncioAgenda.
  ///
  /// In es, this message translates to:
  /// **'Agenda abierta'**
  String get anuncioAgenda;

  /// No description provided for @anuncioPromocion.
  ///
  /// In es, this message translates to:
  /// **'Promoción'**
  String get anuncioPromocion;

  /// No description provided for @anuncioAviso.
  ///
  /// In es, this message translates to:
  /// **'Aviso importante'**
  String get anuncioAviso;

  /// No description provided for @elegirFechasAviso.
  ///
  /// In es, this message translates to:
  /// **'Elegir fechas del aviso'**
  String get elegirFechasAviso;

  /// No description provided for @esloganOpcional.
  ///
  /// In es, this message translates to:
  /// **'Eslogan corto (opcional)'**
  String get esloganOpcional;

  /// No description provided for @esloganEjemplo.
  ///
  /// In es, this message translates to:
  /// **'Ej.: Endulzamos tus mejores momentos'**
  String get esloganEjemplo;

  /// No description provided for @fotosDe.
  ///
  /// In es, this message translates to:
  /// **'Fotos ({cantidad} de {maximo})'**
  String fotosDe(String cantidad, String maximo);

  /// No description provided for @compartirImagenEstados.
  ///
  /// In es, this message translates to:
  /// **'Compartir imagen (WhatsApp o Estados)'**
  String get compartirImagenEstados;

  /// No description provided for @sinFotosFlyer.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay fotos para el flyer. Agrega fotos a tus productos o guarda trabajos en tu Portafolio.'**
  String get sinFotosFlyer;

  /// No description provided for @eligeUnaFoto.
  ///
  /// In es, this message translates to:
  /// **'Elige al menos 1 foto.'**
  String get eligeUnaFoto;

  /// No description provided for @eligeFechasAviso.
  ///
  /// In es, this message translates to:
  /// **'Elige las fechas del aviso.'**
  String get eligeFechasAviso;

  /// No description provided for @fechaFinalAnterior.
  ///
  /// In es, this message translates to:
  /// **'La fecha final no puede ser anterior a la inicial.'**
  String get fechaFinalAnterior;

  /// No description provided for @grupoPortafolio.
  ///
  /// In es, this message translates to:
  /// **'Portafolio (trabajos realizados)'**
  String get grupoPortafolio;

  /// No description provided for @tarjetasParaEstados.
  ///
  /// In es, this message translates to:
  /// **'Tarjetas para Estados'**
  String get tarjetasParaEstados;

  /// No description provided for @maxProductosTarjeta.
  ///
  /// In es, this message translates to:
  /// **'Puedes elegir hasta {maximo} productos.'**
  String maxProductosTarjeta(String maximo);

  /// No description provided for @tarjetaHoyTitulo.
  ///
  /// In es, this message translates to:
  /// **'Ya generaste una tarjeta hoy'**
  String get tarjetaHoyTitulo;

  /// No description provided for @tarjetaHoyDetalle.
  ///
  /// In es, this message translates to:
  /// **'Publicar varios Estados seguidos cansa a tus clientes. Te sugerimos espaciarlos. ¿Quieres compartir esta de todos modos?'**
  String get tarjetaHoyDetalle;

  /// No description provided for @mejorDespues.
  ///
  /// In es, this message translates to:
  /// **'Mejor después'**
  String get mejorDespues;

  /// No description provided for @compartirIgual.
  ///
  /// In es, this message translates to:
  /// **'Compartir igual'**
  String get compartirIgual;

  /// No description provided for @queAnunciar.
  ///
  /// In es, this message translates to:
  /// **'¿Qué quieres anunciar?'**
  String get queAnunciar;

  /// No description provided for @tarjetaNoDisponible.
  ///
  /// In es, this message translates to:
  /// **'Fechas no disponibles'**
  String get tarjetaNoDisponible;

  /// No description provided for @tarjetaUltimosCupos.
  ///
  /// In es, this message translates to:
  /// **'Últimos cupos'**
  String get tarjetaUltimosCupos;

  /// No description provided for @tarjetaSemana.
  ///
  /// In es, this message translates to:
  /// **'Paquetes de la semana'**
  String get tarjetaSemana;

  /// No description provided for @plantillaMentaCorta.
  ///
  /// In es, this message translates to:
  /// **'Menta'**
  String get plantillaMentaCorta;

  /// No description provided for @plantillaNoche.
  ///
  /// In es, this message translates to:
  /// **'Noche'**
  String get plantillaNoche;

  /// No description provided for @plantillaLila.
  ///
  /// In es, this message translates to:
  /// **'Lila'**
  String get plantillaLila;

  /// No description provided for @compartirEstados.
  ///
  /// In es, this message translates to:
  /// **'Compartir en Estados'**
  String get compartirEstados;

  /// No description provided for @datosRojos.
  ///
  /// In es, this message translates to:
  /// **'Se toman los días en Rojo de tu Agenda (próximos {dias} días). Para cambiarlos, gestiona tus reservas en la Agenda.'**
  String datosRojos(String dias);

  /// No description provided for @datosAmarillos.
  ///
  /// In es, this message translates to:
  /// **'Se toman los días en Amarillo (casi llenos) y Rojo (agotados) de tu Agenda, próximos {dias} días.'**
  String datosAmarillos(String dias);

  /// No description provided for @productosPaquetes.
  ///
  /// In es, this message translates to:
  /// **'Productos y paquetes ({cantidad} de {maximo})'**
  String productosPaquetes(String cantidad, String maximo);

  /// No description provided for @sinProductosActivos.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes productos activos en tu catálogo.'**
  String get sinProductosActivos;

  /// No description provided for @sinFechasBloqueadas.
  ///
  /// In es, this message translates to:
  /// **'No tienes fechas bloqueadas en los próximos {dias} días.'**
  String sinFechasBloqueadas(String dias);

  /// No description provided for @sinFechasCasiLlenas.
  ///
  /// In es, this message translates to:
  /// **'No hay fechas casi llenas en los próximos {dias} días.'**
  String sinFechasCasiLlenas(String dias);

  /// No description provided for @eligeUnProducto.
  ///
  /// In es, this message translates to:
  /// **'Elige al menos 1 producto o paquete activo.'**
  String get eligeUnProducto;

  /// No description provided for @logoDe.
  ///
  /// In es, this message translates to:
  /// **'Logo de {negocio}'**
  String logoDe(String negocio);

  /// No description provided for @capacidadStock.
  ///
  /// In es, this message translates to:
  /// **'Stock: {cantidad} u.'**
  String capacidadStock(String cantidad);

  /// No description provided for @capacidadProduccion.
  ///
  /// In es, this message translates to:
  /// **'Usa el cupo diario de producción'**
  String get capacidadProduccion;

  /// No description provided for @maquetaNoAbreGuardado.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron abrir tus recortes, piezas y plantillas. Revisa tu conexión.'**
  String get maquetaNoAbreGuardado;

  /// No description provided for @maquetaNoAbreCamara.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir la cámara. Revisa los permisos de la app.'**
  String get maquetaNoAbreCamara;

  /// No description provided for @maquetaNoAbreGaleria.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir la galería. Revisa los permisos de la app.'**
  String get maquetaNoAbreGaleria;

  /// No description provided for @maquetaElegirGaleria.
  ///
  /// In es, this message translates to:
  /// **'Elegir de la galería'**
  String get maquetaElegirGaleria;

  /// No description provided for @maquetaTomarFoto.
  ///
  /// In es, this message translates to:
  /// **'Tomar una foto'**
  String get maquetaTomarFoto;

  /// No description provided for @maquetaDelCatalogo.
  ///
  /// In es, this message translates to:
  /// **'Del Catálogo'**
  String get maquetaDelCatalogo;

  /// No description provided for @maquetaFondosSubidos.
  ///
  /// In es, this message translates to:
  /// **'Fotos de espacios que ya subiste'**
  String get maquetaFondosSubidos;

  /// No description provided for @maquetaFotoGuardada.
  ///
  /// In es, this message translates to:
  /// **'1 foto guardada'**
  String get maquetaFotoGuardada;

  /// No description provided for @maquetaFotosGuardadas.
  ///
  /// In es, this message translates to:
  /// **'{cantidad} fotos guardadas'**
  String maquetaFotosGuardadas(String cantidad);

  /// No description provided for @maquetaPatioEjemplo.
  ///
  /// In es, this message translates to:
  /// **'Usar el patio de ejemplo'**
  String get maquetaPatioEjemplo;

  /// No description provided for @maquetaNoGuardaFondo.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar la foto del espacio para otras maquetas.'**
  String get maquetaNoGuardaFondo;

  /// No description provided for @maquetaNoGuardaRecorte.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar el recorte.'**
  String get maquetaNoGuardaRecorte;

  /// No description provided for @maquetaRecorteGuardado.
  ///
  /// In es, this message translates to:
  /// **'Recorte guardado para {articulo}.'**
  String maquetaRecorteGuardado(String articulo);

  /// No description provided for @maquetaRecortarCatalogo.
  ///
  /// In es, this message translates to:
  /// **'Recortar la foto del catálogo'**
  String get maquetaRecortarCatalogo;

  /// No description provided for @maquetaQuitaFondoBorrador.
  ///
  /// In es, this message translates to:
  /// **'Quita el fondo con el borrador'**
  String get maquetaQuitaFondoBorrador;

  /// No description provided for @maquetaRecortarGaleria.
  ///
  /// In es, this message translates to:
  /// **'Recortar una foto de la galería'**
  String get maquetaRecortarGaleria;

  /// No description provided for @maquetaFotoYRecortar.
  ///
  /// In es, this message translates to:
  /// **'Tomar una foto y recortarla'**
  String get maquetaFotoYRecortar;

  /// No description provided for @maquetaQuitarRecorte.
  ///
  /// In es, this message translates to:
  /// **'Quitar el recorte'**
  String get maquetaQuitarRecorte;

  /// No description provided for @maquetaVuelveFoto.
  ///
  /// In es, this message translates to:
  /// **'Vuelve a la foto o al dibujo'**
  String get maquetaVuelveFoto;

  /// No description provided for @maquetaNoQuitaRecorte.
  ///
  /// In es, this message translates to:
  /// **'No se pudo quitar el recorte.'**
  String get maquetaNoQuitaRecorte;

  /// No description provided for @maquetaEditarPieza.
  ///
  /// In es, this message translates to:
  /// **'Editar precio y nombre'**
  String get maquetaEditarPieza;

  /// No description provided for @maquetaPiezaNuevaDe.
  ///
  /// In es, this message translates to:
  /// **'pieza nueva: {categoria}'**
  String maquetaPiezaNuevaDe(String categoria);

  /// No description provided for @maquetaConTope.
  ///
  /// In es, this message translates to:
  /// **', tope {tope}'**
  String maquetaConTope(String tope);

  /// No description provided for @maquetaBasadaEn.
  ///
  /// In es, this message translates to:
  /// **'basada en {articulo}'**
  String maquetaBasadaEn(String articulo);

  /// No description provided for @maquetaBorrarPieza.
  ///
  /// In es, this message translates to:
  /// **'Borrar pieza'**
  String get maquetaBorrarPieza;

  /// No description provided for @maquetaBorrarPiezaDetalle.
  ///
  /// In es, this message translates to:
  /// **'Se quita de este teléfono y del lienzo'**
  String get maquetaBorrarPiezaDetalle;

  /// No description provided for @maquetaBorrarPregunta.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar \"{nombre}\"?'**
  String maquetaBorrarPregunta(String nombre);

  /// No description provided for @maquetaBorrarPiezaAviso.
  ///
  /// In es, this message translates to:
  /// **'Se borra de este teléfono y sus unidades salen del lienzo. Tu catálogo no cambia.'**
  String get maquetaBorrarPiezaAviso;

  /// No description provided for @maquetaBorrar.
  ///
  /// In es, this message translates to:
  /// **'Borrar'**
  String get maquetaBorrar;

  /// No description provided for @maquetaNoGuardaPieza.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar la pieza.'**
  String get maquetaNoGuardaPieza;

  /// No description provided for @maquetaNoBorraPieza.
  ///
  /// In es, this message translates to:
  /// **'No se pudo borrar la pieza.'**
  String get maquetaNoBorraPieza;

  /// No description provided for @maquetaNuevaPieza.
  ///
  /// In es, this message translates to:
  /// **'Nueva pieza'**
  String get maquetaNuevaPieza;

  /// No description provided for @maquetaPiezaGuardada.
  ///
  /// In es, this message translates to:
  /// **'Pieza guardada en Mis piezas: {nombre}, {precio}.'**
  String maquetaPiezaGuardada(String nombre, String precio);

  /// No description provided for @maquetaTusArticulos.
  ///
  /// In es, this message translates to:
  /// **'Tus artículos con sus fotos y recortes'**
  String get maquetaTusArticulos;

  /// No description provided for @maquetaNuevaPiezaPrecio.
  ///
  /// In es, this message translates to:
  /// **'Nueva pieza con tu precio para la cotización'**
  String get maquetaNuevaPiezaPrecio;

  /// No description provided for @maquetaNoGuardaPlantillas.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron guardar las plantillas.'**
  String get maquetaNoGuardaPlantillas;

  /// No description provided for @maquetaAgregaAntesGuardar.
  ///
  /// In es, this message translates to:
  /// **'Agrega al menos un artículo antes de guardar.'**
  String get maquetaAgregaAntesGuardar;

  /// No description provided for @maquetaPlantillaGuardada.
  ///
  /// In es, this message translates to:
  /// **'Plantilla guardada: {nombre}. La encuentras en Mis plantillas.'**
  String maquetaPlantillaGuardada(String nombre);

  /// No description provided for @maquetaOmitidoUno.
  ///
  /// In es, this message translates to:
  /// **'Se omitieron 1 artículo de \"{plantilla}\": ya no están en el catálogo o no hay unidades ese día.'**
  String maquetaOmitidoUno(String plantilla);

  /// No description provided for @maquetaOmitidos.
  ///
  /// In es, this message translates to:
  /// **'Se omitieron {cantidad} artículos de \"{plantilla}\": ya no están en el catálogo o no hay unidades ese día.'**
  String maquetaOmitidos(String cantidad, String plantilla);

  /// No description provided for @maquetaBorraEnWeb.
  ///
  /// In es, this message translates to:
  /// **'Se borra en el teléfono y en la web.'**
  String get maquetaBorraEnWeb;

  /// No description provided for @maquetaBorraSoloTelefono.
  ///
  /// In es, this message translates to:
  /// **'Se borra solo de este teléfono.'**
  String get maquetaBorraSoloTelefono;

  /// No description provided for @maquetaAgregaAntesExportar.
  ///
  /// In es, this message translates to:
  /// **'Agrega artículos al lienzo antes de exportar.'**
  String get maquetaAgregaAntesExportar;

  /// No description provided for @maquetaNoGeneraImagen.
  ///
  /// In es, this message translates to:
  /// **'No se pudo generar la imagen. Inténtalo de nuevo.'**
  String get maquetaNoGeneraImagen;

  /// No description provided for @maquetaAgregaAntesCotizar.
  ///
  /// In es, this message translates to:
  /// **'Agrega artículos al lienzo para armar la cotización.'**
  String get maquetaAgregaAntesCotizar;

  /// No description provided for @maquetaVaciarPregunta.
  ///
  /// In es, this message translates to:
  /// **'¿Vaciar el lienzo?'**
  String get maquetaVaciarPregunta;

  /// No description provided for @maquetaVaciarDetalle.
  ///
  /// In es, this message translates to:
  /// **'Se quitan todos los artículos colocados. Tus plantillas y recortes se conservan.'**
  String get maquetaVaciarDetalle;

  /// No description provided for @maquetaVaciar.
  ///
  /// In es, this message translates to:
  /// **'Vaciar'**
  String get maquetaVaciar;

  /// No description provided for @maquetaModoRapidoActivo.
  ///
  /// In es, this message translates to:
  /// **'Modo rápido activo: volver a las fotos'**
  String get maquetaModoRapidoActivo;

  /// No description provided for @maquetaModoRapido.
  ///
  /// In es, this message translates to:
  /// **'Modo rápido: boceto solo con dibujos'**
  String get maquetaModoRapido;

  /// No description provided for @maquetaModoRapidoAviso.
  ///
  /// In es, this message translates to:
  /// **'Modo rápido: todo se dibuja sin fotos.'**
  String get maquetaModoRapidoAviso;

  /// No description provided for @maquetaFotosAviso.
  ///
  /// In es, this message translates to:
  /// **'Se muestran tus recortes y fotos.'**
  String get maquetaFotosAviso;

  /// No description provided for @maquetaPresupuestoCliente.
  ///
  /// In es, this message translates to:
  /// **'Presupuesto del cliente'**
  String get maquetaPresupuestoCliente;

  /// No description provided for @maquetaVaciarLienzo.
  ///
  /// In es, this message translates to:
  /// **'Vaciar el lienzo'**
  String get maquetaVaciarLienzo;

  /// No description provided for @maquetaAgotado.
  ///
  /// In es, this message translates to:
  /// **'Stock agotado: no puedes añadir más unidades de {nombre} (máximo disponible: {maximo}).'**
  String maquetaAgotado(String nombre, String maximo);

  /// No description provided for @maquetaProduccionLlena.
  ///
  /// In es, this message translates to:
  /// **'Límite de producción alcanzado ese día: ya hay {pedidos} de {limite} pedidos.'**
  String maquetaProduccionLlena(String pedidos, String limite);

  /// No description provided for @maquetaNombrePiezaVacio.
  ///
  /// In es, this message translates to:
  /// **'Escribe el nombre de la pieza.'**
  String get maquetaNombrePiezaVacio;

  /// No description provided for @maquetaNombrePiezaLargo.
  ///
  /// In es, this message translates to:
  /// **'El nombre admite hasta {maximo} caracteres.'**
  String maquetaNombrePiezaLargo(String maximo);

  /// No description provided for @maquetaCategoriaPieza.
  ///
  /// In es, this message translates to:
  /// **'Elige la categoría de la pieza.'**
  String get maquetaCategoriaPieza;

  /// No description provided for @maquetaPrecioPieza.
  ///
  /// In es, this message translates to:
  /// **'Escribe el precio de la pieza (mayor que 0).'**
  String get maquetaPrecioPieza;

  /// No description provided for @maquetaTopePieza.
  ///
  /// In es, this message translates to:
  /// **'Escribe una cantidad entera de 1 a {maximo}, o déjalo vacío.'**
  String maquetaTopePieza(String maximo);

  /// No description provided for @maquetaTodas.
  ///
  /// In es, this message translates to:
  /// **'Todas'**
  String get maquetaTodas;

  /// No description provided for @maquetaMisPiezas.
  ///
  /// In es, this message translates to:
  /// **'Mis piezas'**
  String get maquetaMisPiezas;

  /// No description provided for @maquetaArticulos.
  ///
  /// In es, this message translates to:
  /// **'Artículos'**
  String get maquetaArticulos;

  /// No description provided for @maquetaGuardarPlantilla.
  ///
  /// In es, this message translates to:
  /// **'Guardar plantilla'**
  String get maquetaGuardarPlantilla;

  /// No description provided for @maquetaExportarWhatsapp.
  ///
  /// In es, this message translates to:
  /// **'Exportar'**
  String get maquetaExportarWhatsapp;

  /// No description provided for @maquetaAnadirCotizacion.
  ///
  /// In es, this message translates to:
  /// **'Añadir a Cotización'**
  String get maquetaAnadirCotizacion;

  /// No description provided for @maquetaDiaLlenoDe.
  ///
  /// In es, this message translates to:
  /// **'{articulo}, día lleno'**
  String maquetaDiaLlenoDe(String articulo);

  /// No description provided for @maquetaAgotadoDe.
  ///
  /// In es, this message translates to:
  /// **'{articulo}, agotado'**
  String maquetaAgotadoDe(String articulo);

  /// No description provided for @maquetaColocar.
  ///
  /// In es, this message translates to:
  /// **'Colocar {articulo}, {precio}'**
  String maquetaColocar(String articulo, String precio);

  /// No description provided for @maquetaQuedan.
  ///
  /// In es, this message translates to:
  /// **', quedan {cantidad}'**
  String maquetaQuedan(String cantidad);

  /// No description provided for @maquetaPrecioPropio.
  ///
  /// In es, this message translates to:
  /// **'Precio propio'**
  String get maquetaPrecioPropio;

  /// No description provided for @maquetaConRecorte.
  ///
  /// In es, this message translates to:
  /// **'Con recorte'**
  String get maquetaConRecorte;

  /// No description provided for @maquetaDiaLleno.
  ///
  /// In es, this message translates to:
  /// **'Día lleno'**
  String get maquetaDiaLleno;

  /// No description provided for @maquetaAgotadoEtiqueta.
  ///
  /// In es, this message translates to:
  /// **'Agotado'**
  String get maquetaAgotadoEtiqueta;

  /// No description provided for @maquetaDisponible.
  ///
  /// In es, this message translates to:
  /// **'Disp: {cantidad}'**
  String maquetaDisponible(String cantidad);

  /// No description provided for @maquetaAgregarAyuda.
  ///
  /// In es, this message translates to:
  /// **'Agregar: del catálogo, de la galería o con la cámara'**
  String get maquetaAgregarAyuda;

  /// No description provided for @maquetaAgregar.
  ///
  /// In es, this message translates to:
  /// **'+ Agregar'**
  String get maquetaAgregar;

  /// No description provided for @maquetaSinArticulos.
  ///
  /// In es, this message translates to:
  /// **'No hay artículos activos aquí. Créalos en la pestaña Catálogo y aparecerán en la maqueta.'**
  String get maquetaSinArticulos;

  /// No description provided for @maquetaElegirArticulo.
  ///
  /// In es, this message translates to:
  /// **'Elige el artículo del Inventario.'**
  String get maquetaElegirArticulo;

  /// No description provided for @maquetaGuardarPieza.
  ///
  /// In es, this message translates to:
  /// **'Guardar pieza'**
  String get maquetaGuardarPieza;

  /// No description provided for @maquetaEditarPiezaTitulo.
  ///
  /// In es, this message translates to:
  /// **'Editar pieza'**
  String get maquetaEditarPiezaTitulo;

  /// No description provided for @maquetaPiezaNueva.
  ///
  /// In es, this message translates to:
  /// **'Pieza nueva'**
  String get maquetaPiezaNueva;

  /// No description provided for @maquetaBasarArticulo.
  ///
  /// In es, this message translates to:
  /// **'Basar en artículo'**
  String get maquetaBasarArticulo;

  /// No description provided for @maquetaPiezaNuevaAyuda.
  ///
  /// In es, this message translates to:
  /// **'Para un producto que aún no está en tu Inventario. No descuenta stock.'**
  String get maquetaPiezaNuevaAyuda;

  /// No description provided for @maquetaBasadaAyuda.
  ///
  /// In es, this message translates to:
  /// **'Usa las unidades disponibles de ese artículo. Su precio en el catálogo no cambia.'**
  String get maquetaBasadaAyuda;

  /// No description provided for @maquetaCategoria.
  ///
  /// In es, this message translates to:
  /// **'Categoría'**
  String get maquetaCategoria;

  /// No description provided for @maquetaArticuloInventario.
  ///
  /// In es, this message translates to:
  /// **'Artículo del Inventario'**
  String get maquetaArticuloInventario;

  /// No description provided for @maquetaNombre.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get maquetaNombre;

  /// No description provided for @maquetaNombreOpcional.
  ///
  /// In es, this message translates to:
  /// **'Nombre (opcional)'**
  String get maquetaNombreOpcional;

  /// No description provided for @maquetaEjemploNombre.
  ///
  /// In es, this message translates to:
  /// **'Ej.: Empanadas'**
  String get maquetaEjemploNombre;

  /// No description provided for @maquetaPrecioCotizacion.
  ///
  /// In es, this message translates to:
  /// **'Precio para la cotización'**
  String get maquetaPrecioCotizacion;

  /// No description provided for @maquetaBorrarPrecio.
  ///
  /// In es, this message translates to:
  /// **'Borrar el precio'**
  String get maquetaBorrarPrecio;

  /// No description provided for @maquetaTope.
  ///
  /// In es, this message translates to:
  /// **'Cantidad disponible / Tope (opcional)'**
  String get maquetaTope;

  /// No description provided for @maquetaTopeVacio.
  ///
  /// In es, this message translates to:
  /// **'Vacío = sin límite'**
  String get maquetaTopeVacio;

  /// No description provided for @maquetaTopeAyuda.
  ///
  /// In es, this message translates to:
  /// **'Ej.: 50. Al llegar a esa cantidad se muestra \"Agotado\".'**
  String get maquetaTopeAyuda;

  /// No description provided for @maquetaUsarPrecioCatalogo.
  ///
  /// In es, this message translates to:
  /// **'Usar el precio del catálogo ({precio})'**
  String maquetaUsarPrecioCatalogo(String precio);

  /// No description provided for @maquetaPresupuestoVacio.
  ///
  /// In es, this message translates to:
  /// **'Escribe el presupuesto total del cliente.'**
  String get maquetaPresupuestoVacio;

  /// No description provided for @maquetaEnvioVacio.
  ///
  /// In es, this message translates to:
  /// **'Escribe el costo de envío y montaje (puede ser 0).'**
  String get maquetaEnvioVacio;

  /// No description provided for @maquetaEnvioMayor.
  ///
  /// In es, this message translates to:
  /// **'El envío y montaje debe ser menor que el presupuesto.'**
  String get maquetaEnvioMayor;

  /// No description provided for @maquetaPresupuestoAyuda.
  ///
  /// In es, this message translates to:
  /// **'Reserva primero el envío y el montaje; lo que queda es tu tope para materiales.'**
  String get maquetaPresupuestoAyuda;

  /// No description provided for @maquetaPresupuestoTotal.
  ///
  /// In es, this message translates to:
  /// **'Presupuesto total del cliente'**
  String get maquetaPresupuestoTotal;

  /// No description provided for @maquetaEnvioCampo.
  ///
  /// In es, this message translates to:
  /// **'Envío / transporte y mano de obra / montaje'**
  String get maquetaEnvioCampo;

  /// No description provided for @maquetaTopeMateriales.
  ///
  /// In es, this message translates to:
  /// **'Tope disponible para materiales: {tope}\nYa usas {materiales} en el lienzo.'**
  String maquetaTopeMateriales(String tope, String materiales);

  /// No description provided for @maquetaGuardarPresupuesto.
  ///
  /// In es, this message translates to:
  /// **'Guardar presupuesto'**
  String get maquetaGuardarPresupuesto;

  /// Nombre sugerido de una plantilla nueva; el dueño puede cambiarlo.
  ///
  /// In es, this message translates to:
  /// **'Maqueta {numero}'**
  String maquetaNombrePorDefecto(String numero);

  /// No description provided for @maquetaMateriales.
  ///
  /// In es, this message translates to:
  /// **'Materiales ({cantidad})'**
  String maquetaMateriales(String cantidad);

  /// No description provided for @maquetaEnvioMontaje.
  ///
  /// In es, this message translates to:
  /// **'Envío y montaje'**
  String get maquetaEnvioMontaje;

  /// No description provided for @maquetaTotalIncluido.
  ///
  /// In es, this message translates to:
  /// **'Total todo incluido'**
  String get maquetaTotalIncluido;

  /// No description provided for @maquetaGuardaCuenta.
  ///
  /// In es, this message translates to:
  /// **'Se guarda en tu cuenta: la reutilizas en otras maquetas, en el teléfono y en la computadora.'**
  String get maquetaGuardaCuenta;

  /// No description provided for @maquetaGuardaTelefono.
  ///
  /// In es, this message translates to:
  /// **'Se guarda solo en este teléfono, para reutilizarla en otras maquetas.'**
  String get maquetaGuardaTelefono;

  /// No description provided for @recorteNoAbre.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir la imagen. Revisa tu conexión o prueba con otra foto.'**
  String get recorteNoAbre;

  /// No description provided for @recorteFondoQuitado.
  ///
  /// In es, this message translates to:
  /// **'Fondo quitado. Si quedó algo, sube la tolerancia o retoca con el borrador.'**
  String get recorteFondoQuitado;

  /// No description provided for @recorteSinFondoLiso.
  ///
  /// In es, this message translates to:
  /// **'No encontré un fondo liso en esta foto. Usa el borrador manual.'**
  String get recorteSinFondoLiso;

  /// No description provided for @recorteNoQuitaFondo.
  ///
  /// In es, this message translates to:
  /// **'No se pudo quitar el fondo. Usa el borrador manual.'**
  String get recorteNoQuitaFondo;

  /// No description provided for @recorteNadaVisible.
  ///
  /// In es, this message translates to:
  /// **'No quedó nada visible. Toca Restablecer o usa Restaurar.'**
  String get recorteNadaVisible;

  /// No description provided for @recorteNoGuarda.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar la imagen. Inténtalo de nuevo.'**
  String get recorteNoGuarda;

  /// No description provided for @recorteTitulo.
  ///
  /// In es, this message translates to:
  /// **'Recortar: {titulo}'**
  String recorteTitulo(String titulo);

  /// No description provided for @recorteRestablecer.
  ///
  /// In es, this message translates to:
  /// **'Restablecer'**
  String get recorteRestablecer;

  /// No description provided for @recorteGuardar.
  ///
  /// In es, this message translates to:
  /// **'Guardar recorte'**
  String get recorteGuardar;

  /// No description provided for @recorteQuitarFondo.
  ///
  /// In es, this message translates to:
  /// **'Quitar fondo automático'**
  String get recorteQuitarFondo;

  /// No description provided for @recorteTolerancia.
  ///
  /// In es, this message translates to:
  /// **'Tolerancia'**
  String get recorteTolerancia;

  /// No description provided for @recorteBorrar.
  ///
  /// In es, this message translates to:
  /// **'Borrar'**
  String get recorteBorrar;

  /// No description provided for @recorteRestaurar.
  ///
  /// In es, this message translates to:
  /// **'Restaurar'**
  String get recorteRestaurar;

  /// No description provided for @recorteDeshacer.
  ///
  /// In es, this message translates to:
  /// **'Deshacer el último trazo'**
  String get recorteDeshacer;

  /// No description provided for @recortePincel.
  ///
  /// In es, this message translates to:
  /// **'Pincel'**
  String get recortePincel;

  /// No description provided for @recorteAyuda.
  ///
  /// In es, this message translates to:
  /// **'Pasa el dedo sobre lo que sobra. Con Restaurar recuperas lo que borraste de más.'**
  String get recorteAyuda;

  /// No description provided for @maquetaHojaCatalogoAyuda.
  ///
  /// In es, this message translates to:
  /// **'Tus artículos, piezas y fotos ya subidas. Con las tijeras recortas la foto del catálogo.'**
  String get maquetaHojaCatalogoAyuda;

  /// No description provided for @maquetaHojaCatalogoVacia.
  ///
  /// In es, this message translates to:
  /// **'Todavía no tienes artículos activos. Créalos en la pestaña Catálogo.'**
  String get maquetaHojaCatalogoVacia;

  /// No description provided for @maquetaFondosGuardados.
  ///
  /// In es, this message translates to:
  /// **'Fotos de espacios guardadas'**
  String get maquetaFondosGuardados;

  /// No description provided for @maquetaFondosVacio.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay fotos de espacios. Las que subas desde la galería o la cámara se guardan aquí, solo en este teléfono.'**
  String get maquetaFondosVacio;

  /// No description provided for @maquetaEnvioCubreTodo.
  ///
  /// In es, this message translates to:
  /// **'El envío ya cubre todo el presupuesto'**
  String get maquetaEnvioCubreTodo;

  /// No description provided for @maquetaTePasas.
  ///
  /// In es, this message translates to:
  /// **'Te pasas por {monto}'**
  String maquetaTePasas(String monto);

  /// No description provided for @maquetaQuedanMonto.
  ///
  /// In es, this message translates to:
  /// **'Quedan {monto}'**
  String maquetaQuedanMonto(String monto);

  /// No description provided for @maquetaMedidorSemantica.
  ///
  /// In es, this message translates to:
  /// **'Material {materiales} de {tope}. Total {total} de {presupuesto}. Toca para editar el presupuesto.'**
  String maquetaMedidorSemantica(
    String materiales,
    String tope,
    String total,
    String presupuesto,
  );

  /// No description provided for @maquetaMaterial.
  ///
  /// In es, this message translates to:
  /// **'Material: '**
  String get maquetaMaterial;

  /// No description provided for @maquetaEnvioMontajeMedidor.
  ///
  /// In es, this message translates to:
  /// **'Envío/Montaje: {monto}'**
  String maquetaEnvioMontajeMedidor(String monto);

  /// No description provided for @maquetaTotalMayus.
  ///
  /// In es, this message translates to:
  /// **'TOTAL: '**
  String get maquetaTotalMayus;

  /// No description provided for @maquetaAyudaTelefono.
  ///
  /// In es, this message translates to:
  /// **'Toca un artículo de abajo para colocarlo. Arrástralo con un dedo; con dos dedos cambias su tamaño y lo giras.'**
  String get maquetaAyudaTelefono;

  /// No description provided for @maquetaAyudaWebDerecha.
  ///
  /// In es, this message translates to:
  /// **'Haz clic en un artículo de la derecha para colocarlo y arrástralo con el mouse. Al seleccionarlo, usa las manijas para girarlo o cambiar su tamaño.'**
  String get maquetaAyudaWebDerecha;

  /// No description provided for @maquetaAyudaWebAbajo.
  ///
  /// In es, this message translates to:
  /// **'Haz clic en un artículo de abajo para colocarlo y arrástralo con el mouse. Al seleccionarlo, usa las manijas para girarlo o cambiar su tamaño.'**
  String get maquetaAyudaWebAbajo;

  /// No description provided for @maquetaSubirFoto.
  ///
  /// In es, this message translates to:
  /// **'Subir Foto'**
  String get maquetaSubirFoto;

  /// No description provided for @maquetaCambiarFoto.
  ///
  /// In es, this message translates to:
  /// **'Cambiar Foto'**
  String get maquetaCambiarFoto;

  /// No description provided for @maquetaDuplicar.
  ///
  /// In es, this message translates to:
  /// **'Duplicar'**
  String get maquetaDuplicar;

  /// No description provided for @maquetaSinPlantillas.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes plantillas. Arma una maqueta en \"Mi espacio\" y toca \"Guardar plantilla\" para reutilizarla con otros clientes.'**
  String get maquetaSinPlantillas;

  /// No description provided for @maquetaTotalPlantilla.
  ///
  /// In es, this message translates to:
  /// **'Total: {monto}'**
  String maquetaTotalPlantilla(String monto);

  /// No description provided for @maquetaDesglosePlantilla.
  ///
  /// In es, this message translates to:
  /// **'{materiales} en artículos + {envio} de envío y montaje'**
  String maquetaDesglosePlantilla(String materiales, String envio);

  /// No description provided for @maquetaFaltan.
  ///
  /// In es, this message translates to:
  /// **'. {cantidad} ya no están en el catálogo.'**
  String maquetaFaltan(String cantidad);

  /// No description provided for @maquetaUsarPlantilla.
  ///
  /// In es, this message translates to:
  /// **'Usar plantilla'**
  String get maquetaUsarPlantilla;

  /// No description provided for @maquetaBorrarPlantilla.
  ///
  /// In es, this message translates to:
  /// **'Borrar plantilla'**
  String get maquetaBorrarPlantilla;

  /// No description provided for @maquetaMiEspacio.
  ///
  /// In es, this message translates to:
  /// **'Mi espacio'**
  String get maquetaMiEspacio;

  /// No description provided for @maquetaMisPlantillas.
  ///
  /// In es, this message translates to:
  /// **'Mis plantillas ({cantidad})'**
  String maquetaMisPlantillas(String cantidad);

  /// No description provided for @maquetaSinFecha.
  ///
  /// In es, this message translates to:
  /// **'Sin fecha: se usa el stock total'**
  String get maquetaSinFecha;

  /// No description provided for @maquetaElegirFecha.
  ///
  /// In es, this message translates to:
  /// **'Elegir la fecha del evento'**
  String get maquetaElegirFecha;

  /// No description provided for @maquetaProduccionDia.
  ///
  /// In es, this message translates to:
  /// **'Ese día ya hay {pedidos} de {limite} pedidos de producción.'**
  String maquetaProduccionDia(String pedidos, String limite);

  /// No description provided for @maquetaProduccionLlenaChip.
  ///
  /// In es, this message translates to:
  /// **'Producción llena'**
  String get maquetaProduccionLlenaChip;

  /// No description provided for @maquetaRotar.
  ///
  /// In es, this message translates to:
  /// **'Rotar'**
  String get maquetaRotar;

  /// No description provided for @maquetaCambiarTamano.
  ///
  /// In es, this message translates to:
  /// **'Cambiar tamaño'**
  String get maquetaCambiarTamano;

  /// No description provided for @authNombreVacio.
  ///
  /// In es, this message translates to:
  /// **'Escribe el nombre de tu negocio.'**
  String get authNombreVacio;

  /// No description provided for @authTelefonoVacio.
  ///
  /// In es, this message translates to:
  /// **'Escribe el teléfono de tu negocio.'**
  String get authTelefonoVacio;

  /// No description provided for @authCorreoVacio.
  ///
  /// In es, this message translates to:
  /// **'Escribe tu correo electrónico.'**
  String get authCorreoVacio;

  /// No description provided for @authCorreoInvalido.
  ///
  /// In es, this message translates to:
  /// **'Revisa el correo: debe tener un formato como nombre@dominio.com.'**
  String get authCorreoInvalido;

  /// No description provided for @authContrasenaVacia.
  ///
  /// In es, this message translates to:
  /// **'Escribe tu contraseña.'**
  String get authContrasenaVacia;

  /// No description provided for @authContrasenaCorta.
  ///
  /// In es, this message translates to:
  /// **'Usa al menos 8 caracteres.'**
  String get authContrasenaCorta;

  /// No description provided for @authCorreoRegistrado.
  ///
  /// In es, this message translates to:
  /// **'Escribe el correo con el que te registraste.'**
  String get authCorreoRegistrado;

  /// No description provided for @authCodigoVacio.
  ///
  /// In es, this message translates to:
  /// **'Escribe el código que te envió soporte.'**
  String get authCodigoVacio;

  /// No description provided for @authCodigoInvalido.
  ///
  /// In es, this message translates to:
  /// **'El código tiene 8 letras y números, como K7PM-3QXD.'**
  String get authCodigoInvalido;

  /// No description provided for @authNoCoinciden.
  ///
  /// In es, this message translates to:
  /// **'Las contraseñas no coinciden.'**
  String get authNoCoinciden;

  /// No description provided for @authDatoVacio.
  ///
  /// In es, this message translates to:
  /// **'Escribe el correo o el teléfono con que registraste tu negocio.'**
  String get authDatoVacio;

  /// No description provided for @authTelefonoInvalido.
  ///
  /// In es, this message translates to:
  /// **'Revisa el teléfono: usa solo dígitos, espacios, + o guiones.'**
  String get authTelefonoInvalido;

  /// No description provided for @authTipoAcceso.
  ///
  /// In es, this message translates to:
  /// **'Perdí acceso a mi cuenta/correo'**
  String get authTipoAcceso;

  /// No description provided for @authTipoUrgente.
  ///
  /// In es, this message translates to:
  /// **'Error urgente en evento de hoy'**
  String get authTipoUrgente;

  /// No description provided for @authRecuperacionNeutro.
  ///
  /// In es, this message translates to:
  /// **'Si el correo está registrado, te enviaremos un enlace para restablecer tu contraseña. Revisa también la carpeta de spam.'**
  String get authRecuperacionNeutro;

  /// No description provided for @authEscribeCorreoDesbloqueo.
  ///
  /// In es, this message translates to:
  /// **'Escribe tu correo para comprobar el desbloqueo.'**
  String get authEscribeCorreoDesbloqueo;

  /// No description provided for @authDesbloqueado.
  ///
  /// In es, this message translates to:
  /// **'Soporte desbloqueó tu acceso. Ya puedes intentarlo de nuevo.'**
  String get authDesbloqueado;

  /// No description provided for @authSinDesbloqueo.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay un desbloqueo para este correo. Si ya hablaste con soporte, espera un momento.'**
  String get authSinDesbloqueo;

  /// No description provided for @authNoComprobado.
  ///
  /// In es, this message translates to:
  /// **'No pudimos comprobarlo. Revisa tu conexión e inténtalo de nuevo.'**
  String get authNoComprobado;

  /// No description provided for @authQuedaUno.
  ///
  /// In es, this message translates to:
  /// **'Te queda 1 intento antes de un bloqueo de 15 minutos.'**
  String get authQuedaUno;

  /// No description provided for @authQuedan.
  ///
  /// In es, this message translates to:
  /// **'Te quedan {cantidad} intentos antes de un bloqueo de 15 minutos.'**
  String authQuedan(String cantidad);

  /// No description provided for @authCuentaCreada.
  ///
  /// In es, this message translates to:
  /// **'Cuenta creada. Inicia sesión.'**
  String get authCuentaCreada;

  /// No description provided for @authCreaCuenta.
  ///
  /// In es, this message translates to:
  /// **'Crea tu cuenta'**
  String get authCreaCuenta;

  /// No description provided for @authRecuperaContrasena.
  ///
  /// In es, this message translates to:
  /// **'Recupera tu contraseña'**
  String get authRecuperaContrasena;

  /// No description provided for @authIniciaSesion.
  ///
  /// In es, this message translates to:
  /// **'Inicia sesión'**
  String get authIniciaSesion;

  /// No description provided for @authDescRegistro.
  ///
  /// In es, this message translates to:
  /// **'Comienza con los datos de tu negocio.'**
  String get authDescRegistro;

  /// No description provided for @authDescRecuperacion.
  ///
  /// In es, this message translates to:
  /// **'Ingresa el correo asociado a tu cuenta.'**
  String get authDescRecuperacion;

  /// No description provided for @authDescInicio.
  ///
  /// In es, this message translates to:
  /// **'Ingresa con el correo de tu negocio.'**
  String get authDescInicio;

  /// No description provided for @authDescWeb.
  ///
  /// In es, this message translates to:
  /// **'Entra con la misma cuenta que usas en tu teléfono.'**
  String get authDescWeb;

  /// No description provided for @authCorreo.
  ///
  /// In es, this message translates to:
  /// **'Correo electrónico'**
  String get authCorreo;

  /// No description provided for @authOlvidaste.
  ///
  /// In es, this message translates to:
  /// **'¿Olvidaste tu contraseña?'**
  String get authOlvidaste;

  /// No description provided for @authContactarSoporte.
  ///
  /// In es, this message translates to:
  /// **'¿Perdiste acceso a tu correo o cuenta? Contactar soporte'**
  String get authContactarSoporte;

  /// No description provided for @authTengoCodigo.
  ///
  /// In es, this message translates to:
  /// **'Tengo un código de soporte'**
  String get authTengoCodigo;

  /// No description provided for @authAlMenos8.
  ///
  /// In es, this message translates to:
  /// **'Al menos 8 caracteres.'**
  String get authAlMenos8;

  /// No description provided for @authRecuperarWhatsapp.
  ///
  /// In es, this message translates to:
  /// **'No tengo acceso a mi correo (Recuperar por WhatsApp)'**
  String get authRecuperarWhatsapp;

  /// No description provided for @authBloqueo.
  ///
  /// In es, this message translates to:
  /// **'Por tu seguridad bloqueamos el ingreso tras varios intentos fallidos. Podrás intentarlo de nuevo en {tiempo}. Si olvidaste tu contraseña, puedes recuperarla.'**
  String authBloqueo(String tiempo);

  /// No description provided for @authYaDesbloquearon.
  ///
  /// In es, this message translates to:
  /// **'Ya me desbloquearon'**
  String get authYaDesbloquearon;

  /// No description provided for @authValidarRegistro.
  ///
  /// In es, this message translates to:
  /// **'Validar registro'**
  String get authValidarRegistro;

  /// No description provided for @authValidarCorreo.
  ///
  /// In es, this message translates to:
  /// **'Validar correo'**
  String get authValidarCorreo;

  /// No description provided for @authValidarAcceso.
  ///
  /// In es, this message translates to:
  /// **'Validar acceso'**
  String get authValidarAcceso;

  /// No description provided for @authSinRegistroWeb.
  ///
  /// In es, this message translates to:
  /// **'¿Aún no tienes cuenta? Créala en la app EventaFlex de tu teléfono.'**
  String get authSinRegistroWeb;

  /// No description provided for @authSinCuenta.
  ///
  /// In es, this message translates to:
  /// **'¿Aún no tienes cuenta?'**
  String get authSinCuenta;

  /// No description provided for @authCrearCuenta.
  ///
  /// In es, this message translates to:
  /// **'Crear cuenta'**
  String get authCrearCuenta;

  /// No description provided for @authVolverInicio.
  ///
  /// In es, this message translates to:
  /// **'Volver a iniciar sesión'**
  String get authVolverInicio;

  /// No description provided for @authIniciarSesion.
  ///
  /// In es, this message translates to:
  /// **'Iniciar sesión'**
  String get authIniciarSesion;

  /// No description provided for @authLeeAcepta.
  ///
  /// In es, this message translates to:
  /// **'Lee y acepta los documentos para crear tu cuenta.'**
  String get authLeeAcepta;

  /// No description provided for @authAceptoTerminos.
  ///
  /// In es, this message translates to:
  /// **'Acepto los Términos y Condiciones.'**
  String get authAceptoTerminos;

  /// No description provided for @authVerTerminos.
  ///
  /// In es, this message translates to:
  /// **'Ver Términos y Condiciones'**
  String get authVerTerminos;

  /// No description provided for @authAceptoPrivacidad.
  ///
  /// In es, this message translates to:
  /// **'Acepto la Política de Privacidad.'**
  String get authAceptoPrivacidad;

  /// No description provided for @authVerPrivacidad.
  ///
  /// In es, this message translates to:
  /// **'Ver Política de Privacidad'**
  String get authVerPrivacidad;

  /// No description provided for @authAceptoResponsable.
  ///
  /// In es, this message translates to:
  /// **'Acepto ser el Responsable del tratamiento de los datos de mis clientes (LOPDP).'**
  String get authAceptoResponsable;

  /// No description provided for @authMarcaTres.
  ///
  /// In es, this message translates to:
  /// **'Marca las tres casillas para continuar con el registro.'**
  String get authMarcaTres;

  /// No description provided for @authNoEnviaSolicitud.
  ///
  /// In es, this message translates to:
  /// **'No se pudo enviar la solicitud. {error}'**
  String authNoEnviaSolicitud(String error);

  /// No description provided for @authAyudaAcceso.
  ///
  /// In es, this message translates to:
  /// **'Ayuda de acceso'**
  String get authAyudaAcceso;

  /// No description provided for @authSolicitudEnviada.
  ///
  /// In es, this message translates to:
  /// **'Solicitud enviada'**
  String get authSolicitudEnviada;

  /// No description provided for @authAyudaDesc.
  ///
  /// In es, this message translates to:
  /// **'Escríbenos aunque no puedas iniciar sesión. Te responderemos por WhatsApp, teléfono o correo.'**
  String get authAyudaDesc;

  /// No description provided for @authEnviadaDesc.
  ///
  /// In es, this message translates to:
  /// **'Ya tenemos tu solicitud. Guarda la referencia por si nos escribes de nuevo.'**
  String get authEnviadaDesc;

  /// No description provided for @authCorreoRegistradoCampo.
  ///
  /// In es, this message translates to:
  /// **'Correo registrado'**
  String get authCorreoRegistradoCampo;

  /// No description provided for @authTelefonoContacto.
  ///
  /// In es, this message translates to:
  /// **'Teléfono o WhatsApp de contacto'**
  String get authTelefonoContacto;

  /// No description provided for @authTelefonoContactoAyuda.
  ///
  /// In es, this message translates to:
  /// **'Por aquí te contactaremos si no puedes usar tu correo.'**
  String get authTelefonoContactoAyuda;

  /// No description provided for @authUrgente.
  ///
  /// In es, this message translates to:
  /// **'Lo atenderemos como urgente.'**
  String get authUrgente;

  /// No description provided for @authDescripcion.
  ///
  /// In es, this message translates to:
  /// **'Descripción'**
  String get authDescripcion;

  /// No description provided for @authDescripcionAyuda.
  ///
  /// In es, this message translates to:
  /// **'Qué pasó, desde cuándo y qué necesitas.'**
  String get authDescripcionAyuda;

  /// No description provided for @authAvisoDatos.
  ///
  /// In es, this message translates to:
  /// **'Usaremos estos datos solo para responder tu solicitud.'**
  String get authAvisoDatos;

  /// No description provided for @authReferencia.
  ///
  /// In es, this message translates to:
  /// **'Referencia'**
  String get authReferencia;

  /// No description provided for @authTeContactaremos.
  ///
  /// In es, this message translates to:
  /// **'Te contactaremos directamente por WhatsApp o teléfono al {telefono}, o por correo a {correo}.'**
  String authTeContactaremos(String telefono, String correo);

  /// No description provided for @authCasoUrgente.
  ///
  /// In es, this message translates to:
  /// **'Marcamos tu caso como urgente.'**
  String get authCasoUrgente;

  /// No description provided for @authSolicitudPendiente.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión: la solicitud quedó guardada en el teléfono y se enviará sola al volver la red.'**
  String get authSolicitudPendiente;

  /// No description provided for @authCodigoNoValido.
  ///
  /// In es, this message translates to:
  /// **'El correo o el código no son válidos, o el código ya venció. Revísalos o pide uno nuevo a soporte.'**
  String get authCodigoNoValido;

  /// No description provided for @authDemasiadosIntentos.
  ///
  /// In es, this message translates to:
  /// **'Hiciste muchos intentos seguidos. Espera un minuto e inténtalo de nuevo.'**
  String get authDemasiadosIntentos;

  /// No description provided for @authSinInternet.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión a internet. Conéctate e inténtalo de nuevo.'**
  String get authSinInternet;

  /// No description provided for @authSoporteNoDisponible.
  ///
  /// In es, this message translates to:
  /// **'El servicio de soporte no está disponible ahora. Inténtalo más tarde.'**
  String get authSoporteNoDisponible;

  /// No description provided for @authCodigoSoporte.
  ///
  /// In es, this message translates to:
  /// **'Código de soporte'**
  String get authCodigoSoporte;

  /// No description provided for @authCodigoListo.
  ///
  /// In es, this message translates to:
  /// **'Listo: ya puedes entrar con tu contraseña nueva.'**
  String get authCodigoListo;

  /// No description provided for @authCodigoDesc.
  ///
  /// In es, this message translates to:
  /// **'Escribe el código que te envió soporte y elige una contraseña nueva.'**
  String get authCodigoDesc;

  /// No description provided for @authContrasenaCambio.
  ///
  /// In es, this message translates to:
  /// **'Tu contraseña cambió. Por seguridad cerramos las sesiones abiertas en otros teléfonos. El código ya no se puede volver a usar.'**
  String get authContrasenaCambio;

  /// No description provided for @authIrIniciar.
  ///
  /// In es, this message translates to:
  /// **'Ir a iniciar sesión'**
  String get authIrIniciar;

  /// No description provided for @authCorreoCuenta.
  ///
  /// In es, this message translates to:
  /// **'Correo de tu cuenta'**
  String get authCorreoCuenta;

  /// No description provided for @authCodigoVence.
  ///
  /// In es, this message translates to:
  /// **'Vence 30 minutos después de enviado. Sirve una vez.'**
  String get authCodigoVence;

  /// No description provided for @authContrasenaNueva.
  ///
  /// In es, this message translates to:
  /// **'Contraseña nueva'**
  String get authContrasenaNueva;

  /// No description provided for @authContrasenaNuevaAyuda.
  ///
  /// In es, this message translates to:
  /// **'Al menos 8 caracteres. Solo tú la conocerás.'**
  String get authContrasenaNuevaAyuda;

  /// No description provided for @authMostrarContrasena.
  ///
  /// In es, this message translates to:
  /// **'Mostrar contraseña'**
  String get authMostrarContrasena;

  /// No description provided for @authOcultarContrasena.
  ///
  /// In es, this message translates to:
  /// **'Ocultar contraseña'**
  String get authOcultarContrasena;

  /// No description provided for @authRepiteContrasena.
  ///
  /// In es, this message translates to:
  /// **'Repite la contraseña nueva'**
  String get authRepiteContrasena;

  /// No description provided for @authCambiarContrasena.
  ///
  /// In es, this message translates to:
  /// **'Cambiar contraseña'**
  String get authCambiarContrasena;

  /// No description provided for @authNegocioNoExiste.
  ///
  /// In es, this message translates to:
  /// **'No hay ningún negocio activo registrado con esos datos. Revisa que sea el correo o teléfono con que creaste tu cuenta.'**
  String get authNegocioNoExiste;

  /// No description provided for @authDemasiadasConsultas.
  ///
  /// In es, this message translates to:
  /// **'Hiciste muchas consultas seguidas. Espera un minuto e inténtalo de nuevo.'**
  String get authDemasiadasConsultas;

  /// No description provided for @authNoAbreWhatsapp.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir WhatsApp. ¿Está instalado en tu teléfono?'**
  String get authNoAbreWhatsapp;

  /// No description provided for @authRecuperarWhatsappTitulo.
  ///
  /// In es, this message translates to:
  /// **'Recuperar por WhatsApp'**
  String get authRecuperarWhatsappTitulo;

  /// No description provided for @authWhatsappDesc.
  ///
  /// In es, this message translates to:
  /// **'Si ya no puedes abrir tu correo, soporte te enviará un código para que elijas una contraseña nueva.'**
  String get authWhatsappDesc;

  /// No description provided for @authWhatsappRegistrada.
  ///
  /// In es, this message translates to:
  /// **'Tu solicitud quedó registrada. Escríbenos por WhatsApp y te enviaremos tu código.'**
  String get authWhatsappRegistrada;

  /// No description provided for @authDatoNegocio.
  ///
  /// In es, this message translates to:
  /// **'Correo o teléfono del negocio'**
  String get authDatoNegocio;

  /// No description provided for @authDatoNegocioAyuda.
  ///
  /// In es, this message translates to:
  /// **'El que usaste al registrar tu negocio.'**
  String get authDatoNegocioAyuda;

  /// No description provided for @authVerificarWhatsapp.
  ///
  /// In es, this message translates to:
  /// **'Verificar y abrir WhatsApp'**
  String get authVerificarWhatsapp;

  /// No description provided for @authCodigoWhatsapp.
  ///
  /// In es, this message translates to:
  /// **'Soporte confirmará tu identidad por WhatsApp y te enviará un código de 8 caracteres. Vence en 30 minutos y sirve una sola vez.'**
  String get authCodigoWhatsapp;

  /// No description provided for @authYaTengoCodigo.
  ///
  /// In es, this message translates to:
  /// **'Ya tengo mi código'**
  String get authYaTengoCodigo;

  /// No description provided for @authAbrirWhatsappOtraVez.
  ///
  /// In es, this message translates to:
  /// **'Abrir WhatsApp otra vez'**
  String get authAbrirWhatsappOtraVez;

  /// No description provided for @authSincronizacionReiniciada.
  ///
  /// In es, this message translates to:
  /// **'Soporte reinició la sincronización de tus datos. La próxima vez que abras la app se limpiará su memoria temporal.'**
  String get authSincronizacionReiniciada;

  /// No description provided for @authSinPerfil.
  ///
  /// In es, this message translates to:
  /// **'No encontramos el perfil de tu negocio.'**
  String get authSinPerfil;

  /// No description provided for @authSuspendido.
  ///
  /// In es, this message translates to:
  /// **'Tu negocio está suspendido. No puedes acceder a sus datos.'**
  String get authSuspendido;

  /// No description provided for @authBienvenido.
  ///
  /// In es, this message translates to:
  /// **'Bienvenido a EventaFlex'**
  String get authBienvenido;

  /// No description provided for @authBienvenidaDesc.
  ///
  /// In es, this message translates to:
  /// **'Un espacio para organizar tu negocio de eventos.'**
  String get authBienvenidaDesc;

  /// No description provided for @authSesionIniciada.
  ///
  /// In es, this message translates to:
  /// **'Sesión iniciada'**
  String get authSesionIniciada;

  /// No description provided for @authCuentaActiva.
  ///
  /// In es, this message translates to:
  /// **'Tu cuenta esta activa.'**
  String get authCuentaActiva;

  /// No description provided for @authLema.
  ///
  /// In es, this message translates to:
  /// **'Cotiza, agenda y cobra tus eventos en un solo lugar.'**
  String get authLema;

  /// No description provided for @authLogoSemantica.
  ///
  /// In es, this message translates to:
  /// **'Logo de EventaFlex. Activar para ver el globo explotado'**
  String get authLogoSemantica;

  /// No description provided for @errorSinPermiso.
  ///
  /// In es, this message translates to:
  /// **'No tienes permiso para realizar esta acción.'**
  String get errorSinPermiso;

  /// No description provided for @errorSinConexion.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión a internet. Verifica tu red e inténtalo de nuevo.'**
  String get errorSinConexion;

  /// No description provided for @errorGuardar.
  ///
  /// In es, this message translates to:
  /// **'Ocurrió un error al guardar los datos. Inténtalo de nuevo.'**
  String get errorGuardar;

  /// No description provided for @errorGeneral.
  ///
  /// In es, this message translates to:
  /// **'Ocurrió un error. Inténtalo de nuevo.'**
  String get errorGeneral;

  /// No description provided for @errorCorreoEnUso.
  ///
  /// In es, this message translates to:
  /// **'Ese correo ya está registrado. Inicia sesión o recupera tu contraseña.'**
  String get errorCorreoEnUso;

  /// No description provided for @errorCorreoFormato.
  ///
  /// In es, this message translates to:
  /// **'El correo no tiene un formato válido.'**
  String get errorCorreoFormato;

  /// No description provided for @errorContrasenaDebil.
  ///
  /// In es, this message translates to:
  /// **'La contraseña es muy débil. Usa al menos 8 caracteres.'**
  String get errorContrasenaDebil;

  /// No description provided for @errorCredenciales.
  ///
  /// In es, this message translates to:
  /// **'Correo o contraseña incorrectos.'**
  String get errorCredenciales;

  /// No description provided for @errorCuentaDeshabilitada.
  ///
  /// In es, this message translates to:
  /// **'Esta cuenta está deshabilitada. Contacta soporte.'**
  String get errorCuentaDeshabilitada;

  /// No description provided for @errorDemasiadosIntentos.
  ///
  /// In es, this message translates to:
  /// **'Demasiados intentos. Espera un momento e inténtalo de nuevo.'**
  String get errorDemasiadosIntentos;

  /// No description provided for @errorRegistroDeshabilitado.
  ///
  /// In es, this message translates to:
  /// **'El registro con correo y contraseña no está habilitado.'**
  String get errorRegistroDeshabilitado;

  /// No description provided for @errorAutenticacion.
  ///
  /// In es, this message translates to:
  /// **'Ocurrió un error de autenticación. Inténtalo de nuevo.'**
  String get errorAutenticacion;

  /// No description provided for @logoVacia.
  ///
  /// In es, this message translates to:
  /// **'La imagen está vacía.'**
  String get logoVacia;

  /// No description provided for @logoNoAbre.
  ///
  /// In es, this message translates to:
  /// **'No pudimos abrir esa foto. Prueba con otra o toma una captura de pantalla de ella.'**
  String get logoNoAbre;

  /// No description provided for @logoNoSube.
  ///
  /// In es, this message translates to:
  /// **'No se pudo subir la imagen. Revisa tu conexión a internet e inténtalo de nuevo.'**
  String get logoNoSube;

  /// No description provided for @logoNoValida.
  ///
  /// In es, this message translates to:
  /// **'La imagen no es válida. Elige otra en formato JPG o PNG.'**
  String get logoNoValida;

  /// No description provided for @logoSinRespuesta.
  ///
  /// In es, this message translates to:
  /// **'El servicio de imágenes no respondió. Inténtalo más tarde.'**
  String get logoSinRespuesta;

  /// No description provided for @logoDireccionNoValida.
  ///
  /// In es, this message translates to:
  /// **'El servicio de imágenes devolvió una dirección no válida.'**
  String get logoDireccionNoValida;

  /// No description provided for @perfilRevisaDatos.
  ///
  /// In es, this message translates to:
  /// **'Revisa los datos del perfil.'**
  String get perfilRevisaDatos;

  /// No description provided for @perfilLogoNoValido.
  ///
  /// In es, this message translates to:
  /// **'La dirección del logo no es válida.'**
  String get perfilLogoNoValido;

  /// No description provided for @portafolioNoExiste.
  ///
  /// In es, this message translates to:
  /// **'El trabajo ya no existe.'**
  String get portafolioNoExiste;

  /// No description provided for @imagenNoConfigurado.
  ///
  /// In es, this message translates to:
  /// **'El servicio de imágenes no está configurado.'**
  String get imagenNoConfigurado;

  /// No description provided for @imagenRutaNoValida.
  ///
  /// In es, this message translates to:
  /// **'Ruta de imagen no válida.'**
  String get imagenRutaNoValida;

  /// No description provided for @sesionTerminada.
  ///
  /// In es, this message translates to:
  /// **'Tu sesión terminó. Vuelve a iniciar sesión.'**
  String get sesionTerminada;

  /// No description provided for @imagenSinPermiso.
  ///
  /// In es, this message translates to:
  /// **'No tienes permiso para ver o guardar esta imagen.'**
  String get imagenSinPermiso;

  /// No description provided for @imagenCuentaEliminando.
  ///
  /// In es, this message translates to:
  /// **'Tu cuenta se está eliminando: ya no se guardan imágenes.'**
  String get imagenCuentaEliminando;

  /// No description provided for @imagenPesada.
  ///
  /// In es, this message translates to:
  /// **'La imagen es muy pesada (máximo 1 MB).'**
  String get imagenPesada;

  /// No description provided for @imagenNoValida.
  ///
  /// In es, this message translates to:
  /// **'El archivo no es una imagen válida.'**
  String get imagenNoValida;

  /// No description provided for @imagenSinRespuesta.
  ///
  /// In es, this message translates to:
  /// **'El servicio de imágenes no respondió. Inténtalo de nuevo.'**
  String get imagenSinRespuesta;

  /// No description provided for @borradoEnCurso.
  ///
  /// In es, this message translates to:
  /// **'El borrado quedó en curso y tu cuenta está bloqueada para cambios. Vuelve a intentarlo en unos minutos para terminarlo.'**
  String get borradoEnCurso;

  /// No description provided for @borradoNoConfigurado.
  ///
  /// In es, this message translates to:
  /// **'Borrado total no configurado.'**
  String get borradoNoConfigurado;

  /// No description provided for @borradoSinConexion.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión con el servicio de borrado. {enCurso}'**
  String borradoSinConexion(String enCurso);

  /// No description provided for @borradoConfirma.
  ///
  /// In es, this message translates to:
  /// **'Confirma de nuevo tu contraseña e inténtalo otra vez.'**
  String get borradoConfirma;

  /// No description provided for @borradoNoPermitido.
  ///
  /// In es, this message translates to:
  /// **'No se puede eliminar esta cuenta desde la app. Escríbenos a {correo}.'**
  String borradoNoPermitido(String correo);

  /// No description provided for @bloqueoConfirmaIdentidad.
  ///
  /// In es, this message translates to:
  /// **'Confirma tu identidad para activar el bloqueo'**
  String get bloqueoConfirmaIdentidad;

  /// No description provided for @bloqueoNoGuardado.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar en el teléfono. Se aplicará solo en esta sesión.'**
  String get bloqueoNoGuardado;

  /// No description provided for @bloqueoFinanzas.
  ///
  /// In es, this message translates to:
  /// **'Desbloquea tus finanzas'**
  String get bloqueoFinanzas;

  /// No description provided for @bloqueoApp.
  ///
  /// In es, this message translates to:
  /// **'Desbloquea EventaFlex'**
  String get bloqueoApp;

  /// No description provided for @bloqueoCancelado.
  ///
  /// In es, this message translates to:
  /// **'No se confirmó tu identidad. Inténtalo de nuevo.'**
  String get bloqueoCancelado;

  /// No description provided for @bloqueoSinBiometria.
  ///
  /// In es, this message translates to:
  /// **'Este teléfono no tiene huella ni PIN configurado. Actívalo en los ajustes del teléfono.'**
  String get bloqueoSinBiometria;

  /// No description provided for @bloqueoError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo usar el bloqueo del teléfono. Inténtalo de nuevo.'**
  String get bloqueoError;

  /// No description provided for @fotoDebeSerJpg.
  ///
  /// In es, this message translates to:
  /// **'La foto debe ser JPG. Elige otra foto o tómala con la cámara.'**
  String get fotoDebeSerJpg;

  /// No description provided for @fotoPesada.
  ///
  /// In es, this message translates to:
  /// **'La foto es muy pesada (máximo 1 MB). Elige otra foto.'**
  String get fotoPesada;

  /// No description provided for @maquetaTopeImagenes.
  ///
  /// In es, this message translates to:
  /// **'Llegaste al máximo de {maximo} imágenes entre piezas y recortes. Borra alguna para guardar otra.'**
  String maquetaTopeImagenes(String maximo);

  /// No description provided for @maquetaSinRecorteSincronizado.
  ///
  /// In es, this message translates to:
  /// **'Este artículo no admite recorte sincronizado.'**
  String get maquetaSinRecorteSincronizado;

  /// No description provided for @maquetaIdPiezaNoValido.
  ///
  /// In es, this message translates to:
  /// **'Id de pieza no válido.'**
  String get maquetaIdPiezaNoValido;

  /// No description provided for @notificacionesCanal.
  ///
  /// In es, this message translates to:
  /// **'Recordatorios y eventos'**
  String get notificacionesCanal;

  /// No description provided for @notificacionesCanalDetalle.
  ///
  /// In es, this message translates to:
  /// **'Avisos de eventos próximos, saldos y recordatorios.'**
  String get notificacionesCanalDetalle;

  /// Aviso de DERCAS 19.8: vacío en español (no se muestra); en inglés avisa que la voz y Flexi funcionan en español.
  ///
  /// In es, this message translates to:
  /// **''**
  String get vozSoloEspanol;

  /// No description provided for @microfonoAyuda.
  ///
  /// In es, this message translates to:
  /// **'Mantén presionado y arrastra para moverlo'**
  String get microfonoAyuda;

  /// No description provided for @microfonoTooltip.
  ///
  /// In es, this message translates to:
  /// **'Flexi, tu asistente'**
  String get microfonoTooltip;

  /// DERCAS 19.8: idioma de los textos fijos del documento para el cliente; no se guarda.
  ///
  /// In es, this message translates to:
  /// **'Idioma del documento'**
  String get documentoIdioma;

  /// Nombre del idioma en su propio idioma.
  ///
  /// In es, this message translates to:
  /// **'Español'**
  String get documentoEspanol;

  /// Nombre del idioma en su propio idioma.
  ///
  /// In es, this message translates to:
  /// **'English'**
  String get documentoIngles;

  /// No description provided for @pdfTituloDocumento.
  ///
  /// In es, this message translates to:
  /// **'Proforma {negocio}'**
  String pdfTituloDocumento(String negocio);

  /// No description provided for @pdfNotas.
  ///
  /// In es, this message translates to:
  /// **'Notas: {notas}'**
  String pdfNotas(String notas);

  /// No description provided for @pdfClausulasTitulo.
  ///
  /// In es, this message translates to:
  /// **'Cláusulas de garantía'**
  String get pdfClausulasTitulo;

  /// No description provided for @pdfSinClausulas.
  ///
  /// In es, this message translates to:
  /// **'El negocio no ha configurado cláusulas de garantía.'**
  String get pdfSinClausulas;

  /// No description provided for @pdfTelefono.
  ///
  /// In es, this message translates to:
  /// **'Tel.: {telefono}'**
  String pdfTelefono(String telefono);

  /// No description provided for @pdfProforma.
  ///
  /// In es, this message translates to:
  /// **'PROFORMA'**
  String get pdfProforma;

  /// No description provided for @pdfNumero.
  ///
  /// In es, this message translates to:
  /// **'N.º {numero}'**
  String pdfNumero(String numero);

  /// No description provided for @pdfCliente.
  ///
  /// In es, this message translates to:
  /// **'Cliente'**
  String get pdfCliente;

  /// No description provided for @pdfIdentificacion.
  ///
  /// In es, this message translates to:
  /// **'Cédula/RUC'**
  String get pdfIdentificacion;

  /// No description provided for @pdfCorreo.
  ///
  /// In es, this message translates to:
  /// **'Correo'**
  String get pdfCorreo;

  /// No description provided for @pdfDireccion.
  ///
  /// In es, this message translates to:
  /// **'Dirección'**
  String get pdfDireccion;

  /// No description provided for @pdfEmitida.
  ///
  /// In es, this message translates to:
  /// **'Emitida'**
  String get pdfEmitida;

  /// No description provided for @pdfCantidad.
  ///
  /// In es, this message translates to:
  /// **'Cant.'**
  String get pdfCantidad;

  /// No description provided for @pdfDescripcion.
  ///
  /// In es, this message translates to:
  /// **'Descripción'**
  String get pdfDescripcion;

  /// No description provided for @pdfPrecioUnitario.
  ///
  /// In es, this message translates to:
  /// **'P. unitario'**
  String get pdfPrecioUnitario;

  /// No description provided for @pdfSubtotal.
  ///
  /// In es, this message translates to:
  /// **'Subtotal'**
  String get pdfSubtotal;

  /// No description provided for @pdfDescuentoVolumen.
  ///
  /// In es, this message translates to:
  /// **'(desc. por volumen)'**
  String get pdfDescuentoVolumen;

  /// No description provided for @pdfSubtotalProductos.
  ///
  /// In es, this message translates to:
  /// **'Subtotal productos'**
  String get pdfSubtotalProductos;

  /// No description provided for @pdfDescuento.
  ///
  /// In es, this message translates to:
  /// **'Descuento'**
  String get pdfDescuento;

  /// No description provided for @pdfEnvioGratis.
  ///
  /// In es, this message translates to:
  /// **'Envío gratis / Cortesía'**
  String get pdfEnvioGratis;

  /// No description provided for @pdfTransporte.
  ///
  /// In es, this message translates to:
  /// **'Transporte / Envío'**
  String get pdfTransporte;

  /// No description provided for @pdfTotalPagar.
  ///
  /// In es, this message translates to:
  /// **'TOTAL A PAGAR'**
  String get pdfTotalPagar;

  /// No description provided for @pdfAnticipo.
  ///
  /// In es, this message translates to:
  /// **'Anticipo abonado'**
  String get pdfAnticipo;

  /// No description provided for @pdfSaldo.
  ///
  /// In es, this message translates to:
  /// **'SALDO PENDIENTE'**
  String get pdfSaldo;

  /// Texto fijo del documento para el cliente (DERCAS 19.8).
  ///
  /// In es, this message translates to:
  /// **'AGENDA ABIERTA'**
  String get docCintaAgenda;

  /// Texto fijo del documento para el cliente (DERCAS 19.8).
  ///
  /// In es, this message translates to:
  /// **'PROMOCIÓN'**
  String get docCintaPromocion;

  /// Texto fijo del documento para el cliente (DERCAS 19.8).
  ///
  /// In es, this message translates to:
  /// **'AVISO IMPORTANTE'**
  String get docCintaAviso;

  /// Texto fijo del documento para el cliente (DERCAS 19.8).
  ///
  /// In es, this message translates to:
  /// **'Reserva tu fecha con anticipación'**
  String get docSubtituloAgenda;

  /// Texto fijo del documento para el cliente (DERCAS 19.8).
  ///
  /// In es, this message translates to:
  /// **'Catálogo destacado'**
  String get docSubtituloPromocion;

  /// Texto fijo del documento para el cliente (DERCAS 19.8).
  ///
  /// In es, this message translates to:
  /// **'Toma nota de estas fechas'**
  String get docSubtituloAviso;

  /// Texto fijo del documento para el cliente (DERCAS 19.8).
  ///
  /// In es, this message translates to:
  /// **'FECHAS NO DISPONIBLES'**
  String get docCintaNoDisponible;

  /// Texto fijo del documento para el cliente (DERCAS 19.8).
  ///
  /// In es, this message translates to:
  /// **'Agenda completa'**
  String get docTitularNoDisponible;

  /// Texto fijo del documento para el cliente (DERCAS 19.8).
  ///
  /// In es, this message translates to:
  /// **'Gracias por preferirnos. Escríbenos para otras fechas.'**
  String get docFraseNoDisponible;

  /// Texto fijo del documento para el cliente (DERCAS 19.8).
  ///
  /// In es, this message translates to:
  /// **'ÚLTIMOS CUPOS'**
  String get docCintaUltimosCupos;

  /// Texto fijo del documento para el cliente (DERCAS 19.8).
  ///
  /// In es, this message translates to:
  /// **'¡Quedan pocas fechas!'**
  String get docTitularUltimosCupos;

  /// Texto fijo del documento para el cliente (DERCAS 19.8).
  ///
  /// In es, this message translates to:
  /// **'¡Reserva antes de que se llenen!'**
  String get docFraseUltimosCupos;

  /// Texto fijo del documento para el cliente (DERCAS 19.8).
  ///
  /// In es, this message translates to:
  /// **'ESTA SEMANA'**
  String get docCintaSemana;

  /// Texto fijo del documento para el cliente (DERCAS 19.8).
  ///
  /// In es, this message translates to:
  /// **'Lo mejor de la semana'**
  String get docTitularSemana;

  /// Texto fijo del documento para el cliente (DERCAS 19.8).
  ///
  /// In es, this message translates to:
  /// **'Pide el tuyo por WhatsApp'**
  String get docFraseSemana;

  /// Texto fijo del documento para el cliente (DERCAS 19.8).
  ///
  /// In es, this message translates to:
  /// **'Escríbenos por WhatsApp'**
  String get docEscribenos;

  /// Texto fijo del documento para el cliente (DERCAS 19.8).
  ///
  /// In es, this message translates to:
  /// **'Últimos cupos'**
  String get docUltimosCupos;

  /// Texto fijo del documento para el cliente (DERCAS 19.8).
  ///
  /// In es, this message translates to:
  /// **'Agotado'**
  String get docAgotado;

  /// Texto fijo del documento para el cliente (DERCAS 19.8).
  ///
  /// In es, this message translates to:
  /// **'Página {actual} de {total}'**
  String docPagina(String actual, String total);

  /// Texto fijo del documento para el cliente (DERCAS 19.8).
  ///
  /// In es, this message translates to:
  /// **'No hay productos seleccionados.'**
  String get docSinProductos;

  /// Texto fijo del documento para el cliente (DERCAS 19.8).
  ///
  /// In es, this message translates to:
  /// **'Trabajos realizados'**
  String get docTrabajos;

  /// Texto fijo del documento para el cliente (DERCAS 19.8).
  ///
  /// In es, this message translates to:
  /// **'Portafolio'**
  String get docPortafolio;

  /// Texto fijo del documento para el cliente (DERCAS 19.8).
  ///
  /// In es, this message translates to:
  /// **'Precios vigentes al {fecha}'**
  String docVigencia(String fecha);

  /// Texto fijo del documento para el cliente (DERCAS 19.8).
  ///
  /// In es, this message translates to:
  /// **'Catálogo de productos y servicios'**
  String get docTituloCatalogo;

  /// Texto fijo del documento para el cliente (DERCAS 19.8).
  ///
  /// In es, this message translates to:
  /// **'Temporada de celebraciones'**
  String get docTemporadaDefecto;

  /// Texto fijo del documento para el cliente (DERCAS 19.8).
  ///
  /// In es, this message translates to:
  /// **'¡Celebremos juntos!'**
  String get docSaludoDefecto;

  /// Mensaje prellenado para el cliente (DERCAS 19.8); el dueño lo revisa antes de enviarlo.
  ///
  /// In es, this message translates to:
  /// **'Hola{nombre}{firma}'**
  String waHola(String nombre, String firma);

  /// Mensaje prellenado para el cliente (DERCAS 19.8); el dueño lo revisa antes de enviarlo.
  ///
  /// In es, this message translates to:
  /// **', te escribe {negocio}'**
  String waFirma(String negocio);

  /// Mensaje prellenado para el cliente (DERCAS 19.8); el dueño lo revisa antes de enviarlo.
  ///
  /// In es, this message translates to:
  /// **'{hola}. Te recuerdo con cariño el saldo pendiente de {saldo} de tu evento del {fecha}. Puedes avisarme cuando realices el pago. ¡Gracias!'**
  String waCobro(String hola, String saldo, String fecha);

  /// Mensaje prellenado para el cliente (DERCAS 19.8); el dueño lo revisa antes de enviarlo.
  ///
  /// In es, this message translates to:
  /// **'{hola}. Te escribo por tu evento del {fecha}.'**
  String waSaludo(String hola, String fecha);

  /// Mensaje prellenado para el cliente (DERCAS 19.8); el dueño lo revisa antes de enviarlo.
  ///
  /// In es, this message translates to:
  /// **'{hola}. Hoy vamos con la entrega de tu pedido. Te escribo cuando estemos en camino. ¡Gracias!'**
  String waEntregaHoy(String hola);

  /// Mensaje prellenado para el cliente (DERCAS 19.8); el dueño lo revisa antes de enviarlo.
  ///
  /// In es, this message translates to:
  /// **'{hola}. Mañana vamos con la entrega de tu pedido. Te escribo cuando estemos en camino. ¡Gracias!'**
  String waEntregaManana(String hola);

  /// Mensaje prellenado para el cliente (DERCAS 19.8); el dueño lo revisa antes de enviarlo.
  ///
  /// In es, this message translates to:
  /// **'{hola}. Hoy pasamos a retirar lo alquilado. Te escribo cuando estemos en camino. ¡Gracias!'**
  String waRetiroHoy(String hola);

  /// Mensaje prellenado para el cliente (DERCAS 19.8); el dueño lo revisa antes de enviarlo.
  ///
  /// In es, this message translates to:
  /// **'{hola}. Mañana pasamos a retirar lo alquilado. Te escribo cuando estemos en camino. ¡Gracias!'**
  String waRetiroManana(String hola);

  /// Mensaje prellenado para el cliente (DERCAS 19.8); el dueño lo revisa antes de enviarlo.
  ///
  /// In es, this message translates to:
  /// **'{hola} 😊\nEsta es tu cotización para el {fecha}:\n{detalle}\nTotal: {total}\nCon un anticipo te separo la fecha. Si quieres ajustamos algo para que se acomode a tu presupuesto.'**
  String waCotizacionDetallada(
    String hola,
    String fecha,
    String detalle,
    String total,
  );

  /// Mensaje prellenado para el cliente (DERCAS 19.8); el dueño lo revisa antes de enviarlo.
  ///
  /// In es, this message translates to:
  /// **'• y {cantidad} artículos más'**
  String waArticulosMas(String cantidad);

  /// Mensaje prellenado para el cliente (DERCAS 19.8); el dueño lo revisa antes de enviarlo.
  ///
  /// In es, this message translates to:
  /// **'Así quedaría la decoración de tu evento. Total todo incluido: {total} (artículos, envío y montaje).'**
  String waMaqueta(String total);

  /// No description provided for @waVistaPrevia.
  ///
  /// In es, this message translates to:
  /// **'Mensaje para tu cliente'**
  String get waVistaPrevia;

  /// No description provided for @waVistaPreviaAyuda.
  ///
  /// In es, this message translates to:
  /// **'Revisa el mensaje; podrás editarlo antes de enviarlo.'**
  String get waVistaPreviaAyuda;

  /// No description provided for @waAbrir.
  ///
  /// In es, this message translates to:
  /// **'Abrir WhatsApp'**
  String get waAbrir;

  /// Indicaciones de la hoja de ruta (DERCAS 19.8).
  ///
  /// In es, this message translates to:
  /// **'Indicaciones del evento'**
  String get hrTitulo;

  /// Indicaciones de la hoja de ruta (DERCAS 19.8).
  ///
  /// In es, this message translates to:
  /// **'Cliente'**
  String get hrCliente;

  /// Indicaciones de la hoja de ruta (DERCAS 19.8).
  ///
  /// In es, this message translates to:
  /// **'Teléfono'**
  String get hrTelefono;

  /// Indicaciones de la hoja de ruta (DERCAS 19.8).
  ///
  /// In es, this message translates to:
  /// **'Fecha'**
  String get hrFecha;

  /// Indicaciones de la hoja de ruta (DERCAS 19.8).
  ///
  /// In es, this message translates to:
  /// **'Hora de llegada'**
  String get hrHora;

  /// Indicaciones de la hoja de ruta (DERCAS 19.8).
  ///
  /// In es, this message translates to:
  /// **'Lugar'**
  String get hrLugar;

  /// Indicaciones de la hoja de ruta (DERCAS 19.8).
  ///
  /// In es, this message translates to:
  /// **'Dirección'**
  String get hrDireccion;

  /// Indicaciones de la hoja de ruta (DERCAS 19.8).
  ///
  /// In es, this message translates to:
  /// **'Mapa'**
  String get hrMapa;

  /// Indicaciones de la hoja de ruta (DERCAS 19.8).
  ///
  /// In es, this message translates to:
  /// **'Artículos'**
  String get hrArticulos;

  /// Indicaciones de la hoja de ruta (DERCAS 19.8).
  ///
  /// In es, this message translates to:
  /// **'Notas especiales'**
  String get hrNotas;

  /// Indicaciones de la hoja de ruta (DERCAS 19.8).
  ///
  /// In es, this message translates to:
  /// **'Por hacer'**
  String get hrPendientes;

  /// No description provided for @anularGasto.
  ///
  /// In es, this message translates to:
  /// **'Anular gasto'**
  String get anularGasto;

  /// No description provided for @anularGastoPregunta.
  ///
  /// In es, this message translates to:
  /// **'¿Anular este gasto?'**
  String get anularGastoPregunta;

  /// No description provided for @anularGastoAyuda.
  ///
  /// In es, this message translates to:
  /// **'Queda visible en la lista con su motivo, pero deja de sumar. No se puede deshacer.'**
  String get anularGastoAyuda;

  /// No description provided for @motivoAnulacion.
  ///
  /// In es, this message translates to:
  /// **'Motivo'**
  String get motivoAnulacion;

  /// No description provided for @motivoAnulacionCorto.
  ///
  /// In es, this message translates to:
  /// **'Explica el motivo (al menos 3 caracteres).'**
  String get motivoAnulacionCorto;

  /// No description provided for @registrarCorreccion.
  ///
  /// In es, this message translates to:
  /// **'Registrar el gasto corregido'**
  String get registrarCorreccion;

  /// No description provided for @registrarCorreccionAyuda.
  ///
  /// In es, this message translates to:
  /// **'Luego escribes el monto o concepto correcto; se guarda enlazado al anulado.'**
  String get registrarCorreccionAyuda;

  /// No description provided for @botonAnular.
  ///
  /// In es, this message translates to:
  /// **'Anular'**
  String get botonAnular;

  /// No description provided for @gastoAnulado.
  ///
  /// In es, this message translates to:
  /// **'Gasto anulado.'**
  String get gastoAnulado;

  /// No description provided for @gastoAnuladoCorregido.
  ///
  /// In es, this message translates to:
  /// **'Gasto anulado y corrección registrada.'**
  String get gastoAnuladoCorregido;

  /// No description provided for @gastoAnuladoEtiqueta.
  ///
  /// In es, this message translates to:
  /// **'Anulado · {motivo} · {fecha}'**
  String gastoAnuladoEtiqueta(String fecha, String motivo);

  /// No description provided for @gastoAnuladoSinFecha.
  ///
  /// In es, this message translates to:
  /// **'Anulado · {motivo}'**
  String gastoAnuladoSinFecha(String motivo);

  /// No description provided for @gastoCorrigeA.
  ///
  /// In es, this message translates to:
  /// **'Corrige un gasto anulado'**
  String get gastoCorrigeA;

  /// No description provided for @gastoNoAnulado.
  ///
  /// In es, this message translates to:
  /// **'No se anuló: {error}'**
  String gastoNoAnulado(String error);

  /// No description provided for @gastosFinalizado.
  ///
  /// In es, this message translates to:
  /// **'El evento ya terminó: no se agregan gastos nuevos, pero puedes anular uno y registrar su corrección.'**
  String get gastosFinalizado;

  /// No description provided for @finanzasPorMes.
  ///
  /// In es, this message translates to:
  /// **'Finanzas por mes'**
  String get finanzasPorMes;

  /// No description provided for @verPorMes.
  ///
  /// In es, this message translates to:
  /// **'Ver por mes'**
  String get verPorMes;

  /// No description provided for @pestanaGananciaEventos.
  ///
  /// In es, this message translates to:
  /// **'Ganancia por eventos'**
  String get pestanaGananciaEventos;

  /// No description provided for @pestanaCobradoMes.
  ///
  /// In es, this message translates to:
  /// **'Cobrado en el mes'**
  String get pestanaCobradoMes;

  /// No description provided for @pestanaPorConciliar.
  ///
  /// In es, this message translates to:
  /// **'Pendientes'**
  String get pestanaPorConciliar;

  /// No description provided for @gananciaEventosMesAyuda.
  ///
  /// In es, this message translates to:
  /// **'Ganancia por eventos del mes: eventos Confirmados o Finalizados con fecha en {mes}, lo cobrado de cada uno menos sus gastos (sin los anulados), aunque el dinero llegara otro mes.'**
  String gananciaEventosMesAyuda(String mes);

  /// No description provided for @cobradoMesAyuda.
  ///
  /// In es, this message translates to:
  /// **'Pagos recibidos en {mes} según su fecha, de cualquier evento: incluye anticipos de eventos de otros meses.'**
  String cobradoMesAyuda(String mes);

  /// No description provided for @conciliarMesAyuda.
  ///
  /// In es, this message translates to:
  /// **'Pendientes / por conciliar: reservas de {mes} con saldo y cotizaciones cuya fecha ya pasó.'**
  String conciliarMesAyuda(String mes);

  /// No description provided for @sinEventosMes.
  ///
  /// In es, this message translates to:
  /// **'No hay eventos Confirmados ni Finalizados en {mes}.'**
  String sinEventosMes(String mes);

  /// No description provided for @sinPagosMes.
  ///
  /// In es, this message translates to:
  /// **'No se registraron pagos en {mes}.'**
  String sinPagosMes(String mes);

  /// No description provided for @sinConciliarMes.
  ///
  /// In es, this message translates to:
  /// **'Nada por conciliar en {mes}.'**
  String sinConciliarMes(String mes);

  /// No description provided for @reservasConSaldo.
  ///
  /// In es, this message translates to:
  /// **'Reservas con saldo: {saldo}'**
  String reservasConSaldo(String saldo);

  /// No description provided for @cotizacionesVencidas.
  ///
  /// In es, this message translates to:
  /// **'Cotizaciones con fecha pasada'**
  String get cotizacionesVencidas;

  /// No description provided for @pagoDeEvento.
  ///
  /// In es, this message translates to:
  /// **'{fecha} · Evento del {evento}'**
  String pagoDeEvento(String fecha, String evento);

  /// No description provided for @eventoGananciaDetalle.
  ///
  /// In es, this message translates to:
  /// **'{fecha} · Cobrado {cobrado} · Gastos {gastos}'**
  String eventoGananciaDetalle(String fecha, String cobrado, String gastos);

  /// No description provided for @cifraOculta.
  ///
  /// In es, this message translates to:
  /// **'Oculto'**
  String get cifraOculta;

  /// No description provided for @maquetaAdornos.
  ///
  /// In es, this message translates to:
  /// **'Adornos rápidos'**
  String get maquetaAdornos;

  /// No description provided for @adornoNuevo.
  ///
  /// In es, this message translates to:
  /// **'Nuevo adorno'**
  String get adornoNuevo;

  /// No description provided for @adornoTipo.
  ///
  /// In es, this message translates to:
  /// **'Tipo'**
  String get adornoTipo;

  /// No description provided for @adornoColores.
  ///
  /// In es, this message translates to:
  /// **'Colores (uno o dos)'**
  String get adornoColores;

  /// No description provided for @adornoModo.
  ///
  /// In es, this message translates to:
  /// **'Cómo cuenta en la cotización'**
  String get adornoModo;

  /// No description provided for @adornoRamo.
  ///
  /// In es, this message translates to:
  /// **'Ramo de flores'**
  String get adornoRamo;

  /// No description provided for @adornoRacimo.
  ///
  /// In es, this message translates to:
  /// **'Racimo de globos'**
  String get adornoRacimo;

  /// No description provided for @adornoColumna.
  ///
  /// In es, this message translates to:
  /// **'Columna de globos'**
  String get adornoColumna;

  /// No description provided for @adornoGuirnalda.
  ///
  /// In es, this message translates to:
  /// **'Guirnalda de globos'**
  String get adornoGuirnalda;

  /// No description provided for @adornoLazo.
  ///
  /// In es, this message translates to:
  /// **'Lazo'**
  String get adornoLazo;

  /// No description provided for @colorAzulNoche.
  ///
  /// In es, this message translates to:
  /// **'Azul noche'**
  String get colorAzulNoche;

  /// No description provided for @colorLila.
  ///
  /// In es, this message translates to:
  /// **'Lila suave'**
  String get colorLila;

  /// No description provided for @colorMenta.
  ///
  /// In es, this message translates to:
  /// **'Menta'**
  String get colorMenta;

  /// No description provided for @colorAmbar.
  ///
  /// In es, this message translates to:
  /// **'Ámbar'**
  String get colorAmbar;

  /// No description provided for @colorCoral.
  ///
  /// In es, this message translates to:
  /// **'Coral'**
  String get colorCoral;

  /// No description provided for @colorBlanco.
  ///
  /// In es, this message translates to:
  /// **'Blanco'**
  String get colorBlanco;

  /// No description provided for @adornoModoVisual.
  ///
  /// In es, this message translates to:
  /// **'Solo visual (\$0)'**
  String get adornoModoVisual;

  /// No description provided for @adornoModoEnlazado.
  ///
  /// In es, this message translates to:
  /// **'Artículo del catálogo'**
  String get adornoModoEnlazado;

  /// No description provided for @adornoModoEstimado.
  ///
  /// In es, this message translates to:
  /// **'Precio estimado'**
  String get adornoModoEstimado;

  /// No description provided for @adornoModoVisualAyuda.
  ///
  /// In es, this message translates to:
  /// **'Se ve en la maqueta y en la imagen, pero no suma ni pasa a la cotización.'**
  String get adornoModoVisualAyuda;

  /// No description provided for @adornoModoEnlazadoAyuda.
  ///
  /// In es, this message translates to:
  /// **'Cuenta como una unidad del artículo, con su precio y su stock del día.'**
  String get adornoModoEnlazadoAyuda;

  /// No description provided for @adornoModoEstimadoAyuda.
  ///
  /// In es, this message translates to:
  /// **'Suma al presupuesto y llega a la cotización marcado como precio estimado.'**
  String get adornoModoEstimadoAyuda;

  /// No description provided for @adornoArticulo.
  ///
  /// In es, this message translates to:
  /// **'Artículo'**
  String get adornoArticulo;

  /// No description provided for @adornoSinArticulos.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay artículos activos en el catálogo.'**
  String get adornoSinArticulos;

  /// No description provided for @adornoPrecio.
  ///
  /// In es, this message translates to:
  /// **'Precio estimado por unidad'**
  String get adornoPrecio;

  /// No description provided for @adornoFaltaColor.
  ///
  /// In es, this message translates to:
  /// **'Elige uno o dos colores.'**
  String get adornoFaltaColor;

  /// No description provided for @adornoFaltaArticulo.
  ///
  /// In es, this message translates to:
  /// **'Elige el artículo del catálogo.'**
  String get adornoFaltaArticulo;

  /// No description provided for @adornoFaltaPrecio.
  ///
  /// In es, this message translates to:
  /// **'Escribe un precio mayor que \$0 y hasta \$1.000.000,00.'**
  String get adornoFaltaPrecio;

  /// No description provided for @adornoColocar.
  ///
  /// In es, this message translates to:
  /// **'Colocar'**
  String get adornoColocar;

  /// No description provided for @adornoSoloVisual.
  ///
  /// In es, this message translates to:
  /// **'Solo dibujo'**
  String get adornoSoloVisual;

  /// No description provided for @precioEstimadoEtiqueta.
  ///
  /// In es, this message translates to:
  /// **'Precio estimado'**
  String get precioEstimadoEtiqueta;

  /// No description provided for @confirmarPrecio.
  ///
  /// In es, this message translates to:
  /// **'Confirmar precio'**
  String get confirmarPrecio;

  /// No description provided for @confirmarPrecioAyuda.
  ///
  /// In es, this message translates to:
  /// **'Escribe el precio final: la línea deja de estar marcada como estimada.'**
  String get confirmarPrecioAyuda;

  /// No description provided for @precioConfirmado.
  ///
  /// In es, this message translates to:
  /// **'Precio confirmado.'**
  String get precioConfirmado;

  /// No description provided for @adornoConLazo.
  ///
  /// In es, this message translates to:
  /// **'Con lazo'**
  String get adornoConLazo;

  /// No description provided for @adornoConLazoAyuda.
  ///
  /// In es, this message translates to:
  /// **'Añade un lazo del segundo color en la base.'**
  String get adornoConLazoAyuda;

  /// No description provided for @exportarTitulo.
  ///
  /// In es, this message translates to:
  /// **'¿Cómo quieres compartir la maqueta?'**
  String get exportarTitulo;

  /// No description provided for @exportarJpeg.
  ///
  /// In es, this message translates to:
  /// **'Imagen para WhatsApp'**
  String get exportarJpeg;

  /// No description provided for @exportarJpegAyuda.
  ///
  /// In es, this message translates to:
  /// **'JPEG de 1080 px con tu logo y el nombre del negocio.'**
  String get exportarJpegAyuda;

  /// No description provided for @exportarPdf.
  ///
  /// In es, this message translates to:
  /// **'Plano en PDF A4'**
  String get exportarPdf;

  /// No description provided for @exportarPdfAyuda.
  ///
  /// In es, this message translates to:
  /// **'Ficha con cantidades, acabados, medidas y ubicación de cada elemento.'**
  String get exportarPdfAyuda;

  /// No description provided for @exportarMedidasAyuda.
  ///
  /// In es, this message translates to:
  /// **'Medidas del espacio (opcionales). Sin ellas, la ficha indica solo la zona de cada elemento.'**
  String get exportarMedidasAyuda;

  /// No description provided for @exportarAncho.
  ///
  /// In es, this message translates to:
  /// **'Ancho'**
  String get exportarAncho;

  /// No description provided for @exportarFondo.
  ///
  /// In es, this message translates to:
  /// **'Fondo'**
  String get exportarFondo;

  /// No description provided for @exportarMedidaInvalida.
  ///
  /// In es, this message translates to:
  /// **'Escribe metros entre 0,5 y 200, por ejemplo 6,5.'**
  String get exportarMedidaInvalida;

  /// No description provided for @exportarGenerarPdf.
  ///
  /// In es, this message translates to:
  /// **'Generar PDF'**
  String get exportarGenerarPdf;

  /// No description provided for @maquetaNoGeneraPdf.
  ///
  /// In es, this message translates to:
  /// **'No se pudo generar el PDF. Inténtalo de nuevo.'**
  String get maquetaNoGeneraPdf;

  /// No description provided for @planoTitulo.
  ///
  /// In es, this message translates to:
  /// **'Plano de la decoración'**
  String get planoTitulo;

  /// No description provided for @planoTituloDocumento.
  ///
  /// In es, this message translates to:
  /// **'Plano · {negocio}'**
  String planoTituloDocumento(String negocio);

  /// No description provided for @planoSinMedidas.
  ///
  /// In es, this message translates to:
  /// **'Sin medidas del espacio: la ubicación se indica por zonas.'**
  String get planoSinMedidas;

  /// No description provided for @planoMedidas.
  ///
  /// In es, this message translates to:
  /// **'Espacio: {medidas}. Medidas aproximadas, como guía visual; no es un plano técnico.'**
  String planoMedidas(String medidas);

  /// No description provided for @planoAnchoEspacio.
  ///
  /// In es, this message translates to:
  /// **'{metros} de ancho'**
  String planoAnchoEspacio(String metros);

  /// No description provided for @planoFondoEspacio.
  ///
  /// In es, this message translates to:
  /// **'{metros} de fondo'**
  String planoFondoEspacio(String metros);

  /// No description provided for @planoEspacioTitulo.
  ///
  /// In es, this message translates to:
  /// **'Maqueta del espacio'**
  String get planoEspacioTitulo;

  /// No description provided for @planoAdornosTitulo.
  ///
  /// In es, this message translates to:
  /// **'Adornos (capa adicional)'**
  String get planoAdornosTitulo;

  /// No description provided for @planoSinEspacio.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay artículos del espacio en la maqueta.'**
  String get planoSinEspacio;

  /// No description provided for @planoColElemento.
  ///
  /// In es, this message translates to:
  /// **'Elemento'**
  String get planoColElemento;

  /// No description provided for @planoColCantidad.
  ///
  /// In es, this message translates to:
  /// **'Cant.'**
  String get planoColCantidad;

  /// No description provided for @planoColAcabado.
  ///
  /// In es, this message translates to:
  /// **'Acabado'**
  String get planoColAcabado;

  /// No description provided for @planoColMedida.
  ///
  /// In es, this message translates to:
  /// **'Medida'**
  String get planoColMedida;

  /// No description provided for @planoColUbicacion.
  ///
  /// In es, this message translates to:
  /// **'Ubicación propuesta'**
  String get planoColUbicacion;

  /// No description provided for @planoColSubtotal.
  ///
  /// In es, this message translates to:
  /// **'Subtotal'**
  String get planoColSubtotal;

  /// No description provided for @planoDelCatalogo.
  ///
  /// In es, this message translates to:
  /// **'Del catálogo'**
  String get planoDelCatalogo;

  /// No description provided for @planoPiezaPropia.
  ///
  /// In es, this message translates to:
  /// **'Pieza propia'**
  String get planoPiezaPropia;

  /// No description provided for @planoConLazo.
  ///
  /// In es, this message translates to:
  /// **'con lazo'**
  String get planoConLazo;

  /// No description provided for @planoAncho.
  ///
  /// In es, this message translates to:
  /// **'≈ {metros} de ancho'**
  String planoAncho(String metros);

  /// No description provided for @planoDesdeIzquierda.
  ///
  /// In es, this message translates to:
  /// **'{metros} desde la izquierda'**
  String planoDesdeIzquierda(String metros);

  /// No description provided for @planoDesdeFondo.
  ///
  /// In es, this message translates to:
  /// **'{metros} desde el fondo'**
  String planoDesdeFondo(String metros);

  /// No description provided for @zonaFondo.
  ///
  /// In es, this message translates to:
  /// **'Fondo'**
  String get zonaFondo;

  /// No description provided for @zonaCentro.
  ///
  /// In es, this message translates to:
  /// **'Centro'**
  String get zonaCentro;

  /// No description provided for @zonaFrente.
  ///
  /// In es, this message translates to:
  /// **'Frente'**
  String get zonaFrente;

  /// No description provided for @ladoIzquierda.
  ///
  /// In es, this message translates to:
  /// **'izquierda'**
  String get ladoIzquierda;

  /// No description provided for @ladoDerecha.
  ///
  /// In es, this message translates to:
  /// **'derecha'**
  String get ladoDerecha;

  /// No description provided for @planoArticulos.
  ///
  /// In es, this message translates to:
  /// **'Artículos'**
  String get planoArticulos;

  /// No description provided for @planoEnvio.
  ///
  /// In es, this message translates to:
  /// **'Envío y montaje'**
  String get planoEnvio;

  /// No description provided for @planoTotal.
  ///
  /// In es, this message translates to:
  /// **'Total'**
  String get planoTotal;

  /// No description provided for @planoPresupuesto.
  ///
  /// In es, this message translates to:
  /// **'Presupuesto del cliente'**
  String get planoPresupuesto;

  /// No description provided for @planoNotaEstimado.
  ///
  /// In es, this message translates to:
  /// **'({etiqueta}): precio por confirmar con el negocio.'**
  String planoNotaEstimado(String etiqueta);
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
