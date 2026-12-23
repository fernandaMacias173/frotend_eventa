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

  @override
  String get navInicio => 'Inicio';

  @override
  String get navAgenda => 'Agenda';

  @override
  String get navCotizador => 'Cotizador';

  @override
  String get navCatalogo => 'Catálogo';

  @override
  String get navClientes => 'Clientes';

  @override
  String get tituloCatalogo => 'Catálogo y Portafolio';

  @override
  String get tituloClientes => 'Clientes y Finanzas';

  @override
  String get perfilNegocio => 'Perfil del negocio';

  @override
  String get menuSeguridad => 'Seguridad';

  @override
  String get menuSoporte => 'Soporte';

  @override
  String get menuPrivacidad => 'Privacidad y cuenta';

  @override
  String get menuAcercaDe => 'Acerca de EventaFlex';

  @override
  String get menuCerrarSesion => 'Cerrar sesión';

  @override
  String get menuGuia => 'Cómo funciona esta sección';

  @override
  String get menuPerfil => 'Menú de perfil';

  @override
  String get menuTuCuenta => 'Tu cuenta';

  @override
  String volverA(String seccion) {
    return 'Volver a $seccion';
  }

  @override
  String get guiaEntendido => 'Entendido';

  @override
  String get cambiarAModoClaro => 'Cambiar a modo claro';

  @override
  String get cambiarAModoOscuro => 'Cambiar a modo oscuro';

  @override
  String get guiaInicio =>
      'Aquí ves lo urgente del día: alertas, lo que te deben y cuánto vas ganando este mes. Toca una alerta para abrir el evento.';

  @override
  String get guiaAgenda =>
      'Verde: hay espacio. Amarillo: casi lleno. Rojo: fecha bloqueada. Toca un día para ver sus eventos. Un Borrador no ocupa capacidad hasta que registras un anticipo.';

  @override
  String get guiaCotizador =>
      'Elige cliente y fecha y suma artículos: el total se calcula solo. Al guardar queda como Borrador; con el anticipo pasa a Reserva parcial y la fecha se bloquea.';

  @override
  String get guiaCatalogo =>
      'Crea tus artículos con su forma de cobro (unidad, hora, día o paquete). Desde aquí también generas el catálogo PDF para enviarlo por WhatsApp.';

  @override
  String get guiaClientes =>
      'Tus clientes se clasifican solos en Nuevo, Recurrente o VIP según sus eventos. Abre uno para ver lo que te debe o cotizarle de nuevo.';

  @override
  String get guiaPerfil =>
      'Datos del negocio, logo, cláusulas de garantía y límite de producción diaria. Lo que guardes aquí aparece en tus proformas y catálogos.';

  @override
  String saludoNegocio(String nombre) {
    return 'Hola, $nombre';
  }

  @override
  String get saludoNavidad => 'Felices fiestas';

  @override
  String get saludoSanValentin => 'Feliz San Valentín';

  @override
  String get saludoDiaMadre => 'Feliz Día de la Madre';

  @override
  String get atajoCotizar => 'Cotizar';

  @override
  String get atajoCotizarDescripcion => 'Nueva cotización';

  @override
  String get atajoArticulo => 'Artículo';

  @override
  String get atajoArticuloDescripcion => 'Agregar artículo';

  @override
  String get atajoCliente => 'Cliente';

  @override
  String get atajoClienteDescripcion => 'Nuevo cliente';

  @override
  String get atajoPerfil => 'Perfil';

  @override
  String get metricaPorCobrar => 'Por cobrar (reservas)';

  @override
  String get metricaPorCobrarVacia =>
      'No tienes saldos por cobrar en tus reservas.';

  @override
  String get metricaPendientes => 'Cotizaciones pendientes';

  @override
  String get metricaPendientesVacia =>
      'No tienes cotizaciones pendientes. Crea una en el Cotizador.';

  @override
  String get metricaClientes => 'Clientes · VIP';

  @override
  String get metricaClientesVacia =>
      'Aún no tienes clientes. Se agregan al cotizar o desde Clientes y Finanzas.';

  @override
  String proximosEventos(String cantidad) {
    return 'Próximos eventos agendados ($cantidad)';
  }

  @override
  String get proximosVacio =>
      'Sin eventos reservados por ahora. Registra un abono en la Agenda para reservar una fecha.';

  @override
  String proximoDetalle(String fecha, String saldo) {
    return '$fecha · Saldo $saldo';
  }

  @override
  String get gananciaNetaReal => 'Ganancia Neta Real';

  @override
  String errorLeerGastos(String error) {
    return 'No pudimos leer los gastos: $error';
  }

  @override
  String get finanzasCobrado => 'Cobrado';

  @override
  String get finanzasGastos => 'Gastos';

  @override
  String get alertasTitulo => 'Alertas';

  @override
  String get alertasVacio => 'Todo en orden';

  @override
  String get alertasVacioDetalle =>
      'No hay eventos ni cobros urgentes en los próximos días.';

  @override
  String alertaConflictoStock(String fecha) {
    return 'Conflicto de stock el $fecha';
  }

  @override
  String alertaConflictoStockDetalle(
    String articulo,
    String usado,
    String total,
  ) {
    return '$articulo: reservaste $usado y solo tienes $total.';
  }

  @override
  String get alertaUnArticulo => 'Un artículo';

  @override
  String alertaConflictoProduccion(String fecha) {
    return 'Conflicto de producción el $fecha';
  }

  @override
  String alertaConflictoProduccionDetalle(String pedidos, String limite) {
    return 'Hay $pedidos pedidos y tu límite es $limite por día.';
  }

  @override
  String get alertaParaHoy => 'Para hoy';

  @override
  String alertaVencidoDesde(String fecha) {
    return 'Vencido desde el $fecha';
  }

  @override
  String alertaCobrarSaldo(String cliente, String monto) {
    return 'Cobrar saldo de $cliente: $monto';
  }

  @override
  String alertaCobrarSaldoDetalle(String cuando, String fecha) {
    return 'Evento $cuando ($fecha).';
  }

  @override
  String alertaEventoProximo(String cuando, String cliente) {
    return '$cuando: evento de $cliente';
  }

  @override
  String get cuandoHoy => 'Hoy';

  @override
  String get cuandoManana => 'Mañana';

  @override
  String cuandoEnDias(String dias) {
    return 'En $dias días';
  }

  @override
  String get recordarSaldoWhatsapp => 'Recordar el saldo por WhatsApp';

  @override
  String get notificacionesActivadas => 'Notificaciones activadas.';

  @override
  String get notificacionesLuego =>
      'Puedes activarlas luego en los ajustes del teléfono.';

  @override
  String get notificacionesActivar => 'Activa las notificaciones';

  @override
  String get notificacionesActivarDetalle =>
      'Para avisarte de eventos, cobros y recordatorios aunque la app esté cerrada.';

  @override
  String get botonActivar => 'Activar';

  @override
  String get botonNuevo => 'Nuevo';

  @override
  String get botonReintentar => 'Reintentar';

  @override
  String noSePudoActualizar(String error) {
    return 'No se pudo actualizar. $error';
  }

  @override
  String noSePudoEliminar(String error) {
    return 'No se pudo eliminar. $error';
  }

  @override
  String get recordatoriosTitulo => 'Recordatorios';

  @override
  String get recordatoriosVacio => 'Sin recordatorios pendientes.';

  @override
  String get recordatorioVencido => 'vencido';

  @override
  String get recordatorioEliminar => 'Eliminar recordatorio';

  @override
  String get recordatorioEliminado => 'Recordatorio eliminado.';

  @override
  String get recordatorioGuardado => 'Recordatorio guardado.';

  @override
  String recordatorioNoGuardado(String error) {
    return 'No se pudo guardar el recordatorio. $error';
  }

  @override
  String get recordatorioNuevo => 'Nuevo recordatorio';

  @override
  String get recordatorioAyuda =>
      'Te avisaremos con una notificación en el teléfono, aunque no tengas internet.';

  @override
  String get recordatorioQue => '¿Qué tienes que recordar?';

  @override
  String get recordatorioDia => 'Día';

  @override
  String get recordatorioHora => 'Hora';

  @override
  String get recordatorioEvento => 'Evento (opcional)';

  @override
  String get recordatorioSinEvento => 'Sin evento';

  @override
  String get recordatorioGuardar => 'Guardar recordatorio';

  @override
  String get recordatorioSugerencia1 => 'Comprar insumos';

  @override
  String get recordatorioSugerencia2 => 'Confirmar diseño del pastel';

  @override
  String get recordatorioSugerencia3 => 'Cobrar saldo pendiente del 50%';

  @override
  String get recordatorioVacio => 'Escribe qué tienes que recordar.';

  @override
  String recordatorioMaximo(String maximo) {
    return 'Máximo $maximo caracteres.';
  }

  @override
  String get entregasTitulo => 'Hoy y mañana: entregas y retiros';

  @override
  String get entregasVacio => 'Nada que entregar ni recoger';

  @override
  String get entregasVacioDetalle =>
      'Aquí verás los eventos reservados de hoy y mañana, y los alquileres por días que toca recoger.';

  @override
  String movimientoEntrega(String cliente) {
    return 'Entrega · $cliente';
  }

  @override
  String movimientoRetiro(String cliente) {
    return 'Retiro · $cliente';
  }

  @override
  String checklistProgreso(String hechas, String total) {
    return 'Checklist $hechas/$total';
  }

  @override
  String get sinChecklist => 'Sin checklist';

  @override
  String get cierreRecogido => 'Recogido';

  @override
  String get cierreCerrado => 'Cerrado';

  @override
  String get cierreMarcarRecogido => 'Marcar recogido';

  @override
  String get cierreMarcarCerrado => 'Marcar cerrado';

  @override
  String cierreDeshacer(String estado) {
    return '$estado · Deshacer';
  }

  @override
  String get avisarWhatsapp => 'Avisar por WhatsApp';

  @override
  String get conexionSinRed =>
      'Sin conexión. Tus cambios se guardan en el teléfono y se enviarán al volver la red.';

  @override
  String get conexionSincronizando =>
      'Conexión restablecida. Sincronizando tus cambios…';

  @override
  String get conexionSincronizado => 'Todo sincronizado.';

  @override
  String get conexionPendiente =>
      'Algunos cambios siguen pendientes; se enviarán automáticamente.';
}
