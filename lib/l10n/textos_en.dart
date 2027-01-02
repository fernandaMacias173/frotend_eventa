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

  @override
  String get navInicio => 'Home';

  @override
  String get navAgenda => 'Calendar';

  @override
  String get navCotizador => 'Quotes';

  @override
  String get navCatalogo => 'Catalog';

  @override
  String get navClientes => 'Clients';

  @override
  String get tituloCatalogo => 'Catalog & Portfolio';

  @override
  String get tituloClientes => 'Clients & Finances';

  @override
  String get perfilNegocio => 'Business profile';

  @override
  String get menuSeguridad => 'Security';

  @override
  String get menuSoporte => 'Support';

  @override
  String get menuPrivacidad => 'Privacy & account';

  @override
  String get menuAcercaDe => 'About EventaFlex';

  @override
  String get menuCerrarSesion => 'Sign out';

  @override
  String get menuGuia => 'How this section works';

  @override
  String get menuPerfil => 'Profile menu';

  @override
  String get menuTuCuenta => 'Your account';

  @override
  String volverA(String seccion) {
    return 'Back to $seccion';
  }

  @override
  String get guiaEntendido => 'Got it';

  @override
  String get cambiarAModoClaro => 'Switch to light mode';

  @override
  String get cambiarAModoOscuro => 'Switch to dark mode';

  @override
  String get guiaInicio =>
      'Here you see what\'s urgent today: alerts, what you\'re owed and how much you\'re earning this month. Tap an alert to open the event.';

  @override
  String get guiaAgenda =>
      'Green: there\'s room. Yellow: almost full. Red: date blocked. Tap a day to see its events. A Draft doesn\'t take up capacity until you record a deposit.';

  @override
  String get guiaCotizador =>
      'Choose a client and date and add items: the total is calculated automatically. When saved it\'s a Draft; with a deposit it becomes a Partial booking and the date is blocked.';

  @override
  String get guiaCatalogo =>
      'Create your items with how you charge for them (unit, hour, day or package). From here you also create the PDF catalog to send by WhatsApp.';

  @override
  String get guiaClientes =>
      'Your clients are sorted automatically into New, Returning or VIP based on their events. Open one to see what they owe you or quote them again.';

  @override
  String get guiaPerfil =>
      'Business details, logo, guarantee clauses and daily production limit. What you save here appears on your quotes and catalogs.';

  @override
  String saludoNegocio(String nombre) {
    return 'Hi, $nombre';
  }

  @override
  String get saludoNavidad => 'Happy holidays';

  @override
  String get saludoSanValentin => 'Happy Valentine\'s Day';

  @override
  String get saludoDiaMadre => 'Happy Mother\'s Day';

  @override
  String get atajoCotizar => 'Quote';

  @override
  String get atajoCotizarDescripcion => 'New quote';

  @override
  String get atajoArticulo => 'Item';

  @override
  String get atajoArticuloDescripcion => 'Add item';

  @override
  String get atajoCliente => 'Client';

  @override
  String get atajoClienteDescripcion => 'New client';

  @override
  String get atajoPerfil => 'Profile';

  @override
  String get metricaPorCobrar => 'To collect (bookings)';

  @override
  String get metricaPorCobrarVacia =>
      'You have no balances to collect on your bookings.';

  @override
  String get metricaPendientes => 'Pending quotes';

  @override
  String get metricaPendientesVacia =>
      'You have no pending quotes. Create one in Quotes.';

  @override
  String get metricaClientes => 'Clients · VIP';

  @override
  String get metricaClientesVacia =>
      'You don\'t have any clients yet. They\'re added when you quote or from Clients & Finances.';

  @override
  String get seguimientoPendientesAyuda =>
      'Drafts and sent quotes from every date, including earlier months. Tap one to open it in Quotes.';

  @override
  String get seguimientoPorCobrarAyuda =>
      'Balances of your partial bookings by client. Tap the client to see their profile or an event to open its quote.';

  @override
  String get seguimientoFechaPasada => 'This date has passed';

  @override
  String get seguimientoSinCliente => 'No client';

  @override
  String seguimientoDetalle(String fecha, String total) {
    return '$fecha · Total $total';
  }

  @override
  String seguimientoSaldoEvento(String fecha, String saldo, String total) {
    return '$fecha · Balance $saldo of $total';
  }

  @override
  String proximosEventos(String cantidad) {
    return 'Upcoming booked events ($cantidad)';
  }

  @override
  String get proximosVacio =>
      'No booked events yet. Record a payment in the Calendar to book a date.';

  @override
  String proximoDetalle(String fecha, String saldo) {
    return '$fecha · Balance $saldo';
  }

  @override
  String get gananciaNetaReal => 'Real Net Profit';

  @override
  String errorLeerGastos(String error) {
    return 'We couldn\'t read the expenses: $error';
  }

  @override
  String get finanzasCobrado => 'Collected';

  @override
  String get finanzasGastos => 'Expenses';

  @override
  String get alertasTitulo => 'Alerts';

  @override
  String get alertasVacio => 'All good';

  @override
  String get alertasVacioDetalle =>
      'No urgent events or payments in the next few days.';

  @override
  String alertaConflictoStock(String fecha) {
    return 'Stock conflict on $fecha';
  }

  @override
  String alertaConflictoStockDetalle(
    String articulo,
    String usado,
    String total,
  ) {
    return '$articulo: you booked $usado and you only have $total.';
  }

  @override
  String get alertaUnArticulo => 'An item';

  @override
  String alertaConflictoProduccion(String fecha) {
    return 'Production conflict on $fecha';
  }

  @override
  String alertaConflictoProduccionDetalle(String pedidos, String limite) {
    return 'There are $pedidos orders and your limit is $limite per day.';
  }

  @override
  String get alertaParaHoy => 'For today';

  @override
  String alertaVencidoDesde(String fecha) {
    return 'Overdue since $fecha';
  }

  @override
  String alertaCobrarSaldo(String cliente, String monto) {
    return 'Collect balance from $cliente: $monto';
  }

  @override
  String alertaCobrarSaldoDetalle(String cuando, String fecha) {
    return 'Event $cuando ($fecha).';
  }

  @override
  String alertaEventoProximo(String cuando, String cliente) {
    return '$cuando: event for $cliente';
  }

  @override
  String get cuandoHoy => 'Today';

  @override
  String get cuandoManana => 'Tomorrow';

  @override
  String cuandoEnDias(String dias) {
    return 'In $dias days';
  }

  @override
  String get recordarSaldoWhatsapp => 'Remind about the balance on WhatsApp';

  @override
  String get notificacionesActivadas => 'Notifications turned on.';

  @override
  String get notificacionesLuego =>
      'You can turn them on later in your phone settings.';

  @override
  String get notificacionesActivar => 'Turn on notifications';

  @override
  String get notificacionesActivarDetalle =>
      'So we can let you know about events, payments and reminders even when the app is closed.';

  @override
  String get botonActivar => 'Turn on';

  @override
  String get botonNuevo => 'New';

  @override
  String get botonReintentar => 'Retry';

  @override
  String noSePudoActualizar(String error) {
    return 'Couldn\'t update. $error';
  }

  @override
  String noSePudoEliminar(String error) {
    return 'Couldn\'t delete. $error';
  }

  @override
  String get recordatoriosTitulo => 'Reminders';

  @override
  String get recordatoriosVacio => 'No pending reminders.';

  @override
  String get recordatorioVencido => 'overdue';

  @override
  String get recordatorioEliminar => 'Delete reminder';

  @override
  String get recordatorioEliminado => 'Reminder deleted.';

  @override
  String get recordatorioGuardado => 'Reminder saved.';

  @override
  String recordatorioNoGuardado(String error) {
    return 'Couldn\'t save the reminder. $error';
  }

  @override
  String get recordatorioNuevo => 'New reminder';

  @override
  String get recordatorioAyuda =>
      'We\'ll remind you with a notification on your phone, even without internet.';

  @override
  String get recordatorioQue => 'What do you need to remember?';

  @override
  String get recordatorioDia => 'Day';

  @override
  String get recordatorioHora => 'Time';

  @override
  String get recordatorioEvento => 'Event (optional)';

  @override
  String get recordatorioSinEvento => 'No event';

  @override
  String get recordatorioGuardar => 'Save reminder';

  @override
  String get recordatorioSugerencia1 => 'Buy supplies';

  @override
  String get recordatorioSugerencia2 => 'Confirm the cake design';

  @override
  String get recordatorioSugerencia3 => 'Collect the remaining 50% balance';

  @override
  String get recordatorioVacio => 'Write what you need to remember.';

  @override
  String recordatorioMaximo(String maximo) {
    return 'Maximum $maximo characters.';
  }

  @override
  String get entregasTitulo => 'Today and tomorrow: deliveries and pickups';

  @override
  String get entregasVacio => 'Nothing to deliver or pick up';

  @override
  String get entregasVacioDetalle =>
      'Here you\'ll see today\'s and tomorrow\'s booked events, and the multi-day rentals due for pickup.';

  @override
  String movimientoEntrega(String cliente) {
    return 'Delivery · $cliente';
  }

  @override
  String movimientoRetiro(String cliente) {
    return 'Pickup · $cliente';
  }

  @override
  String checklistProgreso(String hechas, String total) {
    return 'Checklist $hechas/$total';
  }

  @override
  String get sinChecklist => 'No checklist';

  @override
  String get cierreRecogido => 'Picked up';

  @override
  String get cierreCerrado => 'Closed';

  @override
  String get cierreMarcarRecogido => 'Mark as picked up';

  @override
  String get cierreMarcarCerrado => 'Mark as closed';

  @override
  String cierreDeshacer(String estado) {
    return '$estado · Undo';
  }

  @override
  String get avisarWhatsapp => 'Notify on WhatsApp';

  @override
  String get conexionSinRed =>
      'Offline. Your changes are saved on your phone and will be sent when you\'re back online.';

  @override
  String get conexionSincronizando => 'Back online. Syncing your changes…';

  @override
  String get conexionSincronizado => 'Everything is synced.';

  @override
  String get conexionPendiente =>
      'Some changes are still pending; they\'ll be sent automatically.';

  @override
  String get perfilSubtitulo =>
      'Update your details and the terms of your services.';

  @override
  String get perfilNoEncontrado =>
      'We couldn\'t find your business profile. One won\'t be created automatically.';

  @override
  String get perfilSuspendido =>
      'Your business is suspended. You can\'t edit the profile.';

  @override
  String get perfilNombre => 'Business name';

  @override
  String get perfilTelefono => 'Business phone';

  @override
  String perfilLimiteAyuda(String ayuda) {
    return '$ayuda Use 0 for no limit.';
  }

  @override
  String get perfilClausulas => 'Guarantee clauses';

  @override
  String get perfilSinClausulas => 'You haven\'t added any clauses yet.';

  @override
  String perfilClausula(String numero) {
    return 'Clause $numero';
  }

  @override
  String perfilQuitarClausula(String numero) {
    return 'Remove clause $numero';
  }

  @override
  String get perfilAnadirClausula => 'Add clause';

  @override
  String get perfilGuardando => 'Saving…';

  @override
  String get perfilGuardar => 'Save changes';

  @override
  String get perfilGuardado => 'Profile saved.';

  @override
  String get perfilCategoriasAplicadas =>
      'Industry categories applied. Review them and tap Save.';

  @override
  String get perfilCompletaCampo => 'Fill in this field.';

  @override
  String get perfilLimiteInvalido =>
      'Enter a whole number equal to or greater than 0.';

  @override
  String get logoTitulo => 'Your business logo';

  @override
  String get logoAyuda =>
      'It will appear on your profile, catalog and quotes. PNG, JPG or WEBP up to 500 KB.';

  @override
  String get logoDelNegocio => 'Business logo';

  @override
  String get logoNoSeMuestra => 'The logo couldn\'t be shown.';

  @override
  String get logoSinLogo => 'No business logo.';

  @override
  String get logoSubiendo => 'Uploading logo…';

  @override
  String get logoCambiar => 'Change logo';

  @override
  String get logoElegir => 'Choose logo';

  @override
  String get logoActualizado => 'Logo updated.';

  @override
  String get logoNoActualizado => 'The logo couldn\'t be updated.';

  @override
  String get logoSinGaleria => 'The gallery couldn\'t be opened.';

  @override
  String get rubroTitulo => 'Business type';

  @override
  String get rubroElige => 'Choose your business type.';

  @override
  String get rubroEscribe => 'Type your business type';

  @override
  String get rubroEligeOEscribe => 'Choose or type your business type.';

  @override
  String get rubroMobiliario => 'Events & Furniture Rental';

  @override
  String get rubroReposteria => 'Bakery & Desserts';

  @override
  String get rubroCatering => 'Catering & Banquets';

  @override
  String get rubroDecoracion => 'Decoration';

  @override
  String get rubroOtro => 'Other (custom)';

  @override
  String maximoCaracteres(String maximo) {
    return 'Use at most $maximo characters.';
  }

  @override
  String get categoriasTitulo => 'Your business categories';

  @override
  String get categoriasAyuda =>
      'They organize your catalog and quotes. You can create as many as you need.';

  @override
  String get categoriasVacio => 'You haven\'t added any categories yet.';

  @override
  String categoriaQuitar(String categoria) {
    return 'Remove $categoria';
  }

  @override
  String get categoriaNueva => 'New category';

  @override
  String get categoriaAnadir => 'Add category';

  @override
  String get categoriasSugeridas =>
      'Add suggested categories for your business type';

  @override
  String get categoriaEscribe => 'Type the category name.';

  @override
  String categoriaMaximo(String maximo) {
    return 'You can have up to $maximo categories.';
  }

  @override
  String get categoriaRepetida => 'That category already exists.';

  @override
  String get limiteMontajes => 'Maximum setups per day';

  @override
  String get limiteMontajesMobiliario =>
      'Events your team can set up and deliver on the same day.';

  @override
  String get limiteMontajesDecoracion =>
      'Decorations you can set up on site on the same day.';

  @override
  String get limitePedidos => 'Maximum orders per day';

  @override
  String get limitePedidosAyuda =>
      'Orders (cakes, desserts, dessert tables) your kitchen can prepare on the same day.';

  @override
  String get limiteBanquetes => 'Maximum banquets per day';

  @override
  String get limiteBanquetesAyuda =>
      'Events your kitchen and staff can handle on the same day.';

  @override
  String get limiteServicios => 'Maximum orders or services per day';

  @override
  String get limiteServiciosAyuda => 'Jobs you can handle on the same day.';

  @override
  String get seguridadGuardada => 'Security preference saved.';

  @override
  String get seguridadSinSesion => 'Sign in to set up security.';

  @override
  String get seguridadTitulo => 'Fingerprint or PIN lock';

  @override
  String get seguridadAyuda =>
      'Uses the fingerprint, face or PIN/pattern your phone already has. EventaFlex doesn\'t store or see your fingerprint or PIN.';

  @override
  String get seguridadNoDisponible =>
      'This phone has no fingerprint or PIN set up. Turn it on in your phone settings to use the lock.';

  @override
  String get seguridadBloquearApp => 'Lock when opening the app';

  @override
  String get seguridadBloquearAppAyuda =>
      'Asks for your fingerprint or PIN when you open the app and after 2 minutes away.';

  @override
  String get seguridadFinanzas => 'Protect Finances';

  @override
  String get seguridadFinanzasAyuda =>
      'Hides profits and the Monthly cash until you confirm it\'s you.';

  @override
  String get seguridadNota =>
      'If the sensor fails, you can sign out from the lock screen and sign back in with your password. This setting only applies to this phone.';

  @override
  String get candadoTitulo => 'EventaFlex is locked';

  @override
  String get candadoAyuda => 'Use your fingerprint or phone PIN to get in.';

  @override
  String get candadoDesbloquear => 'Unlock';

  @override
  String get candadoSalir => 'Sign out and sign in with password';

  @override
  String get candadoFinanzas => 'Finances protected';

  @override
  String get candadoFinanzasAyuda =>
      'Profits and Monthly cash are hidden. Unlock them with your fingerprint or PIN.';

  @override
  String get candadoVerFinanzas => 'Show finances';

  @override
  String get acercaLema =>
      'Quote, schedule and get paid for your events in one place.';

  @override
  String get acercaVersion => 'Version';

  @override
  String get acercaAutoria => 'Author';

  @override
  String get acercaAnio => 'Year';

  @override
  String acercaDerechos(String anio) {
    return '© $anio EventaFlex. All rights reserved.';
  }

  @override
  String get acercaLicencias =>
      'Montserrat is distributed under the SIL Open Font License. Open-source libraries keep their own licenses.';

  @override
  String get acercaVerLicencias => 'View third-party licenses';

  @override
  String get legalDocumentos => 'Legal documents';

  @override
  String get legalTerminos => 'Terms and Conditions';

  @override
  String get legalPrivacidad => 'Privacy Policy';

  @override
  String get legalSoloEspanol =>
      'Legal documents are shown in Spanish until their English version has been legally reviewed.';

  @override
  String legalDerechos(String correo) {
    return 'To exercise your rights (LOPDP), write to $correo.';
  }

  @override
  String get legalCerrar => 'Close';

  @override
  String get eliminarTitulo => 'Delete account';

  @override
  String get eliminarSoloTelefono =>
      'To delete your account and all your data, use the EventaFlex app on your phone: there we\'ll ask you to confirm twice and enter your password.';

  @override
  String get eliminarAyuda =>
      'Permanently deletes your business and all your data. We\'ll ask you to confirm twice and enter your password.';

  @override
  String get eliminarBoton => 'Delete my account and data';

  @override
  String get eliminarEnCurso =>
      'Deleting your data. Don\'t close the app until it finishes.';

  @override
  String get eliminarPregunta => 'Delete your account and data?';

  @override
  String get eliminarDetalle =>
      'Your business, catalog, clients, events, recorded payments, expenses, support requests, images and user account will be deleted forever. This can\'t be undone.';

  @override
  String get botonCancelar => 'Cancel';

  @override
  String get botonContinuar => 'Continue';

  @override
  String get eliminarHecho => 'Your account and all your data were deleted.';

  @override
  String get eliminarPorCorreo => 'Request by email';

  @override
  String eliminarPorCorreoDetalle(String correo) {
    return 'Automatic deletion from the app isn\'t available yet. To delete your account and all your data, write from your account\'s email to $correo with the subject \"Eliminar mi cuenta\". Your data hasn\'t been deleted yet.';
  }

  @override
  String get eliminarConfirmacion => 'Final confirmation';

  @override
  String eliminarEscribePalabra(String palabra) {
    return 'Type $palabra and your password to confirm.';
  }

  @override
  String get eliminarPalabra => 'Confirmation word';

  @override
  String get contrasena => 'Password';

  @override
  String get eliminarDefinitivo => 'Delete permanently';

  @override
  String soporteEnviada(String referencia) {
    return 'Request $referencia sent. We\'ll reply here and through your contact details.';
  }

  @override
  String soportePendiente(String referencia) {
    return 'Request $referencia saved. It will be sent when you\'re back online.';
  }

  @override
  String soporteNoEnviada(String error) {
    return 'The request couldn\'t be sent. $error';
  }

  @override
  String get soporteNueva => 'New request';

  @override
  String get soporteTipo => 'Type of problem';

  @override
  String get soporteQueFalla => 'What\'s not working?';

  @override
  String get soporteEmergencia => 'Urgency level';

  @override
  String get soporteQuePaso => 'What happened?';

  @override
  String get soporteQuePasoAyuda =>
      'What you were doing, what you saw and since when.';

  @override
  String get soporteTelefono => 'Contact phone or WhatsApp (optional)';

  @override
  String soporteRespuestaCorreo(String correo) {
    return 'We\'ll reply here or to $correo.';
  }

  @override
  String get soporteEnviar => 'Send request';

  @override
  String get soporteTusSolicitudes => 'Your requests';

  @override
  String get soporteSinSolicitudes => 'You haven\'t sent any requests yet.';

  @override
  String get soporteEnviando => 'Sending…';

  @override
  String soporteRespuesta(String respuesta) {
    return 'Reply: $respuesta';
  }

  @override
  String soporteTicket(String estado, String fecha, String referencia) {
    return '$estado · $fecha · Ref. $referencia';
  }

  @override
  String get ticketAbierta => 'Open';

  @override
  String get ticketRespondida => 'Answered';

  @override
  String get ticketCerrada => 'Closed';

  @override
  String get soporteCategoriaTecnico => 'Technical problem';

  @override
  String get soporteCategoriaCobro => 'Charges or payments';

  @override
  String get soporteCategoriaAcceso => 'Account access';

  @override
  String get soporteCategoriaConsulta => 'General question';

  @override
  String get soportePrioridadCritica => 'Critical';

  @override
  String get soportePrioridadMedia => 'Medium';

  @override
  String get soportePrioridadBaja => 'Low';

  @override
  String get soportePrioridadCriticaAyuda =>
      'I can\'t work or I have an event today.';

  @override
  String get soportePrioridadMediaAyuda =>
      'Something\'s wrong, but I can keep working.';

  @override
  String get soportePrioridadBajaAyuda => 'Question or suggestion, no rush.';

  @override
  String soporteMensajeCorto(String minimo) {
    return 'Tell us what happened (at least $minimo characters).';
  }

  @override
  String get soporteTelefonoVacio =>
      'Enter a phone or WhatsApp number to reach you.';

  @override
  String get soporteTelefonoInvalido =>
      'Check the number: use only digits, spaces, + or hyphens.';

  @override
  String get notifRecordatorio => 'EventaFlex reminder';

  @override
  String notifEventoDe(String cliente) {
    return 'Event for $cliente';
  }

  @override
  String notifVispera(String cliente) {
    return 'Tomorrow: event for $cliente';
  }

  @override
  String get notifVisperaDetalle =>
      'Check the logistics sheet in the Calendar.';

  @override
  String notifSaldo(String cliente) {
    return 'Balance due from $cliente';
  }

  @override
  String notifSaldoDetalle(String monto, String fecha) {
    return 'Collect $monto before the event on $fecha.';
  }

  @override
  String get subtipoSincronizacion => 'My data isn\'t syncing';

  @override
  String get subtipoAlmacenamiento => 'Storage or memory problem';

  @override
  String get subtipoRed => 'Connection or network problem';

  @override
  String get subtipoOtro => 'Other technical problem';

  @override
  String get estadoBorrador => 'Draft';

  @override
  String get estadoEnviada => 'Sent';

  @override
  String get estadoReservaParcial => 'Partial booking';

  @override
  String get estadoConfirmada => 'Confirmed';

  @override
  String get estadoFinalizada => 'Completed';

  @override
  String get estadoCancelada => 'Cancelled';

  @override
  String get filtroTodos => 'All';

  @override
  String get nivelDisponible => 'Available';

  @override
  String get nivelCasiLleno => 'Almost full';

  @override
  String get nivelLleno => 'Full';

  @override
  String get nivelConflicto => 'Conflict';

  @override
  String nivelPorcentaje(String nivel, String porcentaje) {
    return '$nivel · $porcentaje %';
  }

  @override
  String produccionDia(String pedidos, String limite) {
    return 'Production $pedidos/$limite';
  }

  @override
  String produccionDiaLlena(String pedidos, String limite) {
    return 'Production $pedidos/$limite · Full';
  }

  @override
  String get diaSinEventos => 'no events';

  @override
  String diaAlquilerEnCurso(String nivel) {
    return '$nivel, rental in progress';
  }

  @override
  String diaUnEvento(String nivel) {
    return '$nivel, 1 event';
  }

  @override
  String diaEventos(String nivel, String cantidad) {
    return '$nivel, $cantidad events';
  }

  @override
  String get etiquetaXv => 'Sweet 15';

  @override
  String get etiquetaBoda => 'Wedding';

  @override
  String get etiquetaBabyShower => 'Baby shower';

  @override
  String get etiquetaRevelacion => 'Gender reveal';

  @override
  String get etiquetaCumple => 'Birthday';

  @override
  String get etiquetaBautizo => 'Baptism';

  @override
  String get etiquetaComunion => 'Communion';

  @override
  String get etiquetaConfirmacion => 'Confirmation';

  @override
  String get etiquetaGraduacion => 'Graduation';

  @override
  String get etiquetaAniversario => 'Anniversary';

  @override
  String get etiquetaDespedida => 'Farewell';

  @override
  String get etiquetaCorporativo => 'Corporate';

  @override
  String get etiquetaNavidad => 'Christmas';

  @override
  String get etiquetaPastel => 'Cake';

  @override
  String get etiquetaBocaditos => 'Snacks';

  @override
  String get etiquetaCatering => 'Catering';

  @override
  String get etiquetaFiesta => 'Party';

  @override
  String get etiquetaEvento => 'Event';

  @override
  String get mesAnterior => 'Previous month';

  @override
  String get mesSiguiente => 'Next month';

  @override
  String get semanaAnterior => 'Previous week';

  @override
  String get semanaSiguiente => 'Next week';

  @override
  String get formatoMes => 'Month';

  @override
  String get formatoSemana => 'Week';

  @override
  String mesAnio(String mes, String anio) {
    return '$mes $anio';
  }

  @override
  String get fechaPasada => 'Past date';

  @override
  String get agendarEsteDia => 'Book on this day';

  @override
  String get agendarOtroEsteDia => 'Book another event on this day';

  @override
  String get alquileresEnCurso => 'Rentals in progress';

  @override
  String desdeFecha(String fecha) {
    return 'Since $fecha';
  }

  @override
  String get avisoConflictoDia =>
      'This day exceeds your capacity. Review the bookings and cancel or reschedule one to fix it.';

  @override
  String get vacioFiltro => 'No event on this day has that status.';

  @override
  String get vacioPasado => 'There were no events on this day.';

  @override
  String get vacioLibre => 'Free day. Book an event to start quoting.';

  @override
  String get unEvento => '1 event';

  @override
  String variosEventos(String cantidad) {
    return '$cantidad events';
  }

  @override
  String get unArticulo => '1 item';

  @override
  String variosArticulos(String cantidad) {
    return '$cantidad items';
  }

  @override
  String horaValor(String hora) {
    return 'Time: $hora';
  }

  @override
  String get articulosReservados => 'Booked items';

  @override
  String totalValor(String monto) {
    return 'Total $monto';
  }

  @override
  String saldoValor(String monto) {
    return 'Balance $monto';
  }

  @override
  String pagadoValor(String monto) {
    return 'Paid $monto';
  }

  @override
  String get pagadoCompleto => 'Paid in full';

  @override
  String cobradoPorcentaje(String porcentaje) {
    return 'Collected $porcentaje %';
  }

  @override
  String get verFichaCompleta => 'View full details';

  @override
  String get accionCobrar => 'Collect';

  @override
  String get accionRuta => 'Route';

  @override
  String get hojaRuta => 'Route sheet';

  @override
  String duracionDia(String cantidad) {
    return '$cantidad day';
  }

  @override
  String duracionDias(String cantidad) {
    return '$cantidad days';
  }

  @override
  String duracionHora(String cantidad) {
    return '$cantidad hour';
  }

  @override
  String duracionHoras(String cantidad) {
    return '$cantidad hours';
  }

  @override
  String get cancelarEventoPregunta => 'Cancel this event?';

  @override
  String get cancelarEventoDetalle =>
      'The date and stock are released. Payments stay in the history.';

  @override
  String get botonVolver => 'Go back';

  @override
  String get cancelarEvento => 'Cancel event';

  @override
  String direccionValor(String direccion) {
    return 'Address: $direccion';
  }

  @override
  String ubicacionGpsValor(String coordenadas) {
    return 'GPS location: $coordenadas';
  }

  @override
  String totalDosPuntos(String monto) {
    return 'Total: $monto';
  }

  @override
  String pagadoYSaldo(String pagado, String saldo) {
    return 'Paid: $pagado · Balance: $saldo';
  }

  @override
  String get envioGratis => 'Free delivery / Courtesy';

  @override
  String incluyeTransporte(String concepto, String monto) {
    return 'Includes transport: $concepto — $monto';
  }

  @override
  String get pagoNotaSaldo => 'Balance';

  @override
  String get pagoNotaAbono => 'Deposit';

  @override
  String get metodoEfectivo => 'Cash';

  @override
  String get metodoTransferencia => 'Transfer';

  @override
  String get metodoSinEspecificar => 'Not specified';

  @override
  String get comoLlegar => 'Directions';

  @override
  String get hojaRutaChecklist => 'Route sheet and checklist';

  @override
  String get verProformaPdf => 'View quote PDF';

  @override
  String get compartirProformaPdf => 'Share quote PDF';

  @override
  String get marcarEnviada => 'Mark as sent';

  @override
  String get registrarAbono => 'Record deposit';

  @override
  String registrarSaldoConfirmar(String monto) {
    return 'Record balance and confirm ($monto)';
  }

  @override
  String get marcarFinalizado => 'Mark as completed';

  @override
  String get editarCotizacion => 'Edit quote';

  @override
  String get agregarRecordatorio => 'Add reminder';

  @override
  String get sinWhatsappCliente =>
      'This client has no WhatsApp number. Add it in Clients.';

  @override
  String get noAbreWhatsapp => 'WhatsApp couldn\'t be opened on this phone.';

  @override
  String get sinSaldoPendiente => 'This event has no balance due.';

  @override
  String cobrarA(String cliente, String monto) {
    return 'Collect from $cliente · Balance $monto';
  }

  @override
  String registrarSaldoCompleto(String monto) {
    return 'Record full balance ($monto)';
  }

  @override
  String get pasaAConfirmado => 'The event becomes Confirmed.';

  @override
  String get registrarUnAbono => 'Record a deposit';

  @override
  String get whatsappMensajeListo =>
      'Opens the chat with a message ready to review and send.';

  @override
  String get montoEtiqueta => 'Amount';

  @override
  String saldoPendienteValor(String monto) {
    return 'Balance due: $monto';
  }

  @override
  String get montoMayorCero => 'Enter an amount greater than 0.';

  @override
  String get botonRegistrar => 'Record';

  @override
  String get cierreSinSesion => 'Sign in to save the closing on this phone.';

  @override
  String cierreHecho(String estado, String cliente) {
    return '$estado: $cliente.';
  }

  @override
  String cierreReabierto(String cliente) {
    return '$cliente\'s event was reopened.';
  }

  @override
  String get noGuardaTelefono => 'Couldn\'t save on this phone.';

  @override
  String get gpsAjustes => 'Settings';

  @override
  String get gpsBuscando => 'Finding location…';

  @override
  String get gpsUsar => 'Use my current location (GPS)';

  @override
  String get gpsAyuda =>
      'Optional. Use it while at the delivery place; your location isn\'t tracked.';

  @override
  String gpsValor(String coordenadas) {
    return 'GPS: $coordenadas';
  }

  @override
  String get gpsActualizar => 'Take the location again';

  @override
  String get gpsQuitar => 'Remove coordinates';

  @override
  String get gpsApagado =>
      'Your phone\'s location is off. Turn it on and try again.';

  @override
  String get gpsSinPermiso =>
      'No location permission. You can type the address instead.';

  @override
  String get gpsBloqueado =>
      'Location permission is blocked. Turn it on in the app settings.';

  @override
  String get gpsSinSenal =>
      'The location couldn\'t be found. Go somewhere open or type the address.';

  @override
  String get rutaSinDestino =>
      'Add an address or GPS location to plan the route.';

  @override
  String get rutaAlGps => 'Route to the saved GPS point.';

  @override
  String rutaBuscando(String busqueda) {
    return 'Route searching for: $busqueda';
  }

  @override
  String abrirEn(String app) {
    return 'Open in $app';
  }

  @override
  String noAbreMapa(String app) {
    return '$app couldn\'t be opened. Check that you have a browser or the app installed.';
  }

  @override
  String get noGuardaTelefonoHoja =>
      'Couldn\'t save on this phone. Changes will be lost when you leave.';

  @override
  String maximoTareas(String maximo) {
    return 'Maximum $maximo tasks.';
  }

  @override
  String get tareaEscribe => 'Type the task.';

  @override
  String get horaFormato => 'Use 24-hour format, for example 15:30.';

  @override
  String get editarTarea => 'Edit task';

  @override
  String get botonGuardar => 'Save';

  @override
  String get horaLlegada => 'Arrival time';

  @override
  String get horaEscribir => 'Type';

  @override
  String get horaListo => 'Done';

  @override
  String get indicacionesAyudante => 'Instructions for the helper';

  @override
  String get indicacionesAyuda =>
      'Only operational details: no prices, payments or profits.';

  @override
  String get compartirWhatsappOtra => 'Share by WhatsApp or another app';

  @override
  String get indicacionesAsunto => 'Event instructions';

  @override
  String get noAbreCompartir => 'The share menu couldn\'t be opened.';

  @override
  String get sinSesionChecklist =>
      'Not signed in: the checklist won\'t be saved.';

  @override
  String get horaLlegadaOpcional => 'Arrival time (optional)';

  @override
  String get elegirEnReloj => 'Pick on the clock';

  @override
  String get checklistOperativo => 'Operations checklist';

  @override
  String get sinTareasAyuda =>
      'No tasks yet. Start with the ones suggested for the event\'s items or write your own.';

  @override
  String get usarTareasSugeridas => 'Use suggested tasks';

  @override
  String get quitarTarea => 'Remove task';

  @override
  String get nuevaTarea => 'New task';

  @override
  String get agregarTarea => 'Add task';

  @override
  String get enviarIndicaciones => 'Send instructions to the helper';

  @override
  String get sinTareas => 'No tasks yet';

  @override
  String tareasListas(String hechas, String total, String porcentaje) {
    return '$hechas of $total done ($porcentaje %)';
  }

  @override
  String get nuevaCotizacion => 'New quote';

  @override
  String get fechaEvento => 'Event date';

  @override
  String get horaServicio => 'Service time';

  @override
  String get horaServicioSinDefinir => 'Not set: tap to choose it';

  @override
  String get quitarHoraServicio => 'Remove the service time';

  @override
  String get sueleIrConEsto => 'Often goes with this';

  @override
  String ventaPromedioArriba(String monto) {
    return 'Your average sale is $monto: this quote is above it.';
  }

  @override
  String ventaPromedioAbajo(String monto) {
    return 'Your average sale is $monto. An add-on could bring it closer.';
  }

  @override
  String get maquetaUnaUnidad =>
      '1 unit was added from the mockup. Check the summary.';

  @override
  String maquetaUnidades(String cantidad) {
    return '$cantidad units were added from the mockup. Check the summary.';
  }

  @override
  String get piezasPrecioPropio => 'Pieces with their own price';

  @override
  String precioCadaUno(String monto) {
    return '$monto each';
  }

  @override
  String precioCadaUnoTope(String monto, String tope) {
    return '$monto each · limit $tope';
  }

  @override
  String get agotadoEtiqueta => 'Sold out';

  @override
  String get unaUnidadMenos => 'One less';

  @override
  String get unaUnidadMas => 'One more';

  @override
  String get agotadoTope => 'Sold out: you reached the limit';

  @override
  String get quitarDeCotizacion => 'Remove from the quote';

  @override
  String get eligeCliente => 'Choose the client.';

  @override
  String get eligeFechaEvento => 'Choose the event date.';

  @override
  String get agregaArticulo => 'Add at least one item.';

  @override
  String get revisaDescuento => 'Check the discount (e.g. 10.50).';

  @override
  String totalCambiaEstado(String estado, String monto) {
    return 'With that total the order would become $estado. $monto is already paid: adjust the items or the delivery.';
  }

  @override
  String get cotizacionActualizada => 'Quote updated.';

  @override
  String get cotizacionGuardadaBorrador => 'Quote saved as Draft.';

  @override
  String get transporteEnvio => 'Transport / Delivery';

  @override
  String get sinEnvio => 'No delivery';

  @override
  String get envioGratisCorto => 'Free';

  @override
  String get zonaConcepto => 'Area or concept';

  @override
  String get envioMontoInvalido =>
      'Enter the delivery amount (greater than 0).';

  @override
  String get envioMontoAlto => 'The delivery amount is too high.';

  @override
  String get envioSinConcepto => 'Enter the delivery concept or area.';

  @override
  String envioConceptoLargo(String maximo) {
    return 'The concept allows up to $maximo characters.';
  }

  @override
  String get seccionCliente => '1. Client';

  @override
  String get elegirCrearCliente => 'Choose or create a client';

  @override
  String cotizacionPara(String cliente) {
    return 'Quote for: $cliente';
  }

  @override
  String get quitarCliente => 'Remove client';

  @override
  String get seccionFechaLugar => '2. Date and place';

  @override
  String get elegirFechaEvento => 'Choose the event date';

  @override
  String get direccionEvento => 'Event address';

  @override
  String get seccionArticulos => '3. Catalog items';

  @override
  String get maquetaVisual => 'Visual mockup';

  @override
  String get seccionResumen => '4. Summary';

  @override
  String get descuentoGeneral => 'General discount (optional)';

  @override
  String get subtotalProductos => 'Products subtotal';

  @override
  String get descuentoEtiqueta => 'Discount';

  @override
  String get totalEtiqueta => 'Total';

  @override
  String get notasOpcional => 'Notes (optional)';

  @override
  String get guardarCambios => 'Save changes';

  @override
  String get guardarCotizacion => 'Save quote';

  @override
  String cotizacionGuardadaEstado(String estado) {
    return 'Quote saved · $estado';
  }

  @override
  String get enviarWhatsapp => 'Send by WhatsApp';

  @override
  String get verPdf => 'View PDF';

  @override
  String get compartirPdf => 'Share PDF';

  @override
  String limiteProduccionAlcanzado(String pedidos, String limite) {
    return 'Production limit reached: there are already $pedidos of $limite orders that day.';
  }

  @override
  String stockInsuficiente(String articulo, String cantidad) {
    return 'Not enough stock of \"$articulo\": $cantidad left that day.';
  }

  @override
  String get capacidadSuperada => 'Capacity exceeded';

  @override
  String pagoNoRegistradoCapacidad(String alerta) {
    return '$alerta\n\nThe payment wasn\'t recorded so the date isn\'t overbooked.';
  }

  @override
  String get sinClausulasGarantia =>
      'You haven\'t set warranty clauses yet: page 2 will be empty.';

  @override
  String get pdfNoGenerado => 'The PDF couldn\'t be created. Try again.';

  @override
  String estadoNuevo(String estado) {
    return 'Status: $estado.';
  }

  @override
  String pagoRegistradoEstado(String estado) {
    return 'Payment recorded. Status: $estado.';
  }

  @override
  String registrarPagoDe(String monto) {
    return 'Record payment of $monto';
  }

  @override
  String get comoPagoCliente => 'How did the client pay you?';

  @override
  String comboInactivo(String combo) {
    return 'The items in \"$combo\" are no longer active in your catalog.';
  }

  @override
  String comboAgregado(String combo) {
    return '\"$combo\" was added.';
  }

  @override
  String comboAgregadoOmitidos(String combo, String cantidad) {
    return '\"$combo\" was added. $cantidad item(s) are no longer active and were skipped.';
  }

  @override
  String comboGuardado(String combo) {
    return 'Combo \"$combo\" saved on this phone.';
  }

  @override
  String comboEliminarPregunta(String combo) {
    return 'Delete \"$combo\"?';
  }

  @override
  String get comboEliminarDetalle =>
      'Only the combo is deleted. Your quotes and catalog don\'t change.';

  @override
  String get botonEliminar => 'Delete';

  @override
  String get comboEliminado => 'Combo deleted.';

  @override
  String get articuloRetirado => 'removed item';

  @override
  String get comboMantenPresionado => 'Press and hold to delete it.';

  @override
  String get guardarSeleccionCombo => 'Save selection as combo';

  @override
  String get nuevoCombo => 'New combo';

  @override
  String get comboEligePrimero => 'Choose the combo items first, then save it.';

  @override
  String get guardarComoCombo => 'Save as combo';

  @override
  String get nombreCombo => 'Combo name';

  @override
  String get nombreComboEjemplo => 'E.g. Basic combo';

  @override
  String get nombreComboAyuda => 'Saves the chosen items and quantities.';

  @override
  String get sinArticulosCategoria =>
      'There are no active items in this category. Add them in Catalog.';

  @override
  String restarValor(String que) {
    return 'Decrease $que';
  }

  @override
  String sumarValor(String que) {
    return 'Increase $que';
  }

  @override
  String get contadorCantidad => 'quantity';

  @override
  String get contadorDias => 'days';

  @override
  String get contadorHoras => 'hours';

  @override
  String get diasEtiqueta => 'Days';

  @override
  String get horasEtiqueta => 'Hours';

  @override
  String agregarArticulo(String articulo) {
    return 'Add $articulo';
  }

  @override
  String verArticulo(String articulo) {
    return 'View $articulo';
  }

  @override
  String subtotalValor(String monto) {
    return 'Subtotal: $monto';
  }

  @override
  String subtotalVolumen(String monto, String porcentaje) {
    return 'Subtotal: $monto (−$porcentaje % volume discount)';
  }

  @override
  String get sinStockDia => 'No stock that day';

  @override
  String ultimasDia(String cantidad) {
    return 'Last $cantidad that day';
  }

  @override
  String libresDia(String cantidad) {
    return '$cantidad free that day';
  }

  @override
  String get sufijoDia => ' / day';

  @override
  String get sufijoHora => ' / hour';

  @override
  String get sufijoPaquete => ' / package';

  @override
  String get sufijoUnidad => ' each';

  @override
  String get modalidadPorEvento => 'Per event';

  @override
  String get modalidadPorDiaNoche => 'Per day / night';

  @override
  String get modalidadPorUnidadPorcion => 'Per unit / portion';

  @override
  String get modalidadPorPersona => 'Per person / dish';

  @override
  String get modalidadPaqueteTematico => 'Themed package';

  @override
  String get modalidadPorEventoUnidad => 'Per event / unit';

  @override
  String get modalidadPorJornada => 'Per shift / night';

  @override
  String get modalidadPaqueteOtro => 'Package (food, pool…)';

  @override
  String get modalidadPorUnidad => 'Per unit';

  @override
  String get modalidadPorDia => 'Per day';

  @override
  String get modalidadPorHoras => 'Per hour';

  @override
  String get modalidadPorPaquete => 'Per package';

  @override
  String get eligeElCliente => 'Choose the client';

  @override
  String get buscarNombreTelefono => 'Search by name or phone';

  @override
  String get crearClienteNuevo => 'Create new client';

  @override
  String get sinClientesCoinciden => 'No clients match.';

  @override
  String get categoriaNormal => 'Regular';

  @override
  String get categoriaRecurrente => 'Returning';

  @override
  String get categoriaVip => 'VIP';

  @override
  String get filtroVip => 'VIP';

  @override
  String get filtroRecurrentes => 'Returning';

  @override
  String get filtroNormales => 'Regular';

  @override
  String get eliminarClientePregunta => 'Delete client?';

  @override
  String eliminarClienteDetalle(String cliente) {
    return '\"$cliente\"\'s data will be deleted.';
  }

  @override
  String get eliminadoDispositivo =>
      'Deleted on this device. It will sync when you\'re back online.';

  @override
  String get guardadoDispositivo =>
      'Saved on this device. It will sync when you\'re back online.';

  @override
  String get clienteEliminado => 'Client deleted.';

  @override
  String get noAbreWhatsappCorto => 'WhatsApp couldn\'t be opened.';

  @override
  String get noAbreTelefono => 'The phone app couldn\'t be opened.';

  @override
  String get limpiarBusqueda => 'Clear search';

  @override
  String get sinClientes =>
      'You have no clients yet. Tap \"New\" to add the first one.';

  @override
  String get sinClientesFiltro => 'No client matches the search or filter.';

  @override
  String get accionCotizar => 'Quote';

  @override
  String whatsappA(String cliente) {
    return 'WhatsApp $cliente';
  }

  @override
  String llamarA(String cliente) {
    return 'Call $cliente';
  }

  @override
  String editarA(String cliente) {
    return 'Edit $cliente';
  }

  @override
  String eliminarA(String cliente) {
    return 'Delete $cliente';
  }

  @override
  String get clienteActualizado => 'Client updated.';

  @override
  String get clienteCreado => 'Client created.';

  @override
  String get editarCliente => 'Edit client';

  @override
  String get nuevoCliente => 'New client';

  @override
  String get nombreCompleto => 'Full name';

  @override
  String get telefonoWhatsapp => 'Phone / WhatsApp';

  @override
  String get telefonoAyuda => 'E.g. 0991234567 (saved as +593991234567)';

  @override
  String get correoOpcional => 'Email (optional)';

  @override
  String get identificacionOpcional => 'ID or RUC (optional)';

  @override
  String get direccionReferenciaOpcional => 'Address or landmark (optional)';

  @override
  String get clienteVip => 'VIP client';

  @override
  String get vipManual => 'Set by hand: always VIP.';

  @override
  String vipAutomatico(String umbral, String total) {
    return 'Automatic: becomes VIP with $umbral confirmed or completed events (has $total).';
  }

  @override
  String get avisoDatosCliente =>
      'Only record the data your client allowed you to keep.';

  @override
  String get clienteSinNombre => 'Enter the client\'s name.';

  @override
  String get telefonoInvalido =>
      'Enter a valid number, for example 0991234567.';

  @override
  String get revisaCorreo => 'Check the email.';

  @override
  String get identificacionInvalida => 'An ID has 10 digits and a RUC has 13.';

  @override
  String topeMes(String monto) {
    return 'Monthly limit: $monto.';
  }

  @override
  String get topeSoloSesion =>
      'Couldn\'t save on this phone. It will only be used in this session.';

  @override
  String cajaDe(String mes) {
    return '$mes cash';
  }

  @override
  String get ajustar => 'Adjust';

  @override
  String noLeeGastos(String error) {
    return 'We couldn\'t read the expenses: $error';
  }

  @override
  String get cobradoEsteMes => 'Collected this month';

  @override
  String gastadoSinTope(String monto) {
    return 'Spent $monto · no limit';
  }

  @override
  String disponibleValor(String monto) {
    return 'Available $monto';
  }

  @override
  String excedidoValor(String monto) {
    return 'Over by $monto';
  }

  @override
  String get verDetalle => 'View details';

  @override
  String llevasGastos(String monto) {
    return 'You\'ve spent $monto. Set a limit and we\'ll warn you before you go over.';
  }

  @override
  String get fijarTopeMes => 'Set monthly limit';

  @override
  String gastadoPorcentajeTope(String porcentaje) {
    return 'Spent $porcentaje % of the limit';
  }

  @override
  String gastadoPorcentaje(String porcentaje) {
    return 'Spent · $porcentaje %';
  }

  @override
  String get disponibleEtiqueta => 'Available';

  @override
  String get excedidoEtiqueta => 'Over';

  @override
  String get topeEtiqueta => 'Limit';

  @override
  String topePasado(String monto) {
    return 'You went over the limit by $monto.';
  }

  @override
  String topeCasi(String porcentaje, String monto) {
    return 'You\'ve used $porcentaje % of the limit. $monto left.';
  }

  @override
  String get porCategoria => 'By category';

  @override
  String get sinGastosMes => 'No expenses recorded this month yet.';

  @override
  String get cajaReposicion => 'Furniture replacement';

  @override
  String get cajaPasajes => 'Fares and freight';

  @override
  String get cajaAyudantes => 'Helper payments';

  @override
  String get cajaInsumos => 'Supplies';

  @override
  String get cajaOtros => 'Other';

  @override
  String get topeGastosMes => 'Monthly spending limit';

  @override
  String get montoMaximo => 'Maximum amount';

  @override
  String get soloEsteTelefono => 'Saved only on this phone.';

  @override
  String get topeMayorCero => 'Enter a limit greater than 0.';

  @override
  String get topeAlto => 'The limit is too high.';

  @override
  String get pagoAyudanteRegistrado => 'Helper payment recorded.';

  @override
  String get gastoRegistrado => 'Expense recorded.';

  @override
  String gastoNoGuardado(String error) {
    return 'The expense couldn\'t be saved. $error';
  }

  @override
  String noSeEliminoError(String error) {
    return 'Couldn\'t delete. $error';
  }

  @override
  String get gastosEvento => 'Event expenses';

  @override
  String get totalCobrado => 'Total collected';

  @override
  String get gastosOperativos => 'Operating expenses';

  @override
  String get ayudantesEtiqueta => 'Helpers';

  @override
  String get totalGastos => 'Total expenses';

  @override
  String get registrarGasto => 'Record expense';

  @override
  String get pagoAyudante => 'Helper payment';

  @override
  String get sinGastosEvento => 'This event has no recorded expenses.';

  @override
  String get gastosCerrados => 'A closed event\'s expenses can\'t be changed.';

  @override
  String get sinCobrosNiGastos => 'No payments or expenses yet';

  @override
  String get perdidaSinCobros => 'Loss: no payments yet';

  @override
  String perdidaMargen(String margen) {
    return 'Loss · margin $margen %';
  }

  @override
  String margenEtiqueta(String margen) {
    return 'Margin $margen %';
  }

  @override
  String gastosSinRegistrar(String detalle) {
    return 'No expenses recorded; $detalle';
  }

  @override
  String gastosRegistrados(String detalle) {
    return 'Expenses recorded; $detalle';
  }

  @override
  String get nuevoGasto => 'New expense';

  @override
  String get ayudaPagoAyudante =>
      'Support staff for this event. It\'s subtracted from the profit.';

  @override
  String get ayudaGasto =>
      'Choose the category and write the detail. It\'s subtracted from the event\'s profit.';

  @override
  String get nombreAyudante => 'Helper\'s name';

  @override
  String get tareaConcepto => 'Task or concept';

  @override
  String get conceptoEtiqueta => 'Concept';

  @override
  String get tareaEjemplo => 'Waiter, setup…';

  @override
  String get conceptoEjemplo => 'Flour and fondant, freight…';

  @override
  String get fechaGasto => 'Expense date';

  @override
  String get registrarPago => 'Record payment';

  @override
  String get gastoSinConcepto => 'Enter the expense concept.';

  @override
  String get ayudanteSinNombre => 'Enter the helper\'s name.';

  @override
  String get montoAlto => 'The amount is too high.';

  @override
  String conceptoConCategoria(String libre) {
    return 'With the category, the concept allows $libre characters.';
  }

  @override
  String get gastoFlete => 'Freight / Transport';

  @override
  String get gastoPersonalMontaje => 'Staff / Setup';

  @override
  String get gastoDanos => 'Damage / Replacement';

  @override
  String get gastoLavanderia => 'Laundry / Cleaning';

  @override
  String get gastoOtros => 'Other';

  @override
  String get gastoHarina => 'Flour and ingredients';

  @override
  String get gastoEmpaques => 'Packaging / Boxes';

  @override
  String get gastoGas => 'Gas / Utilities';

  @override
  String get gastoDelivery => 'Delivery / Fare';

  @override
  String get gastoAyudantes => 'Helpers';

  @override
  String get gastoInsumosAlimentos => 'Supplies / Food';

  @override
  String get gastoBebidas => 'Drinks / Ice';

  @override
  String get gastoMenaje => 'Tableware / Disposables';

  @override
  String get gastoMeseros => 'Staff / Waiters';

  @override
  String get gastoTransporte => 'Transport';

  @override
  String get gastoGlobos => 'Balloons / Flowers / Supplies';

  @override
  String get gastoPersonalDeMontaje => 'Setup staff';

  @override
  String get gastoReposicion => 'Replacement';

  @override
  String get gastoLimpieza => 'Cleaning / Maintenance';

  @override
  String get gastoServicios => 'Utilities / Pool';

  @override
  String get gastoInsumosComida => 'Supplies / Food';

  @override
  String get gastoSeguridad => 'Staff / Security';

  @override
  String get gastoTipoInsumos => 'Supplies';

  @override
  String get gastoTipoDanos => 'Damage';

  @override
  String get gastoTipoOtro => 'Other';

  @override
  String get gastoTipoAyudante => 'Helper';

  @override
  String get eliminarArticuloPregunta => 'Delete item?';

  @override
  String eliminarArticuloDetalle(String articulo) {
    return '\"$articulo\" will be removed from your catalog.';
  }

  @override
  String get articuloEliminado => 'Item deleted.';

  @override
  String get pestanaProductos => 'Products / Services';

  @override
  String get pestanaProductosCorta => 'Products /\nServices';

  @override
  String get pestanaPortafolio => 'Portfolio (Past Work)';

  @override
  String get pestanaPortafolioCorta => 'Portfolio\n(Past Work)';

  @override
  String get generarCatalogoPdf => 'Create Catalog PDF';

  @override
  String get crearFlyer => 'Create Promo Flyer (1 Image)';

  @override
  String get tarjetasEstados => 'WhatsApp Status Cards (1:1)';

  @override
  String get sinCategoriasCatalogo =>
      'To create items, first set your business categories in your profile.';

  @override
  String get irAlPerfil => 'Go to profile';

  @override
  String get sinArticulos =>
      'You have no items yet. Tap \"New\" to create the first one.';

  @override
  String sinArticulosEn(String categoria) {
    return 'There are no items in \"$categoria\".';
  }

  @override
  String get articuloActivado => 'Item activated.';

  @override
  String get articuloDesactivado => 'Item deactivated.';

  @override
  String get activo => 'Active';

  @override
  String get inactivo => 'Inactive';

  @override
  String get filtroTodas => 'All';

  @override
  String categoriaValor(String categoria) {
    return 'Category $categoria';
  }

  @override
  String get noAbreGaleria => 'The gallery couldn\'t be opened.';

  @override
  String comboMaxFotos(String maximo) {
    return 'A combo has at most $maximo photos.';
  }

  @override
  String get fotoAgregadaUna =>
      'Photo added. You can add 1 more with \"Add another photo\".';

  @override
  String fotoAgregadaVarias(String cantidad) {
    return 'Photo added. You can add $cantidad more with \"Add another photo\".';
  }

  @override
  String get cambiosGuardados => 'Changes saved.';

  @override
  String get articuloCreado => 'Item created.';

  @override
  String get editarArticulo => 'Edit item';

  @override
  String get nuevoArticulo => 'New item';

  @override
  String agregarFotosHasta(String maximo) {
    return 'Add photos (up to $maximo)';
  }

  @override
  String comboCompleto(String maximo) {
    return 'Combo complete ($maximo/$maximo)';
  }

  @override
  String agregarOtraFoto(String cantidad, String maximo) {
    return 'Add another photo ($cantidad/$maximo)';
  }

  @override
  String get soloCombosVariasFotos =>
      'Only Combos have several photos: when you save, the main one is kept.';

  @override
  String get cambiarFoto => 'Change photo';

  @override
  String get anadirFotoOpcional => 'Add photo (optional)';

  @override
  String get quitarFoto => 'Remove photo';

  @override
  String get nombreEtiqueta => 'Name';

  @override
  String get descripcionOpcional => 'Description (optional)';

  @override
  String get eligeCategoria => 'Choose a category.';

  @override
  String get categoriaEtiqueta => 'Category';

  @override
  String get precioInvalido => 'Enter a valid price, for example 1,234.56';

  @override
  String get precioUnitario => 'Unit price';

  @override
  String get precioAyuda => 'Use a period for cents: 25.50';

  @override
  String get capacidadDisponible => 'Available capacity';

  @override
  String get controlStock => 'Physical stock (units)';

  @override
  String get controlProduccion => 'Production (daily limit from profile)';

  @override
  String get controlNinguno => 'No limit';

  @override
  String get unidadesStock => 'Units in stock';

  @override
  String get inactivosAyuda => 'Inactive items don\'t appear in Quotes.';

  @override
  String get ayudaCobroAlquiler =>
      'Per day or per hour: you\'ll set the duration when quoting.';

  @override
  String get ayudaCobroFijo =>
      'Fixed price: when quoting you only set the quantity.';

  @override
  String get comoCobras => 'How do you charge for this item?';

  @override
  String get articuloSinNombre => 'Enter the item or service name.';

  @override
  String get stockInvalido => 'Enter a whole number of 0 or more.';

  @override
  String get ordenNoGuardado => 'The new order couldn\'t be saved. Try again.';

  @override
  String get fotoNoEncontrada => 'The photo wasn\'t found on this phone.';

  @override
  String get eliminarTrabajoPregunta => 'Delete work?';

  @override
  String eliminarTrabajoDetalle(String trabajo) {
    return '\"$trabajo\" and its photo will be deleted from this phone.';
  }

  @override
  String get trabajoEliminado => 'Work deleted.';

  @override
  String get noSeEliminoReintenta => 'Couldn\'t delete. Try again.';

  @override
  String trabajosEnTelefono(String aviso) {
    return 'Your past work is saved on your phone. $aviso';
  }

  @override
  String get soloAppTelefono => 'For now, this is only in your phone\'s app.';

  @override
  String get agregarTrabajo => 'Add work';

  @override
  String get vitrinaTitulo => 'Your work showcase';

  @override
  String get vitrinaMensaje =>
      'Save photos of your best events (no prices) to show your clients. Tap \"Add work\" to upload the first one.';

  @override
  String get ordenarAyuda =>
      'Press and hold or drag the handle to reorder: the first ones are featured in the catalog PDF and the flyer.';

  @override
  String get unTrabajoTelefono =>
      '1 work · Photos are saved only on this phone.';

  @override
  String trabajosTelefono(String cantidad) {
    return '$cantidad works · Photos are saved only on this phone.';
  }

  @override
  String get opciones => 'Options';

  @override
  String get editar => 'Edit';

  @override
  String get compartirFoto => 'Share photo';

  @override
  String get arrastrarOrdenar => 'Drag to reorder';

  @override
  String get imagenNoAbre =>
      'That image couldn\'t be opened. Try a JPG or PNG photo.';

  @override
  String get eligeFotoTrabajo => 'Choose the work photo.';

  @override
  String get trabajoActualizado => 'Work updated.';

  @override
  String get trabajoGuardado => 'Work saved to your portfolio.';

  @override
  String get trabajoNoGuardadoRed =>
      'The work couldn\'t be saved. Check your connection and try again.';

  @override
  String get trabajoNoGuardadoEspacio =>
      'Couldn\'t save on this phone. Check the available space.';

  @override
  String get tituloBreve => 'Short title';

  @override
  String get tituloBreveEjemplo => 'E.g. Garden wedding, 120 guests';

  @override
  String get categoriaEjemplo => 'E.g. Weddings';

  @override
  String get fechaEventoOpcional => 'Event date (optional)';

  @override
  String get elegirFecha => 'Choose date';

  @override
  String get quitarFecha => 'Remove date';

  @override
  String get editarTrabajo => 'Edit work';

  @override
  String get nuevoTrabajo => 'New work';

  @override
  String get elegirFotoEvento => 'Choose event photo';

  @override
  String get elegirFotoTrabajo => 'Choose work photo';

  @override
  String get noProductosActivos =>
      'You have no active products. Add or activate items in Catalog to create the PDF.';

  @override
  String get marcaUnProducto =>
      'Check at least one product to create the catalog.';

  @override
  String get catalogoNoGenerado =>
      'The catalog couldn\'t be created. Try again.';

  @override
  String get catalogoPdf => 'Catalog PDF';

  @override
  String get productos => 'Products';

  @override
  String get todoCatalogo => 'Whole catalog';

  @override
  String get seleccion => 'Selection';

  @override
  String productosMarcados(String marcados, String total) {
    return '$marcados of $total products checked.';
  }

  @override
  String incluyeProductos(String total) {
    return 'Includes your $total active products.';
  }

  @override
  String get mostrarPrecios => 'Show prices';

  @override
  String get preciosAyuda =>
      'They\'re read from the catalog when the PDF is created.';

  @override
  String get incluirPortafolio => 'Include Portfolio work';

  @override
  String get incluirUnTrabajo =>
      'Adds the \"Past work\" section with your work.';

  @override
  String incluirTrabajos(String cantidad) {
    return 'Adds the \"Past work\" section with your $cantidad works (in your order).';
  }

  @override
  String incluirPrimerosTrabajos(String cantidad) {
    return 'Adds the \"Past work\" section with your first $cantidad works (in your order).';
  }

  @override
  String get tituloPortada => 'Cover title (optional)';

  @override
  String get tituloPortadaEjemplo => 'E.g. Wedding proposal';

  @override
  String siVacio(String texto) {
    return 'If you leave it empty: \"$texto\".';
  }

  @override
  String get plantilla => 'Template';

  @override
  String get vistaPrevia => 'Preview';

  @override
  String get compartir => 'Share';

  @override
  String get quitarTodos => 'Uncheck all';

  @override
  String get marcarTodos => 'Check all';

  @override
  String get plantillaMenta => 'Mint Editorial';

  @override
  String get plantillaMentaDetalle => 'Clean and modern: cards in 2 columns.';

  @override
  String get plantillaGala => 'Night Gala';

  @override
  String get plantillaGalaDetalle =>
      'Elegant, in Night blue with fine borders. Great for weddings.';

  @override
  String get plantillaFestiva => 'Coral Festive';

  @override
  String get plantillaFestivaDetalle =>
      'Warm and vibrant. Great for bakeries and parties.';

  @override
  String get plantillaTemporada => 'Seasons & Holidays';

  @override
  String get plantillaTemporadaDetalle =>
      'Motifs of the active season (snowflakes, hearts or flowers) in the official palette.';

  @override
  String maxFotosFlyer(String maximo) {
    return 'You can choose up to $maximo photos.';
  }

  @override
  String fotoNoCarga(String foto) {
    return '\"$foto\" couldn\'t be loaded. Check your connection and try again.';
  }

  @override
  String get fechasAviso => 'Notice dates';

  @override
  String get cargandoFotos => 'Loading photos…';

  @override
  String get imagenNoCreada => 'The image couldn\'t be created. Try again.';

  @override
  String get flyerPublicitario => 'Promo flyer';

  @override
  String get sugeridaTemporada => 'Suggested (★) for the active season.';

  @override
  String get sugeridaRubro => 'Suggested (★) for your business type.';

  @override
  String get tipoAnuncio => 'Ad type';

  @override
  String get anuncioAgenda => 'Open calendar';

  @override
  String get anuncioPromocion => 'Promotion';

  @override
  String get anuncioAviso => 'Important notice';

  @override
  String get elegirFechasAviso => 'Choose notice dates';

  @override
  String get esloganOpcional => 'Short slogan (optional)';

  @override
  String get esloganEjemplo => 'E.g. We sweeten your best moments';

  @override
  String fotosDe(String cantidad, String maximo) {
    return 'Photos ($cantidad of $maximo)';
  }

  @override
  String get compartirImagenEstados => 'Share image (WhatsApp or Status)';

  @override
  String get sinFotosFlyer =>
      'There are no photos for the flyer yet. Add photos to your products or save work in your Portfolio.';

  @override
  String get eligeUnaFoto => 'Choose at least 1 photo.';

  @override
  String get eligeFechasAviso => 'Choose the notice dates.';

  @override
  String get fechaFinalAnterior =>
      'The end date can\'t be before the start date.';

  @override
  String get grupoPortafolio => 'Portfolio (past work)';

  @override
  String get tarjetasParaEstados => 'Status cards';

  @override
  String maxProductosTarjeta(String maximo) {
    return 'You can choose up to $maximo products.';
  }

  @override
  String get tarjetaHoyTitulo => 'You already made a card today';

  @override
  String get tarjetaHoyDetalle =>
      'Posting several Statuses in a row tires your clients. We suggest spacing them out. Share this one anyway?';

  @override
  String get mejorDespues => 'Later';

  @override
  String get compartirIgual => 'Share anyway';

  @override
  String get queAnunciar => 'What do you want to announce?';

  @override
  String get tarjetaNoDisponible => 'Unavailable dates';

  @override
  String get tarjetaUltimosCupos => 'Last spots';

  @override
  String get tarjetaSemana => 'This week\'s packages';

  @override
  String get plantillaMentaCorta => 'Mint';

  @override
  String get plantillaNoche => 'Night';

  @override
  String get plantillaLila => 'Lilac';

  @override
  String get compartirEstados => 'Share to Status';

  @override
  String datosRojos(String dias) {
    return 'The Red days in your Calendar are used (next $dias days). To change them, manage your bookings in the Calendar.';
  }

  @override
  String datosAmarillos(String dias) {
    return 'The Yellow (almost full) and Red (full) days in your Calendar are used, next $dias days.';
  }

  @override
  String productosPaquetes(String cantidad, String maximo) {
    return 'Products and packages ($cantidad of $maximo)';
  }

  @override
  String get sinProductosActivos =>
      'You have no active products in your catalog yet.';

  @override
  String sinFechasBloqueadas(String dias) {
    return 'You have no blocked dates in the next $dias days.';
  }

  @override
  String sinFechasCasiLlenas(String dias) {
    return 'There are no almost-full dates in the next $dias days.';
  }

  @override
  String get eligeUnProducto => 'Choose at least 1 active product or package.';

  @override
  String logoDe(String negocio) {
    return '$negocio logo';
  }

  @override
  String capacidadStock(String cantidad) {
    return 'Stock: $cantidad units';
  }

  @override
  String get capacidadProduccion => 'Uses the daily production limit';

  @override
  String get maquetaNoAbreGuardado =>
      'Couldn\'t open your cutouts, pieces and templates. Check your connection.';

  @override
  String get maquetaNoAbreCamara =>
      'Couldn\'t open the camera. Check the app\'s permissions.';

  @override
  String get maquetaNoAbreGaleria =>
      'Couldn\'t open the gallery. Check the app\'s permissions.';

  @override
  String get maquetaElegirGaleria => 'Choose from gallery';

  @override
  String get maquetaTomarFoto => 'Take a photo';

  @override
  String get maquetaDelCatalogo => 'From Catalog';

  @override
  String get maquetaFondosSubidos => 'Photos of spaces you already uploaded';

  @override
  String get maquetaFotoGuardada => '1 saved photo';

  @override
  String maquetaFotosGuardadas(String cantidad) {
    return '$cantidad saved photos';
  }

  @override
  String get maquetaPatioEjemplo => 'Use the sample patio';

  @override
  String get maquetaNoGuardaFondo =>
      'Couldn\'t save the space photo for other mockups.';

  @override
  String get maquetaNoGuardaRecorte => 'Couldn\'t save the cutout.';

  @override
  String maquetaRecorteGuardado(String articulo) {
    return 'Cutout saved for $articulo.';
  }

  @override
  String get maquetaRecortarCatalogo => 'Cut out the catalog photo';

  @override
  String get maquetaQuitaFondoBorrador =>
      'Remove the background with the eraser';

  @override
  String get maquetaRecortarGaleria => 'Cut out a photo from the gallery';

  @override
  String get maquetaFotoYRecortar => 'Take a photo and cut it out';

  @override
  String get maquetaQuitarRecorte => 'Remove the cutout';

  @override
  String get maquetaVuelveFoto => 'Goes back to the photo or drawing';

  @override
  String get maquetaNoQuitaRecorte => 'Couldn\'t remove the cutout.';

  @override
  String get maquetaEditarPieza => 'Edit price and name';

  @override
  String maquetaPiezaNuevaDe(String categoria) {
    return 'new piece: $categoria';
  }

  @override
  String maquetaConTope(String tope) {
    return ', limit $tope';
  }

  @override
  String maquetaBasadaEn(String articulo) {
    return 'based on $articulo';
  }

  @override
  String get maquetaBorrarPieza => 'Delete piece';

  @override
  String get maquetaBorrarPiezaDetalle =>
      'Removed from this phone and the canvas';

  @override
  String maquetaBorrarPregunta(String nombre) {
    return 'Delete \"$nombre\"?';
  }

  @override
  String get maquetaBorrarPiezaAviso =>
      'It\'s deleted from this phone and its units leave the canvas. Your catalog doesn\'t change.';

  @override
  String get maquetaBorrar => 'Delete';

  @override
  String get maquetaNoGuardaPieza => 'Couldn\'t save the piece.';

  @override
  String get maquetaNoBorraPieza => 'Couldn\'t delete the piece.';

  @override
  String get maquetaNuevaPieza => 'New piece';

  @override
  String maquetaPiezaGuardada(String nombre, String precio) {
    return 'Piece saved in My pieces: $nombre, $precio.';
  }

  @override
  String get maquetaTusArticulos => 'Your items with their photos and cutouts';

  @override
  String get maquetaNuevaPiezaPrecio =>
      'New piece with your price for the quote';

  @override
  String get maquetaNoGuardaPlantillas => 'Couldn\'t save the templates.';

  @override
  String get maquetaAgregaAntesGuardar =>
      'Add at least one item before saving.';

  @override
  String maquetaPlantillaGuardada(String nombre) {
    return 'Template saved: $nombre. You\'ll find it in My templates.';
  }

  @override
  String maquetaOmitidoUno(String plantilla) {
    return '1 item from \"$plantilla\" was skipped: it\'s no longer in the catalog or has no units that day.';
  }

  @override
  String maquetaOmitidos(String cantidad, String plantilla) {
    return '$cantidad items from \"$plantilla\" were skipped: they\'re no longer in the catalog or have no units that day.';
  }

  @override
  String get maquetaBorraEnWeb => 'It\'s deleted on the phone and on the web.';

  @override
  String get maquetaBorraSoloTelefono => 'It\'s deleted only from this phone.';

  @override
  String get maquetaAgregaAntesExportar =>
      'Add items to the canvas before exporting.';

  @override
  String get maquetaNoGeneraImagen => 'Couldn\'t create the image. Try again.';

  @override
  String get maquetaAgregaAntesCotizar =>
      'Add items to the canvas to build the quote.';

  @override
  String get maquetaVaciarPregunta => 'Clear the canvas?';

  @override
  String get maquetaVaciarDetalle =>
      'All placed items are removed. Your templates and cutouts are kept.';

  @override
  String get maquetaVaciar => 'Clear';

  @override
  String get maquetaModoRapidoActivo => 'Quick mode on: back to photos';

  @override
  String get maquetaModoRapido => 'Quick mode: sketch with drawings only';

  @override
  String get maquetaModoRapidoAviso =>
      'Quick mode: everything is drawn without photos.';

  @override
  String get maquetaFotosAviso => 'Your cutouts and photos are shown.';

  @override
  String get maquetaPresupuestoCliente => 'Client\'s budget';

  @override
  String get maquetaVaciarLienzo => 'Clear the canvas';

  @override
  String maquetaAgotado(String nombre, String maximo) {
    return 'Out of stock: you can\'t add more units of $nombre (maximum available: $maximo).';
  }

  @override
  String maquetaProduccionLlena(String pedidos, String limite) {
    return 'Production limit reached that day: there are already $pedidos of $limite orders.';
  }

  @override
  String get maquetaNombrePiezaVacio => 'Enter the name of the piece.';

  @override
  String maquetaNombrePiezaLargo(String maximo) {
    return 'The name allows up to $maximo characters.';
  }

  @override
  String get maquetaCategoriaPieza => 'Choose the category of the piece.';

  @override
  String get maquetaPrecioPieza =>
      'Enter the price of the piece (greater than 0).';

  @override
  String maquetaTopePieza(String maximo) {
    return 'Enter a whole number from 1 to $maximo, or leave it empty.';
  }

  @override
  String get maquetaTodas => 'All';

  @override
  String get maquetaMisPiezas => 'My pieces';

  @override
  String get maquetaArticulos => 'Items';

  @override
  String get maquetaGuardarPlantilla => 'Save template';

  @override
  String get maquetaExportarWhatsapp => 'Export';

  @override
  String get maquetaAnadirCotizacion => 'Add to Quote';

  @override
  String maquetaDiaLlenoDe(String articulo) {
    return '$articulo, day full';
  }

  @override
  String maquetaAgotadoDe(String articulo) {
    return '$articulo, sold out';
  }

  @override
  String maquetaColocar(String articulo, String precio) {
    return 'Place $articulo, $precio';
  }

  @override
  String maquetaQuedan(String cantidad) {
    return ', $cantidad left';
  }

  @override
  String get maquetaPrecioPropio => 'Own price';

  @override
  String get maquetaConRecorte => 'With cutout';

  @override
  String get maquetaDiaLleno => 'Day full';

  @override
  String get maquetaAgotadoEtiqueta => 'Sold out';

  @override
  String maquetaDisponible(String cantidad) {
    return 'Avail: $cantidad';
  }

  @override
  String get maquetaAgregarAyuda =>
      'Add: from the catalog, the gallery or the camera';

  @override
  String get maquetaAgregar => '+ Add';

  @override
  String get maquetaSinArticulos =>
      'There are no active items here. Create them in the Catalog tab and they\'ll appear in the mockup.';

  @override
  String get maquetaElegirArticulo => 'Choose the item from your Inventory.';

  @override
  String get maquetaGuardarPieza => 'Save piece';

  @override
  String get maquetaEditarPiezaTitulo => 'Edit piece';

  @override
  String get maquetaPiezaNueva => 'New piece';

  @override
  String get maquetaBasarArticulo => 'Base on an item';

  @override
  String get maquetaPiezaNuevaAyuda =>
      'For a product that isn\'t in your Inventory yet. It doesn\'t use stock.';

  @override
  String get maquetaBasadaAyuda =>
      'Uses that item\'s available units. Its catalog price doesn\'t change.';

  @override
  String get maquetaCategoria => 'Category';

  @override
  String get maquetaArticuloInventario => 'Inventory item';

  @override
  String get maquetaNombre => 'Name';

  @override
  String get maquetaNombreOpcional => 'Name (optional)';

  @override
  String get maquetaEjemploNombre => 'E.g.: Empanadas';

  @override
  String get maquetaPrecioCotizacion => 'Price for the quote';

  @override
  String get maquetaBorrarPrecio => 'Clear the price';

  @override
  String get maquetaTope => 'Available quantity / Limit (optional)';

  @override
  String get maquetaTopeVacio => 'Empty = no limit';

  @override
  String get maquetaTopeAyuda =>
      'E.g.: 50. When it reaches that quantity it shows \"Sold out\".';

  @override
  String maquetaUsarPrecioCatalogo(String precio) {
    return 'Use the catalog price ($precio)';
  }

  @override
  String get maquetaPresupuestoVacio => 'Enter the client\'s total budget.';

  @override
  String get maquetaEnvioVacio =>
      'Enter the delivery and setup cost (it can be 0).';

  @override
  String get maquetaEnvioMayor =>
      'Delivery and setup must be less than the budget.';

  @override
  String get maquetaPresupuestoAyuda =>
      'Set aside delivery and setup first; what\'s left is your limit for materials.';

  @override
  String get maquetaPresupuestoTotal => 'Client\'s total budget';

  @override
  String get maquetaEnvioCampo => 'Delivery / transport and labor / setup';

  @override
  String maquetaTopeMateriales(String tope, String materiales) {
    return 'Available limit for materials: $tope\nYou already use $materiales on the canvas.';
  }

  @override
  String get maquetaGuardarPresupuesto => 'Save budget';

  @override
  String maquetaNombrePorDefecto(String numero) {
    return 'Mockup $numero';
  }

  @override
  String maquetaMateriales(String cantidad) {
    return 'Materials ($cantidad)';
  }

  @override
  String get maquetaEnvioMontaje => 'Delivery and setup';

  @override
  String get maquetaTotalIncluido => 'All-inclusive total';

  @override
  String get maquetaGuardaCuenta =>
      'It\'s saved to your account: reuse it in other mockups, on your phone and on your computer.';

  @override
  String get maquetaGuardaTelefono =>
      'It\'s saved only on this phone, to reuse in other mockups.';

  @override
  String get recorteNoAbre =>
      'Couldn\'t open the image. Check your connection or try another photo.';

  @override
  String get recorteFondoQuitado =>
      'Background removed. If something is left, raise the tolerance or touch up with the eraser.';

  @override
  String get recorteSinFondoLiso =>
      'No plain background was found in this photo. Use the manual eraser.';

  @override
  String get recorteNoQuitaFondo =>
      'Couldn\'t remove the background. Use the manual eraser.';

  @override
  String get recorteNadaVisible =>
      'Nothing visible is left. Tap Reset or use Restore.';

  @override
  String get recorteNoGuarda => 'Couldn\'t save the image. Try again.';

  @override
  String recorteTitulo(String titulo) {
    return 'Cut out: $titulo';
  }

  @override
  String get recorteRestablecer => 'Reset';

  @override
  String get recorteGuardar => 'Save cutout';

  @override
  String get recorteQuitarFondo => 'Remove background automatically';

  @override
  String get recorteTolerancia => 'Tolerance';

  @override
  String get recorteBorrar => 'Erase';

  @override
  String get recorteRestaurar => 'Restore';

  @override
  String get recorteDeshacer => 'Undo the last stroke';

  @override
  String get recortePincel => 'Brush';

  @override
  String get recorteAyuda =>
      'Swipe over what\'s extra. With Restore you get back what you erased by mistake.';

  @override
  String get maquetaHojaCatalogoAyuda =>
      'Your items, pieces and uploaded photos. Use the scissors to cut out the catalog photo.';

  @override
  String get maquetaHojaCatalogoVacia =>
      'You don\'t have active items yet. Create them in the Catalog tab.';

  @override
  String get maquetaFondosGuardados => 'Saved space photos';

  @override
  String get maquetaFondosVacio =>
      'There are no space photos yet. The ones you upload from the gallery or the camera are saved here, only on this phone.';

  @override
  String get maquetaEnvioCubreTodo =>
      'Delivery already covers the whole budget';

  @override
  String maquetaTePasas(String monto) {
    return 'You\'re over by $monto';
  }

  @override
  String maquetaQuedanMonto(String monto) {
    return '$monto left';
  }

  @override
  String maquetaMedidorSemantica(
    String materiales,
    String tope,
    String total,
    String presupuesto,
  ) {
    return 'Materials $materiales of $tope. Total $total of $presupuesto. Tap to edit the budget.';
  }

  @override
  String get maquetaMaterial => 'Materials: ';

  @override
  String maquetaEnvioMontajeMedidor(String monto) {
    return 'Delivery/Setup: $monto';
  }

  @override
  String get maquetaTotalMayus => 'TOTAL: ';

  @override
  String get maquetaAyudaTelefono =>
      'Tap an item below to place it. Drag it with one finger; with two fingers you resize and rotate it.';

  @override
  String get maquetaAyudaWebDerecha =>
      'Click an item on the right to place it and drag it with the mouse. When it is selected, use the handles to rotate or resize it.';

  @override
  String get maquetaAyudaWebAbajo =>
      'Click an item below to place it and drag it with the mouse. When it is selected, use the handles to rotate or resize it.';

  @override
  String get maquetaSubirFoto => 'Upload Photo';

  @override
  String get maquetaCambiarFoto => 'Change Photo';

  @override
  String get maquetaDuplicar => 'Duplicate';

  @override
  String get maquetaSinPlantillas =>
      'You don\'t have templates yet. Build a mockup in \"My space\" and tap \"Save template\" to reuse it with other clients.';

  @override
  String maquetaTotalPlantilla(String monto) {
    return 'Total: $monto';
  }

  @override
  String maquetaDesglosePlantilla(String materiales, String envio) {
    return '$materiales in items + $envio for delivery and setup';
  }

  @override
  String maquetaFaltan(String cantidad) {
    return '. $cantidad are no longer in the catalog.';
  }

  @override
  String get maquetaUsarPlantilla => 'Use template';

  @override
  String get maquetaBorrarPlantilla => 'Delete template';

  @override
  String get maquetaMiEspacio => 'My space';

  @override
  String maquetaMisPlantillas(String cantidad) {
    return 'My templates ($cantidad)';
  }

  @override
  String get maquetaSinFecha => 'No date: total stock is used';

  @override
  String get maquetaElegirFecha => 'Choose the event date';

  @override
  String maquetaProduccionDia(String pedidos, String limite) {
    return 'That day there are already $pedidos of $limite production orders.';
  }

  @override
  String get maquetaProduccionLlenaChip => 'Production full';

  @override
  String get maquetaRotar => 'Rotate';

  @override
  String get maquetaCambiarTamano => 'Resize';

  @override
  String get authNombreVacio => 'Enter your business name.';

  @override
  String get authTelefonoVacio => 'Enter your business phone.';

  @override
  String get authCorreoVacio => 'Enter your email.';

  @override
  String get authCorreoInvalido =>
      'Check the email: it should look like name@domain.com.';

  @override
  String get authContrasenaVacia => 'Enter your password.';

  @override
  String get authContrasenaCorta => 'Use at least 8 characters.';

  @override
  String get authCorreoRegistrado => 'Enter the email you signed up with.';

  @override
  String get authCodigoVacio => 'Enter the code support sent you.';

  @override
  String get authCodigoInvalido =>
      'The code has 8 letters and numbers, like K7PM-3QXD.';

  @override
  String get authNoCoinciden => 'The passwords don\'t match.';

  @override
  String get authDatoVacio =>
      'Enter the email or phone you registered your business with.';

  @override
  String get authTelefonoInvalido =>
      'Check the phone: use only digits, spaces, + or hyphens.';

  @override
  String get authTipoAcceso => 'I lost access to my account/email';

  @override
  String get authTipoUrgente => 'Urgent error in today\'s event';

  @override
  String get authRecuperacionNeutro =>
      'If the email is registered, we\'ll send you a link to reset your password. Check your spam folder too.';

  @override
  String get authEscribeCorreoDesbloqueo =>
      'Enter your email to check the unlock.';

  @override
  String get authDesbloqueado =>
      'Support unlocked your access. You can try again now.';

  @override
  String get authSinDesbloqueo =>
      'There\'s no unlock for this email yet. If you already talked to support, wait a moment.';

  @override
  String get authNoComprobado =>
      'We couldn\'t check it. Check your connection and try again.';

  @override
  String get authQuedaUno => 'You have 1 attempt left before a 15-minute lock.';

  @override
  String authQuedan(String cantidad) {
    return 'You have $cantidad attempts left before a 15-minute lock.';
  }

  @override
  String get authCuentaCreada => 'Account created. Sign in.';

  @override
  String get authCreaCuenta => 'Create your account';

  @override
  String get authRecuperaContrasena => 'Recover your password';

  @override
  String get authIniciaSesion => 'Sign in';

  @override
  String get authDescRegistro => 'Start with your business details.';

  @override
  String get authDescRecuperacion => 'Enter the email linked to your account.';

  @override
  String get authDescInicio => 'Sign in with your business email.';

  @override
  String get authDescWeb =>
      'Sign in with the same account you use on your phone.';

  @override
  String get authCorreo => 'Email';

  @override
  String get authOlvidaste => 'Forgot your password?';

  @override
  String get authContactarSoporte =>
      'Lost access to your email or account? Contact support';

  @override
  String get authTengoCodigo => 'I have a support code';

  @override
  String get authAlMenos8 => 'At least 8 characters.';

  @override
  String get authRecuperarWhatsapp =>
      'I can\'t access my email (Recover via WhatsApp)';

  @override
  String authBloqueo(String tiempo) {
    return 'For your security we locked sign-in after several failed attempts. You can try again in $tiempo. If you forgot your password, you can recover it.';
  }

  @override
  String get authYaDesbloquearon => 'I was already unlocked';

  @override
  String get authValidarRegistro => 'Confirm sign-up';

  @override
  String get authValidarCorreo => 'Confirm email';

  @override
  String get authValidarAcceso => 'Sign in';

  @override
  String get authSinRegistroWeb =>
      'Don\'t have an account yet? Create it in the EventaFlex app on your phone.';

  @override
  String get authSinCuenta => 'Don\'t have an account yet?';

  @override
  String get authCrearCuenta => 'Create account';

  @override
  String get authVolverInicio => 'Back to sign in';

  @override
  String get authIniciarSesion => 'Sign in';

  @override
  String get authLeeAcepta =>
      'Read and accept the documents to create your account.';

  @override
  String get authAceptoTerminos => 'Acepto los Términos y Condiciones.';

  @override
  String get authVerTerminos => 'View Terms and Conditions';

  @override
  String get authAceptoPrivacidad => 'Acepto la Política de Privacidad.';

  @override
  String get authVerPrivacidad => 'View Privacy Policy';

  @override
  String get authAceptoResponsable =>
      'Acepto ser el Responsable del tratamiento de los datos de mis clientes (LOPDP).';

  @override
  String get authMarcaTres => 'Check all three boxes to continue signing up.';

  @override
  String authNoEnviaSolicitud(String error) {
    return 'Couldn\'t send the request. $error';
  }

  @override
  String get authAyudaAcceso => 'Access help';

  @override
  String get authSolicitudEnviada => 'Request sent';

  @override
  String get authAyudaDesc =>
      'Write to us even if you can\'t sign in. We\'ll reply by WhatsApp, phone or email.';

  @override
  String get authEnviadaDesc =>
      'We have your request. Keep the reference in case you write to us again.';

  @override
  String get authCorreoRegistradoCampo => 'Registered email';

  @override
  String get authTelefonoContacto => 'Contact phone or WhatsApp';

  @override
  String get authTelefonoContactoAyuda =>
      'We\'ll contact you here if you can\'t use your email.';

  @override
  String get authUrgente => 'We\'ll handle it as urgent.';

  @override
  String get authDescripcion => 'Description';

  @override
  String get authDescripcionAyuda =>
      'What happened, since when and what you need.';

  @override
  String get authAvisoDatos =>
      'We\'ll use this information only to answer your request.';

  @override
  String get authReferencia => 'Reference';

  @override
  String authTeContactaremos(String telefono, String correo) {
    return 'We\'ll contact you directly by WhatsApp or phone at $telefono, or by email at $correo.';
  }

  @override
  String get authCasoUrgente => 'We marked your case as urgent.';

  @override
  String get authSolicitudPendiente =>
      'Offline: the request was saved on the phone and will be sent automatically when the connection returns.';

  @override
  String get authCodigoNoValido =>
      'The email or code isn\'t valid, or the code has expired. Check them or ask support for a new one.';

  @override
  String get authDemasiadosIntentos =>
      'You made too many attempts in a row. Wait a minute and try again.';

  @override
  String get authSinInternet =>
      'No internet connection. Connect and try again.';

  @override
  String get authSoporteNoDisponible =>
      'The support service isn\'t available right now. Try again later.';

  @override
  String get authCodigoSoporte => 'Support code';

  @override
  String get authCodigoListo =>
      'Done: you can now sign in with your new password.';

  @override
  String get authCodigoDesc =>
      'Enter the code support sent you and choose a new password.';

  @override
  String get authContrasenaCambio =>
      'Your password changed. For security we closed the sessions open on other phones. The code can\'t be used again.';

  @override
  String get authIrIniciar => 'Go to sign in';

  @override
  String get authCorreoCuenta => 'Your account email';

  @override
  String get authCodigoVence =>
      'Expires 30 minutes after it was sent. Works once.';

  @override
  String get authContrasenaNueva => 'New password';

  @override
  String get authContrasenaNuevaAyuda =>
      'At least 8 characters. Only you will know it.';

  @override
  String get authMostrarContrasena => 'Show password';

  @override
  String get authOcultarContrasena => 'Hide password';

  @override
  String get authRepiteContrasena => 'Repeat the new password';

  @override
  String get authCambiarContrasena => 'Change password';

  @override
  String get authNegocioNoExiste =>
      'There\'s no active business registered with those details. Check that it\'s the email or phone you created your account with.';

  @override
  String get authDemasiadasConsultas =>
      'You made too many requests in a row. Wait a minute and try again.';

  @override
  String get authNoAbreWhatsapp =>
      'Couldn\'t open WhatsApp. Is it installed on your phone?';

  @override
  String get authRecuperarWhatsappTitulo => 'Recover via WhatsApp';

  @override
  String get authWhatsappDesc =>
      'If you can\'t open your email anymore, support will send you a code so you can choose a new password.';

  @override
  String get authWhatsappRegistrada =>
      'Your request was registered. Write to us on WhatsApp and we\'ll send you your code.';

  @override
  String get authDatoNegocio => 'Business email or phone';

  @override
  String get authDatoNegocioAyuda =>
      'The one you used to register your business.';

  @override
  String get authVerificarWhatsapp => 'Verify and open WhatsApp';

  @override
  String get authCodigoWhatsapp =>
      'Support will confirm your identity on WhatsApp and send you an 8-character code. It expires in 30 minutes and works only once.';

  @override
  String get authYaTengoCodigo => 'I already have my code';

  @override
  String get authAbrirWhatsappOtraVez => 'Open WhatsApp again';

  @override
  String get authSincronizacionReiniciada =>
      'Support reset your data sync. The next time you open the app, its temporary memory will be cleared.';

  @override
  String get authSinPerfil => 'We couldn\'t find your business profile.';

  @override
  String get authSuspendido =>
      'Your business is suspended. You can\'t access its data.';

  @override
  String get authBienvenido => 'Welcome to EventaFlex';

  @override
  String get authBienvenidaDesc => 'A space to organize your events business.';

  @override
  String get authSesionIniciada => 'Signed in';

  @override
  String get authCuentaActiva => 'Your account is active.';

  @override
  String get authLema =>
      'Quote, schedule and get paid for your events in one place.';

  @override
  String get authLogoSemantica =>
      'EventaFlex logo. Activate to see the burst balloon';

  @override
  String get errorSinPermiso => 'You don\'t have permission to do this.';

  @override
  String get errorSinConexion =>
      'No internet connection. Check your network and try again.';

  @override
  String get errorGuardar =>
      'Something went wrong while saving the data. Try again.';

  @override
  String get errorGeneral => 'Something went wrong. Try again.';

  @override
  String get errorCorreoEnUso =>
      'That email is already registered. Sign in or recover your password.';

  @override
  String get errorCorreoFormato => 'The email doesn\'t have a valid format.';

  @override
  String get errorContrasenaDebil =>
      'The password is too weak. Use at least 8 characters.';

  @override
  String get errorCredenciales => 'Incorrect email or password.';

  @override
  String get errorCuentaDeshabilitada =>
      'This account is disabled. Contact support.';

  @override
  String get errorDemasiadosIntentos =>
      'Too many attempts. Wait a moment and try again.';

  @override
  String get errorRegistroDeshabilitado =>
      'Sign-up with email and password isn\'t enabled.';

  @override
  String get errorAutenticacion =>
      'Something went wrong while signing in. Try again.';

  @override
  String get logoVacia => 'The image is empty.';

  @override
  String get logoNoAbre =>
      'We couldn\'t open that photo. Try another one or take a screenshot of it.';

  @override
  String get logoNoSube =>
      'Couldn\'t upload the image. Check your internet connection and try again.';

  @override
  String get logoNoValida =>
      'The image isn\'t valid. Choose another one in JPG or PNG format.';

  @override
  String get logoSinRespuesta =>
      'The image service didn\'t respond. Try again later.';

  @override
  String get logoDireccionNoValida =>
      'The image service returned an invalid address.';

  @override
  String get perfilRevisaDatos => 'Check the profile details.';

  @override
  String get perfilLogoNoValido => 'The logo address isn\'t valid.';

  @override
  String get portafolioNoExiste => 'The work no longer exists.';

  @override
  String get imagenNoConfigurado => 'The image service isn\'t set up.';

  @override
  String get imagenRutaNoValida => 'Invalid image path.';

  @override
  String get sesionTerminada => 'Your session ended. Sign in again.';

  @override
  String get imagenSinPermiso =>
      'You don\'t have permission to view or save this image.';

  @override
  String get imagenCuentaEliminando =>
      'Your account is being deleted: images are no longer saved.';

  @override
  String get imagenPesada => 'The image is too large (maximum 1 MB).';

  @override
  String get imagenNoValida => 'The file isn\'t a valid image.';

  @override
  String get imagenSinRespuesta =>
      'The image service didn\'t respond. Try again.';

  @override
  String get borradoEnCurso =>
      'The deletion is in progress and your account is locked for changes. Try again in a few minutes to finish it.';

  @override
  String get borradoNoConfigurado => 'Full deletion isn\'t set up.';

  @override
  String borradoSinConexion(String enCurso) {
    return 'No connection to the deletion service. $enCurso';
  }

  @override
  String get borradoConfirma =>
      'Confirm your password again and try once more.';

  @override
  String borradoNoPermitido(String correo) {
    return 'This account can\'t be deleted from the app. Write to us at $correo.';
  }

  @override
  String get bloqueoConfirmaIdentidad =>
      'Confirm your identity to turn on the lock';

  @override
  String get bloqueoNoGuardado =>
      'Couldn\'t save it on the phone. It will apply only to this session.';

  @override
  String get bloqueoFinanzas => 'Unlock your finances';

  @override
  String get bloqueoApp => 'Unlock EventaFlex';

  @override
  String get bloqueoCancelado => 'Your identity wasn\'t confirmed. Try again.';

  @override
  String get bloqueoSinBiometria =>
      'This phone doesn\'t have a fingerprint or PIN set up. Turn it on in the phone settings.';

  @override
  String get bloqueoError => 'Couldn\'t use the phone lock. Try again.';

  @override
  String get fotoDebeSerJpg =>
      'The photo must be JPG. Choose another photo or take it with the camera.';

  @override
  String get fotoPesada =>
      'The photo is too large (maximum 1 MB). Choose another photo.';

  @override
  String maquetaTopeImagenes(String maximo) {
    return 'You reached the maximum of $maximo images between pieces and cutouts. Delete one to save another.';
  }

  @override
  String get maquetaSinRecorteSincronizado =>
      'This item doesn\'t support a synced cutout.';

  @override
  String get maquetaIdPiezaNoValido => 'Invalid piece id.';

  @override
  String get notificacionesCanal => 'Reminders and events';

  @override
  String get notificacionesCanalDetalle =>
      'Notices about upcoming events, balances and reminders.';

  @override
  String get vozSoloEspanol => 'The voice assistant and Flexi work in Spanish.';

  @override
  String get microfonoAyuda => 'Press and hold, then drag to move it';

  @override
  String get microfonoTooltip => 'Flexi, your assistant';

  @override
  String get documentoIdioma => 'Document language';

  @override
  String get documentoEspanol => 'Español';

  @override
  String get documentoIngles => 'English';

  @override
  String pdfTituloDocumento(String negocio) {
    return 'Quote $negocio';
  }

  @override
  String pdfNotas(String notas) {
    return 'Notes: $notas';
  }

  @override
  String get pdfClausulasTitulo => 'Warranty clauses';

  @override
  String get pdfSinClausulas => 'The business has not set up warranty clauses.';

  @override
  String pdfTelefono(String telefono) {
    return 'Phone: $telefono';
  }

  @override
  String get pdfProforma => 'QUOTE';

  @override
  String pdfNumero(String numero) {
    return 'No. $numero';
  }

  @override
  String get pdfCliente => 'Client';

  @override
  String get pdfIdentificacion => 'ID / Tax number';

  @override
  String get pdfCorreo => 'Email';

  @override
  String get pdfDireccion => 'Address';

  @override
  String get pdfEmitida => 'Issued';

  @override
  String get pdfCantidad => 'Qty';

  @override
  String get pdfDescripcion => 'Description';

  @override
  String get pdfPrecioUnitario => 'Unit price';

  @override
  String get pdfSubtotal => 'Subtotal';

  @override
  String get pdfDescuentoVolumen => '(volume discount)';

  @override
  String get pdfSubtotalProductos => 'Products subtotal';

  @override
  String get pdfDescuento => 'Discount';

  @override
  String get pdfEnvioGratis => 'Free delivery / Courtesy';

  @override
  String get pdfTransporte => 'Transport / Delivery';

  @override
  String get pdfTotalPagar => 'TOTAL DUE';

  @override
  String get pdfAnticipo => 'Deposit paid';

  @override
  String get pdfSaldo => 'BALANCE DUE';

  @override
  String get docCintaAgenda => 'BOOKINGS OPEN';

  @override
  String get docCintaPromocion => 'SPECIAL OFFER';

  @override
  String get docCintaAviso => 'IMPORTANT NOTICE';

  @override
  String get docSubtituloAgenda => 'Book your date early';

  @override
  String get docSubtituloPromocion => 'Featured catalog';

  @override
  String get docSubtituloAviso => 'Save these dates';

  @override
  String get docCintaNoDisponible => 'DATES UNAVAILABLE';

  @override
  String get docTitularNoDisponible => 'Fully booked';

  @override
  String get docFraseNoDisponible =>
      'Thanks for choosing us. Message us for other dates.';

  @override
  String get docCintaUltimosCupos => 'LAST SPOTS';

  @override
  String get docTitularUltimosCupos => 'Only a few dates left!';

  @override
  String get docFraseUltimosCupos => 'Book before they are gone!';

  @override
  String get docCintaSemana => 'THIS WEEK';

  @override
  String get docTitularSemana => 'This week\'s best';

  @override
  String get docFraseSemana => 'Order yours on WhatsApp';

  @override
  String get docEscribenos => 'Message us on WhatsApp';

  @override
  String get docUltimosCupos => 'Last spots';

  @override
  String get docAgotado => 'Sold out';

  @override
  String docPagina(String actual, String total) {
    return 'Page $actual of $total';
  }

  @override
  String get docSinProductos => 'No products selected.';

  @override
  String get docTrabajos => 'Our work';

  @override
  String get docPortafolio => 'Portfolio';

  @override
  String docVigencia(String fecha) {
    return 'Prices valid as of $fecha';
  }

  @override
  String get docTituloCatalogo => 'Products and services catalog';

  @override
  String get docTemporadaDefecto => 'Celebration season';

  @override
  String get docSaludoDefecto => 'Let\'s celebrate together!';

  @override
  String waHola(String nombre, String firma) {
    return 'Hi$nombre$firma';
  }

  @override
  String waFirma(String negocio) {
    return ', this is $negocio';
  }

  @override
  String waCobro(String hola, String saldo, String fecha) {
    return '$hola. Just a friendly reminder of the pending balance of $saldo for your event on $fecha. Let me know when you make the payment. Thank you!';
  }

  @override
  String waSaludo(String hola, String fecha) {
    return '$hola. I\'m writing about your event on $fecha.';
  }

  @override
  String waEntregaHoy(String hola) {
    return '$hola. Today we are delivering your order. I\'ll message you when we\'re on our way. Thank you!';
  }

  @override
  String waEntregaManana(String hola) {
    return '$hola. Tomorrow we are delivering your order. I\'ll message you when we\'re on our way. Thank you!';
  }

  @override
  String waRetiroHoy(String hola) {
    return '$hola. Today we will pick up the rented items. I\'ll message you when we\'re on our way. Thank you!';
  }

  @override
  String waRetiroManana(String hola) {
    return '$hola. Tomorrow we will pick up the rented items. I\'ll message you when we\'re on our way. Thank you!';
  }

  @override
  String waCotizacionDetallada(
    String hola,
    String fecha,
    String detalle,
    String total,
  ) {
    return '$hola 😊\nHere is your quote for $fecha:\n$detalle\nTotal: $total\nA deposit secures your date. If you like, we can adjust something to fit your budget.';
  }

  @override
  String waArticulosMas(String cantidad) {
    return '• and $cantidad more items';
  }

  @override
  String waMaqueta(String total) {
    return 'This is how your event decoration would look. All-inclusive total: $total (items, delivery and setup).';
  }

  @override
  String get waVistaPrevia => 'Message for your client';

  @override
  String get waVistaPreviaAyuda =>
      'Review the message; you can edit it before sending.';

  @override
  String get waAbrir => 'Open WhatsApp';

  @override
  String get hrTitulo => 'Event instructions';

  @override
  String get hrCliente => 'Client';

  @override
  String get hrTelefono => 'Phone';

  @override
  String get hrFecha => 'Date';

  @override
  String get hrHora => 'Arrival time';

  @override
  String get hrLugar => 'Venue';

  @override
  String get hrDireccion => 'Address';

  @override
  String get hrMapa => 'Map';

  @override
  String get hrArticulos => 'Items';

  @override
  String get hrNotas => 'Special notes';

  @override
  String get hrPendientes => 'To do';

  @override
  String get anularGasto => 'Void expense';

  @override
  String get anularGastoPregunta => 'Void this expense?';

  @override
  String get anularGastoAyuda =>
      'It stays on the list with its reason but no longer counts. This can\'t be undone.';

  @override
  String get motivoAnulacion => 'Reason';

  @override
  String get motivoAnulacionCorto => 'Give a reason (at least 3 characters).';

  @override
  String get registrarCorreccion => 'Record the corrected expense';

  @override
  String get registrarCorreccionAyuda =>
      'Next you enter the right amount or description; it\'s saved linked to the voided one.';

  @override
  String get botonAnular => 'Void';

  @override
  String get gastoAnulado => 'Expense voided.';

  @override
  String get gastoAnuladoCorregido => 'Expense voided and correction recorded.';

  @override
  String gastoAnuladoEtiqueta(String fecha, String motivo) {
    return 'Voided · $motivo · $fecha';
  }

  @override
  String gastoAnuladoSinFecha(String motivo) {
    return 'Voided · $motivo';
  }

  @override
  String get gastoCorrigeA => 'Corrects a voided expense';

  @override
  String gastoNoAnulado(String error) {
    return 'Couldn\'t void it: $error';
  }

  @override
  String get gastosFinalizado =>
      'The event is over: no new expenses, but you can void one and record its correction.';

  @override
  String get finanzasPorMes => 'Finances by month';

  @override
  String get verPorMes => 'View by month';

  @override
  String get pestanaGananciaEventos => 'Profit by events';

  @override
  String get pestanaCobradoMes => 'Collected in the month';

  @override
  String get pestanaPorConciliar => 'Pending';

  @override
  String gananciaEventosMesAyuda(String mes) {
    return 'Profit by the month\'s events: Confirmed or Finished events dated in $mes, what each collected minus its expenses (voided ones excluded), even if the money came in another month.';
  }

  @override
  String cobradoMesAyuda(String mes) {
    return 'Payments received in $mes by their date, from any event, including deposits for events in other months.';
  }

  @override
  String conciliarMesAyuda(String mes) {
    return 'Pending / to reconcile: $mes bookings with a balance and quotes whose date has passed.';
  }

  @override
  String sinEventosMes(String mes) {
    return 'No Confirmed or Finished events in $mes.';
  }

  @override
  String sinPagosMes(String mes) {
    return 'No payments were recorded in $mes.';
  }

  @override
  String sinConciliarMes(String mes) {
    return 'Nothing to reconcile in $mes.';
  }

  @override
  String reservasConSaldo(String saldo) {
    return 'Bookings with a balance: $saldo';
  }

  @override
  String get cotizacionesVencidas => 'Quotes with a past date';

  @override
  String pagoDeEvento(String fecha, String evento) {
    return '$fecha · Event on $evento';
  }

  @override
  String eventoGananciaDetalle(String fecha, String cobrado, String gastos) {
    return '$fecha · Collected $cobrado · Expenses $gastos';
  }

  @override
  String get cifraOculta => 'Hidden';

  @override
  String get maquetaAdornos => 'Quick decorations';

  @override
  String get adornoNuevo => 'New decoration';

  @override
  String get adornoTipo => 'Type';

  @override
  String get adornoColores => 'Colors (one or two)';

  @override
  String get adornoModo => 'How it counts in the quote';

  @override
  String get adornoRamo => 'Flower bouquet';

  @override
  String get adornoRacimo => 'Balloon cluster';

  @override
  String get adornoColumna => 'Balloon column';

  @override
  String get adornoGuirnalda => 'Balloon garland';

  @override
  String get adornoLazo => 'Bow';

  @override
  String get colorAzulNoche => 'Night blue';

  @override
  String get colorLila => 'Soft lilac';

  @override
  String get colorMenta => 'Mint';

  @override
  String get colorAmbar => 'Amber';

  @override
  String get colorCoral => 'Coral';

  @override
  String get colorBlanco => 'White';

  @override
  String get adornoModoVisual => 'Visual only (\$0)';

  @override
  String get adornoModoEnlazado => 'Catalog item';

  @override
  String get adornoModoEstimado => 'Estimated price';

  @override
  String get adornoModoVisualAyuda =>
      'Shows on the mockup and the image, but doesn\'t add up or go to the quote.';

  @override
  String get adornoModoEnlazadoAyuda =>
      'Counts as one unit of the item, with its price and that day\'s stock.';

  @override
  String get adornoModoEstimadoAyuda =>
      'Adds to the budget and reaches the quote marked as an estimated price.';

  @override
  String get adornoArticulo => 'Item';

  @override
  String get adornoSinArticulos => 'There are no active catalog items yet.';

  @override
  String get adornoPrecio => 'Estimated price per unit';

  @override
  String get adornoFaltaColor => 'Choose one or two colors.';

  @override
  String get adornoFaltaArticulo => 'Choose the catalog item.';

  @override
  String get adornoFaltaPrecio =>
      'Enter a price above \$0 and up to \$1,000,000.00.';

  @override
  String get adornoColocar => 'Place';

  @override
  String get adornoSoloVisual => 'Drawing only';

  @override
  String get precioEstimadoEtiqueta => 'Estimated price';

  @override
  String get confirmarPrecio => 'Confirm price';

  @override
  String get confirmarPrecioAyuda =>
      'Enter the final price: the line is no longer marked as estimated.';

  @override
  String get precioConfirmado => 'Price confirmed.';

  @override
  String get adornoConLazo => 'With a bow';

  @override
  String get adornoConLazoAyuda =>
      'Adds a bow in the second color at the base.';

  @override
  String get exportarTitulo => 'How do you want to share the mockup?';

  @override
  String get exportarJpeg => 'Image for WhatsApp';

  @override
  String get exportarJpegAyuda =>
      '1080 px JPEG with your logo and business name.';

  @override
  String get exportarPdf => 'A4 PDF floor plan';

  @override
  String get exportarPdfAyuda =>
      'Sheet with quantities, finishes, sizes and placement of each item.';

  @override
  String get exportarMedidasAyuda =>
      'Venue size (optional). Without it, the sheet only shows each item\'s area.';

  @override
  String get exportarAncho => 'Width';

  @override
  String get exportarFondo => 'Depth';

  @override
  String get exportarMedidaInvalida =>
      'Enter meters between 0.5 and 200, for example 6.5.';

  @override
  String get exportarGenerarPdf => 'Create PDF';

  @override
  String get maquetaNoGeneraPdf => 'The PDF couldn\'t be created. Try again.';

  @override
  String get planoTitulo => 'Decoration floor plan';

  @override
  String planoTituloDocumento(String negocio) {
    return 'Floor plan · $negocio';
  }

  @override
  String get planoSinMedidas => 'No venue size: placement is shown by area.';

  @override
  String planoMedidas(String medidas) {
    return 'Venue: $medidas. Approximate sizes, as a visual guide; not a technical drawing.';
  }

  @override
  String planoAnchoEspacio(String metros) {
    return '$metros wide';
  }

  @override
  String planoFondoEspacio(String metros) {
    return '$metros deep';
  }

  @override
  String get planoEspacioTitulo => 'Venue mockup';

  @override
  String get planoAdornosTitulo => 'Decorations (extra layer)';

  @override
  String get planoSinEspacio => 'There are no venue items in the mockup yet.';

  @override
  String get planoColElemento => 'Item';

  @override
  String get planoColCantidad => 'Qty';

  @override
  String get planoColAcabado => 'Finish';

  @override
  String get planoColMedida => 'Size';

  @override
  String get planoColUbicacion => 'Proposed placement';

  @override
  String get planoColSubtotal => 'Subtotal';

  @override
  String get planoDelCatalogo => 'From the catalog';

  @override
  String get planoPiezaPropia => 'Custom piece';

  @override
  String get planoConLazo => 'with a bow';

  @override
  String planoAncho(String metros) {
    return '≈ $metros wide';
  }

  @override
  String planoDesdeIzquierda(String metros) {
    return '$metros from the left';
  }

  @override
  String planoDesdeFondo(String metros) {
    return '$metros from the back';
  }

  @override
  String get zonaFondo => 'Back';

  @override
  String get zonaCentro => 'Center';

  @override
  String get zonaFrente => 'Front';

  @override
  String get ladoIzquierda => 'left';

  @override
  String get ladoDerecha => 'right';

  @override
  String get planoArticulos => 'Items';

  @override
  String get planoEnvio => 'Delivery and setup';

  @override
  String get planoTotal => 'Total';

  @override
  String get planoPresupuesto => 'Client budget';

  @override
  String planoNotaEstimado(String etiqueta) {
    return '($etiqueta): price to be confirmed with the business.';
  }
}
