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
}
