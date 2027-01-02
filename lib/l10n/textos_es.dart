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
  String get seguimientoPendientesAyuda =>
      'Borradores y enviadas de todas las fechas, también de meses anteriores. Toca una para abrirla en el Cotizador.';

  @override
  String get seguimientoPorCobrarAyuda =>
      'Saldos de tus reservas parciales por cliente. Toca el cliente para ver su ficha o un evento para abrir su cotización.';

  @override
  String get seguimientoFechaPasada => 'La fecha ya pasó';

  @override
  String get seguimientoSinCliente => 'Sin cliente';

  @override
  String seguimientoDetalle(String fecha, String total) {
    return '$fecha · Total $total';
  }

  @override
  String seguimientoSaldoEvento(String fecha, String saldo, String total) {
    return '$fecha · Saldo $saldo de $total';
  }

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

  @override
  String get perfilSubtitulo =>
      'Actualiza tus datos y las condiciones de tus servicios.';

  @override
  String get perfilNoEncontrado =>
      'No encontramos el perfil de tu negocio. No se creará uno automáticamente.';

  @override
  String get perfilSuspendido =>
      'Tu negocio está suspendido. No puedes editar el perfil.';

  @override
  String get perfilNombre => 'Nombre del negocio';

  @override
  String get perfilTelefono => 'Teléfono del negocio';

  @override
  String perfilLimiteAyuda(String ayuda) {
    return '$ayuda 0 si no aplica un límite.';
  }

  @override
  String get perfilClausulas => 'Cláusulas de garantía';

  @override
  String get perfilSinClausulas => 'Aún no has añadido cláusulas.';

  @override
  String perfilClausula(String numero) {
    return 'Cláusula $numero';
  }

  @override
  String perfilQuitarClausula(String numero) {
    return 'Quitar cláusula $numero';
  }

  @override
  String get perfilAnadirClausula => 'Añadir cláusula';

  @override
  String get perfilGuardando => 'Guardando…';

  @override
  String get perfilGuardar => 'Guardar cambios';

  @override
  String get perfilGuardado => 'Perfil guardado.';

  @override
  String get perfilCategoriasAplicadas =>
      'Categorías del rubro aplicadas. Revísalas y toca Guardar.';

  @override
  String get perfilCompletaCampo => 'Completa este campo.';

  @override
  String get perfilLimiteInvalido =>
      'Escribe un número entero mayor o igual a 0.';

  @override
  String get logoTitulo => 'Logo de tu negocio';

  @override
  String get logoAyuda =>
      'Aparecerá en tu perfil, tu catálogo y tus proformas. PNG, JPG o WEBP de hasta 500 KB.';

  @override
  String get logoDelNegocio => 'Logo del negocio';

  @override
  String get logoNoSeMuestra => 'No se pudo mostrar el logo.';

  @override
  String get logoSinLogo => 'Sin logo comercial.';

  @override
  String get logoSubiendo => 'Subiendo logo…';

  @override
  String get logoCambiar => 'Cambiar logo';

  @override
  String get logoElegir => 'Elegir logo';

  @override
  String get logoActualizado => 'Logo actualizado.';

  @override
  String get logoNoActualizado => 'No se pudo actualizar el logo.';

  @override
  String get logoSinGaleria => 'No se pudo abrir la galería.';

  @override
  String get rubroTitulo => 'Rubro del negocio';

  @override
  String get rubroElige => 'Elige el rubro de tu negocio.';

  @override
  String get rubroEscribe => 'Escribe tu rubro';

  @override
  String get rubroEligeOEscribe => 'Elige o escribe el rubro de tu negocio.';

  @override
  String get rubroMobiliario => 'Eventos y Alquiler de Mobiliario';

  @override
  String get rubroReposteria => 'Repostería y Postres';

  @override
  String get rubroCatering => 'Catering y Banquetes';

  @override
  String get rubroDecoracion => 'Decoración';

  @override
  String get rubroOtro => 'Otro personalizado';

  @override
  String maximoCaracteres(String maximo) {
    return 'Usa como máximo $maximo caracteres.';
  }

  @override
  String get categoriasTitulo => 'Categorías de tu negocio';

  @override
  String get categoriasAyuda =>
      'Organizan tu catálogo y tu cotizador. Puedes crear las que necesites.';

  @override
  String get categoriasVacio => 'Aún no has añadido categorías.';

  @override
  String categoriaQuitar(String categoria) {
    return 'Quitar $categoria';
  }

  @override
  String get categoriaNueva => 'Nueva categoría';

  @override
  String get categoriaAnadir => 'Añadir categoría';

  @override
  String get categoriasSugeridas => 'Añadir categorías sugeridas del rubro';

  @override
  String get categoriaEscribe => 'Escribe el nombre de la categoría.';

  @override
  String categoriaMaximo(String maximo) {
    return 'Puedes tener hasta $maximo categorías.';
  }

  @override
  String get categoriaRepetida => 'Esa categoría ya existe.';

  @override
  String get limiteMontajes => 'Máximo de montajes por día';

  @override
  String get limiteMontajesMobiliario =>
      'Eventos que tu equipo puede montar y entregar el mismo día.';

  @override
  String get limiteMontajesDecoracion =>
      'Decoraciones que puedes montar en sitio el mismo día.';

  @override
  String get limitePedidos => 'Máximo de pedidos por día';

  @override
  String get limitePedidosAyuda =>
      'Pedidos (tortas, postres, mesas dulces) que tu cocina puede preparar el mismo día.';

  @override
  String get limiteBanquetes => 'Máximo de banquetes por día';

  @override
  String get limiteBanquetesAyuda =>
      'Eventos que tu cocina y tu personal pueden atender el mismo día.';

  @override
  String get limiteServicios => 'Máximo de pedidos o servicios por día';

  @override
  String get limiteServiciosAyuda =>
      'Trabajos que puedes atender el mismo día.';

  @override
  String get seguridadGuardada => 'Preferencia de seguridad guardada.';

  @override
  String get seguridadSinSesion =>
      'Inicia sesión para configurar la seguridad.';

  @override
  String get seguridadTitulo => 'Bloqueo con huella o PIN';

  @override
  String get seguridadAyuda =>
      'Usa la huella, el rostro o el PIN/patrón que ya tiene tu teléfono. EventaFlex no guarda ni ve tu huella ni tu PIN.';

  @override
  String get seguridadNoDisponible =>
      'Este teléfono no tiene huella ni PIN configurado. Actívalo en los ajustes del teléfono para usar el bloqueo.';

  @override
  String get seguridadBloquearApp => 'Bloquear al abrir la app';

  @override
  String get seguridadBloquearAppAyuda =>
      'Pide tu huella o PIN al entrar y tras 2 minutos fuera de la app.';

  @override
  String get seguridadFinanzas => 'Proteger Finanzas';

  @override
  String get seguridadFinanzasAyuda =>
      'Oculta ganancias y la Caja del mes hasta confirmar tu identidad.';

  @override
  String get seguridadNota =>
      'Si el sensor falla, puedes cerrar sesión desde el candado y volver a entrar con tu contraseña. Esta preferencia es solo de este teléfono.';

  @override
  String get candadoTitulo => 'EventaFlex está bloqueada';

  @override
  String get candadoAyuda =>
      'Usa tu huella o el PIN de tu teléfono para entrar.';

  @override
  String get candadoDesbloquear => 'Desbloquear';

  @override
  String get candadoSalir => 'Cerrar sesión y entrar con contraseña';

  @override
  String get candadoFinanzas => 'Finanzas protegidas';

  @override
  String get candadoFinanzasAyuda =>
      'Ganancias y Caja del mes están ocultas. Desbloquéalas con tu huella o PIN.';

  @override
  String get candadoVerFinanzas => 'Ver finanzas';

  @override
  String get acercaLema =>
      'Cotiza, agenda y cobra tus eventos en un solo lugar.';

  @override
  String get acercaVersion => 'Versión';

  @override
  String get acercaAutoria => 'Autoría';

  @override
  String get acercaAnio => 'Año';

  @override
  String acercaDerechos(String anio) {
    return '© $anio EventaFlex. Todos los derechos reservados.';
  }

  @override
  String get acercaLicencias =>
      'Montserrat se distribuye con licencia SIL Open Font License. Las librerías de código abierto conservan sus propias licencias.';

  @override
  String get acercaVerLicencias => 'Ver licencias de terceros';

  @override
  String get legalDocumentos => 'Documentos legales';

  @override
  String get legalTerminos => 'Términos y Condiciones';

  @override
  String get legalPrivacidad => 'Política de Privacidad';

  @override
  String get legalSoloEspanol => '';

  @override
  String legalDerechos(String correo) {
    return 'Para ejercer tus derechos (LOPDP) escribe a $correo.';
  }

  @override
  String get legalCerrar => 'Cerrar';

  @override
  String get eliminarTitulo => 'Eliminar cuenta';

  @override
  String get eliminarSoloTelefono =>
      'Para eliminar tu cuenta y todos tus datos, usa la app EventaFlex de tu teléfono: ahí te pediremos confirmar dos veces y tu contraseña.';

  @override
  String get eliminarAyuda =>
      'Borra tu negocio y todos tus datos de forma permanente. Te pediremos confirmar dos veces y tu contraseña.';

  @override
  String get eliminarBoton => 'Eliminar mi cuenta y datos';

  @override
  String get eliminarEnCurso =>
      'Eliminando tus datos. No cierres la app hasta que termine.';

  @override
  String get eliminarPregunta => '¿Eliminar tu cuenta y datos?';

  @override
  String get eliminarDetalle =>
      'Se borrarán para siempre tu negocio, catálogo, clientes, eventos, pagos anotados, gastos, solicitudes de soporte, imágenes y tu usuario. No se puede deshacer.';

  @override
  String get botonCancelar => 'Cancelar';

  @override
  String get botonContinuar => 'Continuar';

  @override
  String get eliminarHecho => 'Tu cuenta y todos tus datos se eliminaron.';

  @override
  String get eliminarPorCorreo => 'Solicitud por correo';

  @override
  String eliminarPorCorreoDetalle(String correo) {
    return 'El borrado automático desde la app todavía no está habilitado. Para eliminar tu cuenta y todos tus datos, escribe desde el correo de tu cuenta a $correo con el asunto \"Eliminar mi cuenta\". Tus datos no se han borrado todavía.';
  }

  @override
  String get eliminarConfirmacion => 'Confirmación final';

  @override
  String eliminarEscribePalabra(String palabra) {
    return 'Escribe $palabra y tu contraseña para confirmar.';
  }

  @override
  String get eliminarPalabra => 'Palabra de confirmación';

  @override
  String get contrasena => 'Contraseña';

  @override
  String get eliminarDefinitivo => 'Eliminar definitivamente';

  @override
  String soporteEnviada(String referencia) {
    return 'Solicitud $referencia enviada. Te responderemos aquí y por tus datos de contacto.';
  }

  @override
  String soportePendiente(String referencia) {
    return 'Solicitud $referencia guardada. Se enviará al volver la conexión.';
  }

  @override
  String soporteNoEnviada(String error) {
    return 'No se pudo enviar la solicitud. $error';
  }

  @override
  String get soporteNueva => 'Nueva solicitud';

  @override
  String get soporteTipo => 'Tipo de problema';

  @override
  String get soporteQueFalla => '¿Qué está fallando?';

  @override
  String get soporteEmergencia => 'Nivel de emergencia';

  @override
  String get soporteQuePaso => '¿Qué pasó?';

  @override
  String get soporteQuePasoAyuda =>
      'Qué estabas haciendo, qué viste y desde cuándo.';

  @override
  String get soporteTelefono => 'Teléfono o WhatsApp de contacto (opcional)';

  @override
  String soporteRespuestaCorreo(String correo) {
    return 'Te responderemos aquí o al correo $correo.';
  }

  @override
  String get soporteEnviar => 'Enviar solicitud';

  @override
  String get soporteTusSolicitudes => 'Tus solicitudes';

  @override
  String get soporteSinSolicitudes => 'Aún no has enviado solicitudes.';

  @override
  String get soporteEnviando => 'Enviando…';

  @override
  String soporteRespuesta(String respuesta) {
    return 'Respuesta: $respuesta';
  }

  @override
  String soporteTicket(String estado, String fecha, String referencia) {
    return '$estado · $fecha · Ref. $referencia';
  }

  @override
  String get ticketAbierta => 'Abierta';

  @override
  String get ticketRespondida => 'Respondida';

  @override
  String get ticketCerrada => 'Cerrada';

  @override
  String get soporteCategoriaTecnico => 'Problema técnico';

  @override
  String get soporteCategoriaCobro => 'Cobros o pagos';

  @override
  String get soporteCategoriaAcceso => 'Acceso a la cuenta';

  @override
  String get soporteCategoriaConsulta => 'Consulta general';

  @override
  String get soportePrioridadCritica => 'Crítica';

  @override
  String get soportePrioridadMedia => 'Media';

  @override
  String get soportePrioridadBaja => 'Baja';

  @override
  String get soportePrioridadCriticaAyuda =>
      'No puedo trabajar o tengo un evento hoy.';

  @override
  String get soportePrioridadMediaAyuda =>
      'Algo falla, pero puedo seguir trabajando.';

  @override
  String get soportePrioridadBajaAyuda => 'Duda o sugerencia, sin apuro.';

  @override
  String soporteMensajeCorto(String minimo) {
    return 'Cuéntanos qué pasó (al menos $minimo caracteres).';
  }

  @override
  String get soporteTelefonoVacio =>
      'Escribe un teléfono o WhatsApp para contactarte.';

  @override
  String get soporteTelefonoInvalido =>
      'Revisa el número: usa solo dígitos, espacios, + o guiones.';

  @override
  String get notifRecordatorio => 'Recordatorio de EventaFlex';

  @override
  String notifEventoDe(String cliente) {
    return 'Evento de $cliente';
  }

  @override
  String notifVispera(String cliente) {
    return 'Mañana: evento de $cliente';
  }

  @override
  String get notifVisperaDetalle => 'Revisa la ficha logística en la Agenda.';

  @override
  String notifSaldo(String cliente) {
    return 'Saldo pendiente de $cliente';
  }

  @override
  String notifSaldoDetalle(String monto, String fecha) {
    return 'Cobra $monto antes del evento del $fecha.';
  }

  @override
  String get subtipoSincronizacion => 'Mis datos no se sincronizan';

  @override
  String get subtipoAlmacenamiento => 'Problema de almacenamiento o memoria';

  @override
  String get subtipoRed => 'Falla la conexión o la red';

  @override
  String get subtipoOtro => 'Otro problema técnico';

  @override
  String get estadoBorrador => 'Borrador';

  @override
  String get estadoEnviada => 'Enviada';

  @override
  String get estadoReservaParcial => 'Reserva parcial';

  @override
  String get estadoConfirmada => 'Confirmada';

  @override
  String get estadoFinalizada => 'Finalizada';

  @override
  String get estadoCancelada => 'Cancelada';

  @override
  String get filtroTodos => 'Todos';

  @override
  String get nivelDisponible => 'Disponible';

  @override
  String get nivelCasiLleno => 'Casi lleno';

  @override
  String get nivelLleno => 'Lleno';

  @override
  String get nivelConflicto => 'Conflicto';

  @override
  String nivelPorcentaje(String nivel, String porcentaje) {
    return '$nivel · $porcentaje %';
  }

  @override
  String produccionDia(String pedidos, String limite) {
    return 'Producción $pedidos/$limite';
  }

  @override
  String produccionDiaLlena(String pedidos, String limite) {
    return 'Producción $pedidos/$limite · Lleno';
  }

  @override
  String get diaSinEventos => 'sin eventos';

  @override
  String diaAlquilerEnCurso(String nivel) {
    return '$nivel, alquiler en curso';
  }

  @override
  String diaUnEvento(String nivel) {
    return '$nivel, 1 evento';
  }

  @override
  String diaEventos(String nivel, String cantidad) {
    return '$nivel, $cantidad eventos';
  }

  @override
  String get etiquetaXv => 'XV Años';

  @override
  String get etiquetaBoda => 'Boda';

  @override
  String get etiquetaBabyShower => 'Baby shower';

  @override
  String get etiquetaRevelacion => 'Revelación';

  @override
  String get etiquetaCumple => 'Cumple';

  @override
  String get etiquetaBautizo => 'Bautizo';

  @override
  String get etiquetaComunion => 'Comunión';

  @override
  String get etiquetaConfirmacion => 'Confirmación';

  @override
  String get etiquetaGraduacion => 'Graduación';

  @override
  String get etiquetaAniversario => 'Aniversario';

  @override
  String get etiquetaDespedida => 'Despedida';

  @override
  String get etiquetaCorporativo => 'Corporativo';

  @override
  String get etiquetaNavidad => 'Navidad';

  @override
  String get etiquetaPastel => 'Pastel';

  @override
  String get etiquetaBocaditos => 'Bocaditos';

  @override
  String get etiquetaCatering => 'Catering';

  @override
  String get etiquetaFiesta => 'Fiesta';

  @override
  String get etiquetaEvento => 'Evento';

  @override
  String get mesAnterior => 'Mes anterior';

  @override
  String get mesSiguiente => 'Mes siguiente';

  @override
  String get semanaAnterior => 'Semana anterior';

  @override
  String get semanaSiguiente => 'Semana siguiente';

  @override
  String get formatoMes => 'Mes';

  @override
  String get formatoSemana => 'Semana';

  @override
  String mesAnio(String mes, String anio) {
    return '$mes $anio';
  }

  @override
  String get fechaPasada => 'Fecha pasada';

  @override
  String get agendarEsteDia => 'Agendar en este día';

  @override
  String get agendarOtroEsteDia => 'Agendar otro evento en este día';

  @override
  String get alquileresEnCurso => 'Alquileres en curso';

  @override
  String desdeFecha(String fecha) {
    return 'Desde $fecha';
  }

  @override
  String get avisoConflictoDia =>
      'Este día supera tu capacidad. Revisa las reservas y cancela o cambia de fecha alguna para resolverlo.';

  @override
  String get vacioFiltro => 'Ningún evento de este día tiene ese estado.';

  @override
  String get vacioPasado => 'No hubo eventos este día.';

  @override
  String get vacioLibre =>
      'Día libre. Agenda un evento para empezar a cotizar.';

  @override
  String get unEvento => '1 evento';

  @override
  String variosEventos(String cantidad) {
    return '$cantidad eventos';
  }

  @override
  String get unArticulo => '1 artículo';

  @override
  String variosArticulos(String cantidad) {
    return '$cantidad artículos';
  }

  @override
  String horaValor(String hora) {
    return 'Hora: $hora';
  }

  @override
  String get articulosReservados => 'Artículos reservados';

  @override
  String totalValor(String monto) {
    return 'Total $monto';
  }

  @override
  String saldoValor(String monto) {
    return 'Saldo $monto';
  }

  @override
  String pagadoValor(String monto) {
    return 'Pagado $monto';
  }

  @override
  String get pagadoCompleto => 'Pagado completo';

  @override
  String cobradoPorcentaje(String porcentaje) {
    return 'Cobrado $porcentaje %';
  }

  @override
  String get verFichaCompleta => 'Ver ficha completa';

  @override
  String get accionCobrar => 'Cobrar';

  @override
  String get accionRuta => 'Ruta';

  @override
  String get hojaRuta => 'Hoja de ruta';

  @override
  String duracionDia(String cantidad) {
    return '$cantidad día';
  }

  @override
  String duracionDias(String cantidad) {
    return '$cantidad días';
  }

  @override
  String duracionHora(String cantidad) {
    return '$cantidad hora';
  }

  @override
  String duracionHoras(String cantidad) {
    return '$cantidad horas';
  }

  @override
  String get cancelarEventoPregunta => '¿Cancelar este evento?';

  @override
  String get cancelarEventoDetalle =>
      'Se libera la fecha y el stock. Los pagos quedan como historial.';

  @override
  String get botonVolver => 'Volver';

  @override
  String get cancelarEvento => 'Cancelar evento';

  @override
  String direccionValor(String direccion) {
    return 'Dirección: $direccion';
  }

  @override
  String ubicacionGpsValor(String coordenadas) {
    return 'Ubicación GPS: $coordenadas';
  }

  @override
  String totalDosPuntos(String monto) {
    return 'Total: $monto';
  }

  @override
  String pagadoYSaldo(String pagado, String saldo) {
    return 'Pagado: $pagado · Saldo: $saldo';
  }

  @override
  String get envioGratis => 'Envío gratis / Cortesía';

  @override
  String incluyeTransporte(String concepto, String monto) {
    return 'Incluye transporte: $concepto — $monto';
  }

  @override
  String get pagoNotaSaldo => 'Saldo';

  @override
  String get pagoNotaAbono => 'Abono';

  @override
  String get metodoEfectivo => 'Efectivo';

  @override
  String get metodoTransferencia => 'Transferencia';

  @override
  String get metodoSinEspecificar => 'Sin especificar';

  @override
  String get comoLlegar => 'Cómo llegar';

  @override
  String get hojaRutaChecklist => 'Hoja de ruta y checklist';

  @override
  String get verProformaPdf => 'Ver proforma PDF';

  @override
  String get compartirProformaPdf => 'Compartir proforma PDF';

  @override
  String get marcarEnviada => 'Marcar como enviada';

  @override
  String get registrarAbono => 'Registrar abono';

  @override
  String registrarSaldoConfirmar(String monto) {
    return 'Registrar saldo y confirmar ($monto)';
  }

  @override
  String get marcarFinalizado => 'Marcar como finalizado';

  @override
  String get editarCotizacion => 'Editar cotización';

  @override
  String get agregarRecordatorio => 'Agregar recordatorio';

  @override
  String get sinWhatsappCliente =>
      'Este cliente no tiene WhatsApp registrado. Agrégalo en Clientes.';

  @override
  String get noAbreWhatsapp => 'No se pudo abrir WhatsApp en este teléfono.';

  @override
  String get sinSaldoPendiente => 'Este evento no tiene saldo pendiente.';

  @override
  String cobrarA(String cliente, String monto) {
    return 'Cobrar a $cliente · Saldo $monto';
  }

  @override
  String registrarSaldoCompleto(String monto) {
    return 'Registrar saldo completo ($monto)';
  }

  @override
  String get pasaAConfirmado => 'El evento pasa a Confirmado.';

  @override
  String get registrarUnAbono => 'Registrar un abono';

  @override
  String get whatsappMensajeListo =>
      'Abre el chat con un mensaje listo para revisar y enviar.';

  @override
  String get montoEtiqueta => 'Monto';

  @override
  String saldoPendienteValor(String monto) {
    return 'Saldo pendiente: $monto';
  }

  @override
  String get montoMayorCero => 'Escribe un monto mayor que 0.';

  @override
  String get botonRegistrar => 'Registrar';

  @override
  String get cierreSinSesion =>
      'Inicia sesión para guardar el cierre en este teléfono.';

  @override
  String cierreHecho(String estado, String cliente) {
    return '$estado: $cliente.';
  }

  @override
  String cierreReabierto(String cliente) {
    return 'Se reabrió el evento de $cliente.';
  }

  @override
  String get noGuardaTelefono => 'No se pudo guardar en el teléfono.';

  @override
  String get gpsAjustes => 'Ajustes';

  @override
  String get gpsBuscando => 'Buscando ubicación…';

  @override
  String get gpsUsar => 'Usar mi ubicación actual (GPS)';

  @override
  String get gpsAyuda =>
      'Opcional. Úsalo estando en el lugar de entrega; no se rastrea tu ubicación.';

  @override
  String gpsValor(String coordenadas) {
    return 'GPS: $coordenadas';
  }

  @override
  String get gpsActualizar => 'Volver a tomar la ubicación';

  @override
  String get gpsQuitar => 'Quitar coordenadas';

  @override
  String get gpsApagado =>
      'La ubicación del teléfono está apagada. Actívala e inténtalo de nuevo.';

  @override
  String get gpsSinPermiso =>
      'Sin permiso de ubicación. Puedes escribir la dirección a mano.';

  @override
  String get gpsBloqueado =>
      'El permiso de ubicación está bloqueado. Actívalo en los ajustes de la app.';

  @override
  String get gpsSinSenal =>
      'No se pudo obtener la ubicación. Sal a un lugar abierto o escribe la dirección.';

  @override
  String get rutaSinDestino =>
      'Agrega una dirección o la ubicación GPS para trazar la ruta.';

  @override
  String get rutaAlGps => 'Ruta al punto GPS guardado.';

  @override
  String rutaBuscando(String busqueda) {
    return 'Ruta buscando: $busqueda';
  }

  @override
  String abrirEn(String app) {
    return 'Abrir en $app';
  }

  @override
  String noAbreMapa(String app) {
    return 'No se pudo abrir $app. Revisa que tengas un navegador o la app instalada.';
  }

  @override
  String get noGuardaTelefonoHoja =>
      'No se pudo guardar en el teléfono. Los cambios se perderán al salir.';

  @override
  String maximoTareas(String maximo) {
    return 'Máximo $maximo tareas.';
  }

  @override
  String get tareaEscribe => 'Escribe la tarea.';

  @override
  String get horaFormato => 'Usa el formato 24 h, por ejemplo 15:30.';

  @override
  String get editarTarea => 'Editar tarea';

  @override
  String get botonGuardar => 'Guardar';

  @override
  String get horaLlegada => 'Hora de llegada';

  @override
  String get horaEscribir => 'Escribir';

  @override
  String get horaListo => 'Listo';

  @override
  String get indicacionesAyudante => 'Indicaciones para el ayudante';

  @override
  String get indicacionesAyuda =>
      'Solo datos operativos: sin precios, pagos ni ganancias.';

  @override
  String get compartirWhatsappOtra => 'Compartir por WhatsApp u otra app';

  @override
  String get indicacionesAsunto => 'Indicaciones del evento';

  @override
  String get noAbreCompartir => 'No se pudo abrir el menú de compartir.';

  @override
  String get sinSesionChecklist => 'Sin sesión: el checklist no se guardará.';

  @override
  String get horaLlegadaOpcional => 'Hora de llegada (opcional)';

  @override
  String get elegirEnReloj => 'Elegir en el reloj';

  @override
  String get checklistOperativo => 'Checklist operativo';

  @override
  String get sinTareasAyuda =>
      'Aún no hay tareas. Empieza con las sugeridas según los artículos del evento o escribe las tuyas.';

  @override
  String get usarTareasSugeridas => 'Usar tareas sugeridas';

  @override
  String get quitarTarea => 'Quitar tarea';

  @override
  String get nuevaTarea => 'Nueva tarea';

  @override
  String get agregarTarea => 'Agregar tarea';

  @override
  String get enviarIndicaciones => 'Enviar indicaciones al ayudante';

  @override
  String get sinTareas => 'Sin tareas todavía';

  @override
  String tareasListas(String hechas, String total, String porcentaje) {
    return '$hechas de $total listas ($porcentaje %)';
  }

  @override
  String get nuevaCotizacion => 'Nueva cotización';

  @override
  String get fechaEvento => 'Fecha del evento';

  @override
  String get horaServicio => 'Hora de servicio';

  @override
  String get horaServicioSinDefinir => 'Sin definir: toca para elegirla';

  @override
  String get quitarHoraServicio => 'Quitar la hora de servicio';

  @override
  String get sueleIrConEsto => 'Suele ir con esto';

  @override
  String ventaPromedioArriba(String monto) {
    return 'Tu venta promedio es $monto: esta cotización va por encima.';
  }

  @override
  String ventaPromedioAbajo(String monto) {
    return 'Tu venta promedio es $monto. Un complemento puede acercarla.';
  }

  @override
  String get maquetaUnaUnidad =>
      'Se añadió 1 unidad desde la maqueta. Revisa el resumen.';

  @override
  String maquetaUnidades(String cantidad) {
    return 'Se añadieron $cantidad unidades desde la maqueta. Revisa el resumen.';
  }

  @override
  String get piezasPrecioPropio => 'Piezas con precio propio';

  @override
  String precioCadaUno(String monto) {
    return '$monto c/u';
  }

  @override
  String precioCadaUnoTope(String monto, String tope) {
    return '$monto c/u · tope $tope';
  }

  @override
  String get agotadoEtiqueta => 'Agotado';

  @override
  String get unaUnidadMenos => 'Una unidad menos';

  @override
  String get unaUnidadMas => 'Una unidad más';

  @override
  String get agotadoTope => 'Agotado: llegaste al tope';

  @override
  String get quitarDeCotizacion => 'Quitar de la cotización';

  @override
  String get eligeCliente => 'Elige el cliente.';

  @override
  String get eligeFechaEvento => 'Elige la fecha del evento.';

  @override
  String get agregaArticulo => 'Agrega al menos un artículo.';

  @override
  String get revisaDescuento => 'Revisa el descuento (ej.: 10,50).';

  @override
  String totalCambiaEstado(String estado, String monto) {
    return 'Con ese total el pedido pasaría a $estado. Ya está pagado $monto: ajusta los artículos o el envío.';
  }

  @override
  String get cotizacionActualizada => 'Cotización actualizada.';

  @override
  String get cotizacionGuardadaBorrador => 'Cotización guardada como Borrador.';

  @override
  String get transporteEnvio => 'Transporte / Envío';

  @override
  String get sinEnvio => 'Sin envío';

  @override
  String get envioGratisCorto => 'Gratis';

  @override
  String get zonaConcepto => 'Zona o concepto';

  @override
  String get envioMontoInvalido => 'Escribe el monto del envío (mayor que 0).';

  @override
  String get envioMontoAlto => 'El monto del envío es demasiado alto.';

  @override
  String get envioSinConcepto => 'Escribe el concepto o la zona del envío.';

  @override
  String envioConceptoLargo(String maximo) {
    return 'El concepto admite hasta $maximo caracteres.';
  }

  @override
  String get seccionCliente => '1. Cliente';

  @override
  String get elegirCrearCliente => 'Elegir o crear cliente';

  @override
  String cotizacionPara(String cliente) {
    return 'Cotización para: $cliente';
  }

  @override
  String get quitarCliente => 'Quitar cliente';

  @override
  String get seccionFechaLugar => '2. Fecha y lugar';

  @override
  String get elegirFechaEvento => 'Elegir fecha del evento';

  @override
  String get direccionEvento => 'Dirección del evento';

  @override
  String get seccionArticulos => '3. Artículos del catálogo';

  @override
  String get maquetaVisual => 'Maqueta visual';

  @override
  String get seccionResumen => '4. Resumen';

  @override
  String get descuentoGeneral => 'Descuento general (opcional)';

  @override
  String get subtotalProductos => 'Subtotal productos';

  @override
  String get descuentoEtiqueta => 'Descuento';

  @override
  String get totalEtiqueta => 'Total';

  @override
  String get notasOpcional => 'Notas (opcional)';

  @override
  String get guardarCambios => 'Guardar cambios';

  @override
  String get guardarCotizacion => 'Guardar cotización';

  @override
  String cotizacionGuardadaEstado(String estado) {
    return 'Cotización guardada · $estado';
  }

  @override
  String get enviarWhatsapp => 'Enviar por WhatsApp';

  @override
  String get verPdf => 'Ver PDF';

  @override
  String get compartirPdf => 'Compartir PDF';

  @override
  String limiteProduccionAlcanzado(String pedidos, String limite) {
    return 'Límite de producción alcanzado: ya hay $pedidos de $limite pedidos ese día.';
  }

  @override
  String stockInsuficiente(String articulo, String cantidad) {
    return 'Stock insuficiente de \"$articulo\": quedan $cantidad disponibles ese día.';
  }

  @override
  String get capacidadSuperada => 'Capacidad superada';

  @override
  String pagoNoRegistradoCapacidad(String alerta) {
    return '$alerta\n\nNo se registró el pago para no sobrevender la fecha.';
  }

  @override
  String get sinClausulasGarantia =>
      'Aún no configuraste cláusulas de garantía: la página 2 saldrá sin ellas.';

  @override
  String get pdfNoGenerado => 'No se pudo generar el PDF. Inténtalo de nuevo.';

  @override
  String estadoNuevo(String estado) {
    return 'Estado: $estado.';
  }

  @override
  String pagoRegistradoEstado(String estado) {
    return 'Pago registrado. Estado: $estado.';
  }

  @override
  String registrarPagoDe(String monto) {
    return 'Registrar pago de $monto';
  }

  @override
  String get comoPagoCliente => '¿Cómo te pagó el cliente?';

  @override
  String comboInactivo(String combo) {
    return 'Los artículos de \"$combo\" ya no están activos en tu catálogo.';
  }

  @override
  String comboAgregado(String combo) {
    return 'Se agregó \"$combo\".';
  }

  @override
  String comboAgregadoOmitidos(String combo, String cantidad) {
    return 'Se agregó \"$combo\". $cantidad artículo(s) ya no están activos y se omitieron.';
  }

  @override
  String comboGuardado(String combo) {
    return 'Combo \"$combo\" guardado en este teléfono.';
  }

  @override
  String comboEliminarPregunta(String combo) {
    return '¿Eliminar \"$combo\"?';
  }

  @override
  String get comboEliminarDetalle =>
      'Solo se borra el combo. Tus cotizaciones y tu catálogo no cambian.';

  @override
  String get botonEliminar => 'Eliminar';

  @override
  String get comboEliminado => 'Combo eliminado.';

  @override
  String get articuloRetirado => 'artículo retirado';

  @override
  String get comboMantenPresionado => 'Mantén presionado para eliminarlo.';

  @override
  String get guardarSeleccionCombo => 'Guardar selección como combo';

  @override
  String get nuevoCombo => 'Nuevo combo';

  @override
  String get comboEligePrimero =>
      'Elige primero los artículos del combo y luego guárdalo.';

  @override
  String get guardarComoCombo => 'Guardar como combo';

  @override
  String get nombreCombo => 'Nombre del combo';

  @override
  String get nombreComboEjemplo => 'Ej. Combo Básico';

  @override
  String get nombreComboAyuda => 'Guarda los artículos y cantidades elegidos.';

  @override
  String get sinArticulosCategoria =>
      'No hay artículos activos en esta categoría. Agrégalos en Catálogo.';

  @override
  String restarValor(String que) {
    return 'Restar $que';
  }

  @override
  String sumarValor(String que) {
    return 'Sumar $que';
  }

  @override
  String get contadorCantidad => 'cantidad';

  @override
  String get contadorDias => 'días';

  @override
  String get contadorHoras => 'horas';

  @override
  String get diasEtiqueta => 'Días';

  @override
  String get horasEtiqueta => 'Horas';

  @override
  String agregarArticulo(String articulo) {
    return 'Agregar $articulo';
  }

  @override
  String verArticulo(String articulo) {
    return 'Ver $articulo';
  }

  @override
  String subtotalValor(String monto) {
    return 'Subtotal: $monto';
  }

  @override
  String subtotalVolumen(String monto, String porcentaje) {
    return 'Subtotal: $monto (−$porcentaje % por volumen)';
  }

  @override
  String get sinStockDia => 'Sin stock ese día';

  @override
  String ultimasDia(String cantidad) {
    return 'Últimas $cantidad ese día';
  }

  @override
  String libresDia(String cantidad) {
    return '$cantidad libres ese día';
  }

  @override
  String get sufijoDia => ' / día';

  @override
  String get sufijoHora => ' / hora';

  @override
  String get sufijoPaquete => ' / paquete';

  @override
  String get sufijoUnidad => ' c/u';

  @override
  String get modalidadPorEvento => 'Por evento';

  @override
  String get modalidadPorDiaNoche => 'Por día / noche';

  @override
  String get modalidadPorUnidadPorcion => 'Por unidad / porción';

  @override
  String get modalidadPorPersona => 'Por persona / platillo';

  @override
  String get modalidadPaqueteTematico => 'Paquete temático';

  @override
  String get modalidadPorEventoUnidad => 'Por evento / unidad';

  @override
  String get modalidadPorJornada => 'Por jornada / noche';

  @override
  String get modalidadPaqueteOtro => 'Paquete (comida, piscina…)';

  @override
  String get modalidadPorUnidad => 'Por unidad';

  @override
  String get modalidadPorDia => 'Por día';

  @override
  String get modalidadPorHoras => 'Por horas';

  @override
  String get modalidadPorPaquete => 'Por paquete';

  @override
  String get eligeElCliente => 'Elige el cliente';

  @override
  String get buscarNombreTelefono => 'Buscar por nombre o teléfono';

  @override
  String get crearClienteNuevo => 'Crear cliente nuevo';

  @override
  String get sinClientesCoinciden => 'No hay clientes que coincidan.';

  @override
  String get categoriaNormal => 'Normal';

  @override
  String get categoriaRecurrente => 'Recurrente';

  @override
  String get categoriaVip => 'VIP';

  @override
  String get filtroVip => 'VIP';

  @override
  String get filtroRecurrentes => 'Recurrentes';

  @override
  String get filtroNormales => 'Normales';

  @override
  String get eliminarClientePregunta => '¿Eliminar cliente?';

  @override
  String eliminarClienteDetalle(String cliente) {
    return 'Se eliminarán los datos de \"$cliente\".';
  }

  @override
  String get eliminadoDispositivo =>
      'Eliminado en el dispositivo. Se sincronizará al volver la conexión.';

  @override
  String get guardadoDispositivo =>
      'Guardado en el dispositivo. Se sincronizará al volver la conexión.';

  @override
  String get clienteEliminado => 'Cliente eliminado.';

  @override
  String get noAbreWhatsappCorto => 'No se pudo abrir WhatsApp.';

  @override
  String get noAbreTelefono => 'No se pudo abrir el teléfono.';

  @override
  String get limpiarBusqueda => 'Limpiar búsqueda';

  @override
  String get sinClientes =>
      'Aún no tienes clientes. Toca \"Nuevo\" para registrar el primero.';

  @override
  String get sinClientesFiltro =>
      'Ningún cliente coincide con la búsqueda o el filtro.';

  @override
  String get accionCotizar => 'Cotizar';

  @override
  String whatsappA(String cliente) {
    return 'WhatsApp a $cliente';
  }

  @override
  String llamarA(String cliente) {
    return 'Llamar a $cliente';
  }

  @override
  String editarA(String cliente) {
    return 'Editar $cliente';
  }

  @override
  String eliminarA(String cliente) {
    return 'Eliminar $cliente';
  }

  @override
  String get clienteActualizado => 'Cliente actualizado.';

  @override
  String get clienteCreado => 'Cliente creado.';

  @override
  String get editarCliente => 'Editar cliente';

  @override
  String get nuevoCliente => 'Nuevo cliente';

  @override
  String get nombreCompleto => 'Nombre completo';

  @override
  String get telefonoWhatsapp => 'Teléfono / WhatsApp';

  @override
  String get telefonoAyuda => 'Ej.: 0991234567 (se guarda como +593991234567)';

  @override
  String get correoOpcional => 'Correo (opcional)';

  @override
  String get identificacionOpcional => 'Cédula o RUC (opcional)';

  @override
  String get direccionReferenciaOpcional => 'Dirección o referencia (opcional)';

  @override
  String get clienteVip => 'Cliente VIP';

  @override
  String get vipManual => 'Marcado a mano: siempre será VIP.';

  @override
  String vipAutomatico(String umbral, String total) {
    return 'Automático: será VIP con $umbral eventos confirmados o finalizados (lleva $total).';
  }

  @override
  String get avisoDatosCliente =>
      'Registra solo los datos que tu cliente te autorizó a guardar.';

  @override
  String get clienteSinNombre => 'Escribe el nombre del cliente.';

  @override
  String get telefonoInvalido =>
      'Escribe un número válido, por ejemplo 0991234567.';

  @override
  String get revisaCorreo => 'Revisa el correo.';

  @override
  String get identificacionInvalida =>
      'La cédula tiene 10 dígitos y el RUC 13.';

  @override
  String topeMes(String monto) {
    return 'Tope del mes: $monto.';
  }

  @override
  String get topeSoloSesion =>
      'No se pudo guardar en el teléfono. Se usará solo en esta sesión.';

  @override
  String cajaDe(String mes) {
    return 'Caja de $mes';
  }

  @override
  String get ajustar => 'Ajustar';

  @override
  String noLeeGastos(String error) {
    return 'No pudimos leer los gastos: $error';
  }

  @override
  String get cobradoEsteMes => 'Cobrado este mes';

  @override
  String gastadoSinTope(String monto) {
    return 'Gastado $monto · sin tope';
  }

  @override
  String disponibleValor(String monto) {
    return 'Disponible $monto';
  }

  @override
  String excedidoValor(String monto) {
    return 'Excedido $monto';
  }

  @override
  String get verDetalle => 'Ver detalle';

  @override
  String llevasGastos(String monto) {
    return 'Llevas $monto en gastos. Fija un tope y te avisamos antes de pasarte.';
  }

  @override
  String get fijarTopeMes => 'Fijar tope del mes';

  @override
  String gastadoPorcentajeTope(String porcentaje) {
    return 'Gastado $porcentaje % del tope';
  }

  @override
  String gastadoPorcentaje(String porcentaje) {
    return 'Gastado · $porcentaje %';
  }

  @override
  String get disponibleEtiqueta => 'Disponible';

  @override
  String get excedidoEtiqueta => 'Excedido';

  @override
  String get topeEtiqueta => 'Tope';

  @override
  String topePasado(String monto) {
    return 'Te pasaste del tope por $monto.';
  }

  @override
  String topeCasi(String porcentaje, String monto) {
    return 'Ya usaste el $porcentaje % del tope. Quedan $monto.';
  }

  @override
  String get porCategoria => 'Por categoría';

  @override
  String get sinGastosMes => 'Aún no hay gastos registrados este mes.';

  @override
  String get cajaReposicion => 'Reposición de mobiliario';

  @override
  String get cajaPasajes => 'Pasajes y fletes';

  @override
  String get cajaAyudantes => 'Pago de ayudantes';

  @override
  String get cajaInsumos => 'Insumos';

  @override
  String get cajaOtros => 'Otros';

  @override
  String get topeGastosMes => 'Tope de gastos del mes';

  @override
  String get montoMaximo => 'Monto máximo';

  @override
  String get soloEsteTelefono => 'Se guarda solo en este teléfono.';

  @override
  String get topeMayorCero => 'Escribe un tope mayor que 0.';

  @override
  String get topeAlto => 'El tope es demasiado alto.';

  @override
  String get pagoAyudanteRegistrado => 'Pago a ayudante registrado.';

  @override
  String get gastoRegistrado => 'Gasto registrado.';

  @override
  String gastoNoGuardado(String error) {
    return 'No se pudo guardar el gasto. $error';
  }

  @override
  String noSeEliminoError(String error) {
    return 'No se pudo eliminar. $error';
  }

  @override
  String get gastosEvento => 'Gastos del evento';

  @override
  String get totalCobrado => 'Total cobrado';

  @override
  String get gastosOperativos => 'Gastos operativos';

  @override
  String get ayudantesEtiqueta => 'Ayudantes';

  @override
  String get totalGastos => 'Total gastos';

  @override
  String get registrarGasto => 'Registrar gasto';

  @override
  String get pagoAyudante => 'Pago a ayudante';

  @override
  String get sinGastosEvento => 'Este evento no tiene gastos registrados.';

  @override
  String get gastosCerrados =>
      'Los gastos de un evento cerrado ya no se modifican.';

  @override
  String get sinCobrosNiGastos => 'Aún sin cobros ni gastos';

  @override
  String get perdidaSinCobros => 'Pérdida: aún sin cobros';

  @override
  String perdidaMargen(String margen) {
    return 'Pérdida · margen $margen %';
  }

  @override
  String margenEtiqueta(String margen) {
    return 'Margen $margen %';
  }

  @override
  String gastosSinRegistrar(String detalle) {
    return 'Gastos sin registrar; $detalle';
  }

  @override
  String gastosRegistrados(String detalle) {
    return 'Gastos registrados; $detalle';
  }

  @override
  String get nuevoGasto => 'Nuevo gasto';

  @override
  String get ayudaPagoAyudante =>
      'Personal de apoyo para este evento. Se resta de la ganancia.';

  @override
  String get ayudaGasto =>
      'Elige la categoría y escribe el detalle. Se resta de la ganancia del evento.';

  @override
  String get nombreAyudante => 'Nombre del ayudante';

  @override
  String get tareaConcepto => 'Tarea o concepto';

  @override
  String get conceptoEtiqueta => 'Concepto';

  @override
  String get tareaEjemplo => 'Mesero, montaje…';

  @override
  String get conceptoEjemplo => 'Harina y fondant, flete…';

  @override
  String get fechaGasto => 'Fecha del gasto';

  @override
  String get registrarPago => 'Registrar pago';

  @override
  String get gastoSinConcepto => 'Escribe el concepto del gasto.';

  @override
  String get ayudanteSinNombre => 'Escribe el nombre del ayudante.';

  @override
  String get montoAlto => 'El monto es demasiado alto.';

  @override
  String conceptoConCategoria(String libre) {
    return 'Con la categoría, el concepto admite $libre caracteres.';
  }

  @override
  String get gastoFlete => 'Flete / Transporte';

  @override
  String get gastoPersonalMontaje => 'Personal / Montaje';

  @override
  String get gastoDanos => 'Daños / Reposición';

  @override
  String get gastoLavanderia => 'Lavandería / Limpieza';

  @override
  String get gastoOtros => 'Otros';

  @override
  String get gastoHarina => 'Harina e ingredientes';

  @override
  String get gastoEmpaques => 'Empaques / Cajas';

  @override
  String get gastoGas => 'Gas / Servicios';

  @override
  String get gastoDelivery => 'Delivery / Pasaje';

  @override
  String get gastoAyudantes => 'Ayudantes';

  @override
  String get gastoInsumosAlimentos => 'Insumos / Alimentos';

  @override
  String get gastoBebidas => 'Bebidas / Hielo';

  @override
  String get gastoMenaje => 'Menaje / Desechables';

  @override
  String get gastoMeseros => 'Personal / Meseros';

  @override
  String get gastoTransporte => 'Transporte';

  @override
  String get gastoGlobos => 'Globos / Flores / Insumos';

  @override
  String get gastoPersonalDeMontaje => 'Personal de montaje';

  @override
  String get gastoReposicion => 'Reposición';

  @override
  String get gastoLimpieza => 'Limpieza / Mantenimiento';

  @override
  String get gastoServicios => 'Servicios / Piscina';

  @override
  String get gastoInsumosComida => 'Insumos / Comida';

  @override
  String get gastoSeguridad => 'Personal / Seguridad';

  @override
  String get gastoTipoInsumos => 'Insumos';

  @override
  String get gastoTipoDanos => 'Daños';

  @override
  String get gastoTipoOtro => 'Otro';

  @override
  String get gastoTipoAyudante => 'Ayudante';

  @override
  String get eliminarArticuloPregunta => '¿Eliminar artículo?';

  @override
  String eliminarArticuloDetalle(String articulo) {
    return 'Se eliminará \"$articulo\" de tu catálogo.';
  }

  @override
  String get articuloEliminado => 'Artículo eliminado.';

  @override
  String get pestanaProductos => 'Productos / Servicios';

  @override
  String get pestanaProductosCorta => 'Productos /\nServicios';

  @override
  String get pestanaPortafolio => 'Portafolio (Trabajos Realizados)';

  @override
  String get pestanaPortafolioCorta => 'Portafolio\n(Trabajos Realizados)';

  @override
  String get generarCatalogoPdf => 'Generar Catálogo PDF';

  @override
  String get crearFlyer => 'Crear Flyer Publicitario (1 Imagen)';

  @override
  String get tarjetasEstados => 'Tarjetas para Estados (1:1)';

  @override
  String get sinCategoriasCatalogo =>
      'Para crear artículos, primero define las categorías de tu negocio en tu perfil.';

  @override
  String get irAlPerfil => 'Ir al perfil';

  @override
  String get sinArticulos =>
      'Aún no tienes artículos. Toca \"Nuevo\" para crear el primero.';

  @override
  String sinArticulosEn(String categoria) {
    return 'No hay artículos en \"$categoria\".';
  }

  @override
  String get articuloActivado => 'Artículo activado.';

  @override
  String get articuloDesactivado => 'Artículo desactivado.';

  @override
  String get activo => 'Activo';

  @override
  String get inactivo => 'Inactivo';

  @override
  String get filtroTodas => 'Todas';

  @override
  String categoriaValor(String categoria) {
    return 'Categoría $categoria';
  }

  @override
  String get noAbreGaleria => 'No se pudo abrir la galería.';

  @override
  String comboMaxFotos(String maximo) {
    return 'Un combo lleva máximo $maximo fotos.';
  }

  @override
  String get fotoAgregadaUna =>
      'Foto agregada. Puedes sumar 1 más con \"Agregar otra foto\".';

  @override
  String fotoAgregadaVarias(String cantidad) {
    return 'Foto agregada. Puedes sumar $cantidad más con \"Agregar otra foto\".';
  }

  @override
  String get cambiosGuardados => 'Cambios guardados.';

  @override
  String get articuloCreado => 'Artículo creado.';

  @override
  String get editarArticulo => 'Editar artículo';

  @override
  String get nuevoArticulo => 'Nuevo artículo';

  @override
  String agregarFotosHasta(String maximo) {
    return 'Agregar fotos (hasta $maximo)';
  }

  @override
  String comboCompleto(String maximo) {
    return 'Combo completo ($maximo/$maximo)';
  }

  @override
  String agregarOtraFoto(String cantidad, String maximo) {
    return 'Agregar otra foto ($cantidad/$maximo)';
  }

  @override
  String get soloCombosVariasFotos =>
      'Solo los Combos llevan varias fotos: al guardar se queda la principal.';

  @override
  String get cambiarFoto => 'Cambiar foto';

  @override
  String get anadirFotoOpcional => 'Añadir foto (opcional)';

  @override
  String get quitarFoto => 'Quitar foto';

  @override
  String get nombreEtiqueta => 'Nombre';

  @override
  String get descripcionOpcional => 'Descripción (opcional)';

  @override
  String get eligeCategoria => 'Elige una categoría.';

  @override
  String get categoriaEtiqueta => 'Categoría';

  @override
  String get precioInvalido => 'Escribe un precio válido, por ejemplo 1.234,56';

  @override
  String get precioUnitario => 'Precio unitario';

  @override
  String get precioAyuda => 'Usa coma para los centavos: 25,50';

  @override
  String get capacidadDisponible => 'Capacidad disponible';

  @override
  String get controlStock => 'Stock físico (unidades)';

  @override
  String get controlProduccion => 'Producción (cupo diario del perfil)';

  @override
  String get controlNinguno => 'Sin límite';

  @override
  String get unidadesStock => 'Unidades en stock';

  @override
  String get inactivosAyuda => 'Los inactivos no aparecen en el cotizador.';

  @override
  String get ayudaCobroAlquiler =>
      'Por día o por hora: al cotizar indicarás la duración.';

  @override
  String get ayudaCobroFijo =>
      'Precio fijo: al cotizar solo indicas la cantidad.';

  @override
  String get comoCobras => '¿Cómo cobras este artículo?';

  @override
  String get articuloSinNombre => 'Escribe el nombre del artículo o servicio.';

  @override
  String get stockInvalido => 'Escribe una cantidad entera mayor o igual a 0.';

  @override
  String get ordenNoGuardado =>
      'No se pudo guardar el nuevo orden. Intenta de nuevo.';

  @override
  String get fotoNoEncontrada => 'No se encontró la foto en este teléfono.';

  @override
  String get eliminarTrabajoPregunta => '¿Eliminar trabajo?';

  @override
  String eliminarTrabajoDetalle(String trabajo) {
    return 'Se eliminará \"$trabajo\" y su foto de este teléfono.';
  }

  @override
  String get trabajoEliminado => 'Trabajo eliminado.';

  @override
  String get noSeEliminoReintenta => 'No se pudo eliminar. Intenta de nuevo.';

  @override
  String trabajosEnTelefono(String aviso) {
    return 'Tus trabajos realizados están guardados en tu teléfono. $aviso';
  }

  @override
  String get soloAppTelefono =>
      'Por ahora esto está solo en la app de tu teléfono.';

  @override
  String get agregarTrabajo => 'Agregar trabajo';

  @override
  String get vitrinaTitulo => 'Tu vitrina de trabajos';

  @override
  String get vitrinaMensaje =>
      'Guarda fotos de tus mejores eventos (sin precio) para mostrarlas a tus clientes. Toca \"Agregar trabajo\" para subir la primera.';

  @override
  String get ordenarAyuda =>
      'Mantén presionado o arrastra el asa para ordenar: los primeros salen destacados en el catálogo PDF y en el flyer.';

  @override
  String get unTrabajoTelefono =>
      '1 trabajo · Las fotos se guardan solo en este teléfono.';

  @override
  String trabajosTelefono(String cantidad) {
    return '$cantidad trabajos · Las fotos se guardan solo en este teléfono.';
  }

  @override
  String get opciones => 'Opciones';

  @override
  String get editar => 'Editar';

  @override
  String get compartirFoto => 'Compartir foto';

  @override
  String get arrastrarOrdenar => 'Arrastrar para ordenar';

  @override
  String get imagenNoAbre =>
      'No se pudo abrir esa imagen. Prueba con una foto JPG o PNG.';

  @override
  String get eligeFotoTrabajo => 'Elige la foto del trabajo.';

  @override
  String get trabajoActualizado => 'Trabajo actualizado.';

  @override
  String get trabajoGuardado => 'Trabajo guardado en tu portafolio.';

  @override
  String get trabajoNoGuardadoRed =>
      'No se pudo guardar el trabajo. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get trabajoNoGuardadoEspacio =>
      'No se pudo guardar en este teléfono. Revisa el espacio disponible.';

  @override
  String get tituloBreve => 'Título breve';

  @override
  String get tituloBreveEjemplo => 'Ej.: Boda en jardín, 120 invitados';

  @override
  String get categoriaEjemplo => 'Ej.: Bodas';

  @override
  String get fechaEventoOpcional => 'Fecha del evento (opcional)';

  @override
  String get elegirFecha => 'Elegir fecha';

  @override
  String get quitarFecha => 'Quitar fecha';

  @override
  String get editarTrabajo => 'Editar trabajo';

  @override
  String get nuevoTrabajo => 'Nuevo trabajo';

  @override
  String get elegirFotoEvento => 'Elegir foto del evento';

  @override
  String get elegirFotoTrabajo => 'Elegir foto del trabajo';

  @override
  String get noProductosActivos =>
      'No tienes productos activos. Agrega o activa artículos en Catálogo para crear el PDF.';

  @override
  String get marcaUnProducto =>
      'Marca al menos un producto para crear el catálogo.';

  @override
  String get catalogoNoGenerado =>
      'No se pudo generar el catálogo. Intenta de nuevo.';

  @override
  String get catalogoPdf => 'Catálogo PDF';

  @override
  String get productos => 'Productos';

  @override
  String get todoCatalogo => 'Todo el catálogo';

  @override
  String get seleccion => 'Selección';

  @override
  String productosMarcados(String marcados, String total) {
    return '$marcados de $total productos marcados.';
  }

  @override
  String incluyeProductos(String total) {
    return 'Incluye tus $total productos activos.';
  }

  @override
  String get mostrarPrecios => 'Mostrar precios';

  @override
  String get preciosAyuda => 'Se leen del catálogo al generar el PDF.';

  @override
  String get incluirPortafolio => 'Incluir trabajos del Portafolio';

  @override
  String get incluirUnTrabajo =>
      'Agrega la sección \"Trabajos realizados\" con tu trabajo.';

  @override
  String incluirTrabajos(String cantidad) {
    return 'Agrega la sección \"Trabajos realizados\" con tus $cantidad trabajos (en tu orden).';
  }

  @override
  String incluirPrimerosTrabajos(String cantidad) {
    return 'Agrega la sección \"Trabajos realizados\" con tus $cantidad primeros trabajos (en tu orden).';
  }

  @override
  String get tituloPortada => 'Título de portada (opcional)';

  @override
  String get tituloPortadaEjemplo => 'Ej.: Propuesta para Boda';

  @override
  String siVacio(String texto) {
    return 'Si lo dejas vacío: \"$texto\".';
  }

  @override
  String get plantilla => 'Plantilla';

  @override
  String get vistaPrevia => 'Vista previa';

  @override
  String get compartir => 'Compartir';

  @override
  String get quitarTodos => 'Quitar todos';

  @override
  String get marcarTodos => 'Marcar todos';

  @override
  String get plantillaMenta => 'Editorial Menta';

  @override
  String get plantillaMentaDetalle =>
      'Limpia y moderna: tarjetas en 2 columnas.';

  @override
  String get plantillaGala => 'Gala Nocturna';

  @override
  String get plantillaGalaDetalle =>
      'Elegante, en Azul noche con bordes finos. Ideal para bodas.';

  @override
  String get plantillaFestiva => 'Festiva Coral';

  @override
  String get plantillaFestivaDetalle =>
      'Cálida y vibrante. Ideal para pastelería y fiestas.';

  @override
  String get plantillaTemporada => 'Temporada y Festividades';

  @override
  String get plantillaTemporadaDetalle =>
      'Motivos de la temporada activa (copos, corazones o flores) en la paleta oficial.';

  @override
  String maxFotosFlyer(String maximo) {
    return 'Puedes elegir hasta $maximo fotos.';
  }

  @override
  String fotoNoCarga(String foto) {
    return 'No se pudo cargar \"$foto\". Revisa tu conexión e intenta de nuevo.';
  }

  @override
  String get fechasAviso => 'Fechas del aviso';

  @override
  String get cargandoFotos => 'Cargando fotos…';

  @override
  String get imagenNoCreada => 'No se pudo crear la imagen. Intenta de nuevo.';

  @override
  String get flyerPublicitario => 'Flyer publicitario';

  @override
  String get sugeridaTemporada => 'Sugerida (★) según la temporada activa.';

  @override
  String get sugeridaRubro => 'Sugerida (★) según tu rubro.';

  @override
  String get tipoAnuncio => 'Tipo de anuncio';

  @override
  String get anuncioAgenda => 'Agenda abierta';

  @override
  String get anuncioPromocion => 'Promoción';

  @override
  String get anuncioAviso => 'Aviso importante';

  @override
  String get elegirFechasAviso => 'Elegir fechas del aviso';

  @override
  String get esloganOpcional => 'Eslogan corto (opcional)';

  @override
  String get esloganEjemplo => 'Ej.: Endulzamos tus mejores momentos';

  @override
  String fotosDe(String cantidad, String maximo) {
    return 'Fotos ($cantidad de $maximo)';
  }

  @override
  String get compartirImagenEstados => 'Compartir imagen (WhatsApp o Estados)';

  @override
  String get sinFotosFlyer =>
      'Aún no hay fotos para el flyer. Agrega fotos a tus productos o guarda trabajos en tu Portafolio.';

  @override
  String get eligeUnaFoto => 'Elige al menos 1 foto.';

  @override
  String get eligeFechasAviso => 'Elige las fechas del aviso.';

  @override
  String get fechaFinalAnterior =>
      'La fecha final no puede ser anterior a la inicial.';

  @override
  String get grupoPortafolio => 'Portafolio (trabajos realizados)';

  @override
  String get tarjetasParaEstados => 'Tarjetas para Estados';

  @override
  String maxProductosTarjeta(String maximo) {
    return 'Puedes elegir hasta $maximo productos.';
  }

  @override
  String get tarjetaHoyTitulo => 'Ya generaste una tarjeta hoy';

  @override
  String get tarjetaHoyDetalle =>
      'Publicar varios Estados seguidos cansa a tus clientes. Te sugerimos espaciarlos. ¿Quieres compartir esta de todos modos?';

  @override
  String get mejorDespues => 'Mejor después';

  @override
  String get compartirIgual => 'Compartir igual';

  @override
  String get queAnunciar => '¿Qué quieres anunciar?';

  @override
  String get tarjetaNoDisponible => 'Fechas no disponibles';

  @override
  String get tarjetaUltimosCupos => 'Últimos cupos';

  @override
  String get tarjetaSemana => 'Paquetes de la semana';

  @override
  String get plantillaMentaCorta => 'Menta';

  @override
  String get plantillaNoche => 'Noche';

  @override
  String get plantillaLila => 'Lila';

  @override
  String get compartirEstados => 'Compartir en Estados';

  @override
  String datosRojos(String dias) {
    return 'Se toman los días en Rojo de tu Agenda (próximos $dias días). Para cambiarlos, gestiona tus reservas en la Agenda.';
  }

  @override
  String datosAmarillos(String dias) {
    return 'Se toman los días en Amarillo (casi llenos) y Rojo (agotados) de tu Agenda, próximos $dias días.';
  }

  @override
  String productosPaquetes(String cantidad, String maximo) {
    return 'Productos y paquetes ($cantidad de $maximo)';
  }

  @override
  String get sinProductosActivos =>
      'Aún no tienes productos activos en tu catálogo.';

  @override
  String sinFechasBloqueadas(String dias) {
    return 'No tienes fechas bloqueadas en los próximos $dias días.';
  }

  @override
  String sinFechasCasiLlenas(String dias) {
    return 'No hay fechas casi llenas en los próximos $dias días.';
  }

  @override
  String get eligeUnProducto => 'Elige al menos 1 producto o paquete activo.';

  @override
  String logoDe(String negocio) {
    return 'Logo de $negocio';
  }

  @override
  String capacidadStock(String cantidad) {
    return 'Stock: $cantidad u.';
  }

  @override
  String get capacidadProduccion => 'Usa el cupo diario de producción';

  @override
  String get maquetaNoAbreGuardado =>
      'No se pudieron abrir tus recortes, piezas y plantillas. Revisa tu conexión.';

  @override
  String get maquetaNoAbreCamara =>
      'No se pudo abrir la cámara. Revisa los permisos de la app.';

  @override
  String get maquetaNoAbreGaleria =>
      'No se pudo abrir la galería. Revisa los permisos de la app.';

  @override
  String get maquetaElegirGaleria => 'Elegir de la galería';

  @override
  String get maquetaTomarFoto => 'Tomar una foto';

  @override
  String get maquetaDelCatalogo => 'Del Catálogo';

  @override
  String get maquetaFondosSubidos => 'Fotos de espacios que ya subiste';

  @override
  String get maquetaFotoGuardada => '1 foto guardada';

  @override
  String maquetaFotosGuardadas(String cantidad) {
    return '$cantidad fotos guardadas';
  }

  @override
  String get maquetaPatioEjemplo => 'Usar el patio de ejemplo';

  @override
  String get maquetaNoGuardaFondo =>
      'No se pudo guardar la foto del espacio para otras maquetas.';

  @override
  String get maquetaNoGuardaRecorte => 'No se pudo guardar el recorte.';

  @override
  String maquetaRecorteGuardado(String articulo) {
    return 'Recorte guardado para $articulo.';
  }

  @override
  String get maquetaRecortarCatalogo => 'Recortar la foto del catálogo';

  @override
  String get maquetaQuitaFondoBorrador => 'Quita el fondo con el borrador';

  @override
  String get maquetaRecortarGaleria => 'Recortar una foto de la galería';

  @override
  String get maquetaFotoYRecortar => 'Tomar una foto y recortarla';

  @override
  String get maquetaQuitarRecorte => 'Quitar el recorte';

  @override
  String get maquetaVuelveFoto => 'Vuelve a la foto o al dibujo';

  @override
  String get maquetaNoQuitaRecorte => 'No se pudo quitar el recorte.';

  @override
  String get maquetaEditarPieza => 'Editar precio y nombre';

  @override
  String maquetaPiezaNuevaDe(String categoria) {
    return 'pieza nueva: $categoria';
  }

  @override
  String maquetaConTope(String tope) {
    return ', tope $tope';
  }

  @override
  String maquetaBasadaEn(String articulo) {
    return 'basada en $articulo';
  }

  @override
  String get maquetaBorrarPieza => 'Borrar pieza';

  @override
  String get maquetaBorrarPiezaDetalle =>
      'Se quita de este teléfono y del lienzo';

  @override
  String maquetaBorrarPregunta(String nombre) {
    return '¿Borrar \"$nombre\"?';
  }

  @override
  String get maquetaBorrarPiezaAviso =>
      'Se borra de este teléfono y sus unidades salen del lienzo. Tu catálogo no cambia.';

  @override
  String get maquetaBorrar => 'Borrar';

  @override
  String get maquetaNoGuardaPieza => 'No se pudo guardar la pieza.';

  @override
  String get maquetaNoBorraPieza => 'No se pudo borrar la pieza.';

  @override
  String get maquetaNuevaPieza => 'Nueva pieza';

  @override
  String maquetaPiezaGuardada(String nombre, String precio) {
    return 'Pieza guardada en Mis piezas: $nombre, $precio.';
  }

  @override
  String get maquetaTusArticulos => 'Tus artículos con sus fotos y recortes';

  @override
  String get maquetaNuevaPiezaPrecio =>
      'Nueva pieza con tu precio para la cotización';

  @override
  String get maquetaNoGuardaPlantillas =>
      'No se pudieron guardar las plantillas.';

  @override
  String get maquetaAgregaAntesGuardar =>
      'Agrega al menos un artículo antes de guardar.';

  @override
  String maquetaPlantillaGuardada(String nombre) {
    return 'Plantilla guardada: $nombre. La encuentras en Mis plantillas.';
  }

  @override
  String maquetaOmitidoUno(String plantilla) {
    return 'Se omitieron 1 artículo de \"$plantilla\": ya no están en el catálogo o no hay unidades ese día.';
  }

  @override
  String maquetaOmitidos(String cantidad, String plantilla) {
    return 'Se omitieron $cantidad artículos de \"$plantilla\": ya no están en el catálogo o no hay unidades ese día.';
  }

  @override
  String get maquetaBorraEnWeb => 'Se borra en el teléfono y en la web.';

  @override
  String get maquetaBorraSoloTelefono => 'Se borra solo de este teléfono.';

  @override
  String get maquetaAgregaAntesExportar =>
      'Agrega artículos al lienzo antes de exportar.';

  @override
  String get maquetaNoGeneraImagen =>
      'No se pudo generar la imagen. Inténtalo de nuevo.';

  @override
  String get maquetaAgregaAntesCotizar =>
      'Agrega artículos al lienzo para armar la cotización.';

  @override
  String get maquetaVaciarPregunta => '¿Vaciar el lienzo?';

  @override
  String get maquetaVaciarDetalle =>
      'Se quitan todos los artículos colocados. Tus plantillas y recortes se conservan.';

  @override
  String get maquetaVaciar => 'Vaciar';

  @override
  String get maquetaModoRapidoActivo =>
      'Modo rápido activo: volver a las fotos';

  @override
  String get maquetaModoRapido => 'Modo rápido: boceto solo con dibujos';

  @override
  String get maquetaModoRapidoAviso => 'Modo rápido: todo se dibuja sin fotos.';

  @override
  String get maquetaFotosAviso => 'Se muestran tus recortes y fotos.';

  @override
  String get maquetaPresupuestoCliente => 'Presupuesto del cliente';

  @override
  String get maquetaVaciarLienzo => 'Vaciar el lienzo';

  @override
  String maquetaAgotado(String nombre, String maximo) {
    return 'Stock agotado: no puedes añadir más unidades de $nombre (máximo disponible: $maximo).';
  }

  @override
  String maquetaProduccionLlena(String pedidos, String limite) {
    return 'Límite de producción alcanzado ese día: ya hay $pedidos de $limite pedidos.';
  }

  @override
  String get maquetaNombrePiezaVacio => 'Escribe el nombre de la pieza.';

  @override
  String maquetaNombrePiezaLargo(String maximo) {
    return 'El nombre admite hasta $maximo caracteres.';
  }

  @override
  String get maquetaCategoriaPieza => 'Elige la categoría de la pieza.';

  @override
  String get maquetaPrecioPieza =>
      'Escribe el precio de la pieza (mayor que 0).';

  @override
  String maquetaTopePieza(String maximo) {
    return 'Escribe una cantidad entera de 1 a $maximo, o déjalo vacío.';
  }

  @override
  String get maquetaTodas => 'Todas';

  @override
  String get maquetaMisPiezas => 'Mis piezas';

  @override
  String get maquetaArticulos => 'Artículos';

  @override
  String get maquetaGuardarPlantilla => 'Guardar plantilla';

  @override
  String get maquetaExportarWhatsapp => 'Exportar';

  @override
  String get maquetaAnadirCotizacion => 'Añadir a Cotización';

  @override
  String maquetaDiaLlenoDe(String articulo) {
    return '$articulo, día lleno';
  }

  @override
  String maquetaAgotadoDe(String articulo) {
    return '$articulo, agotado';
  }

  @override
  String maquetaColocar(String articulo, String precio) {
    return 'Colocar $articulo, $precio';
  }

  @override
  String maquetaQuedan(String cantidad) {
    return ', quedan $cantidad';
  }

  @override
  String get maquetaPrecioPropio => 'Precio propio';

  @override
  String get maquetaConRecorte => 'Con recorte';

  @override
  String get maquetaDiaLleno => 'Día lleno';

  @override
  String get maquetaAgotadoEtiqueta => 'Agotado';

  @override
  String maquetaDisponible(String cantidad) {
    return 'Disp: $cantidad';
  }

  @override
  String get maquetaAgregarAyuda =>
      'Agregar: del catálogo, de la galería o con la cámara';

  @override
  String get maquetaAgregar => '+ Agregar';

  @override
  String get maquetaSinArticulos =>
      'No hay artículos activos aquí. Créalos en la pestaña Catálogo y aparecerán en la maqueta.';

  @override
  String get maquetaElegirArticulo => 'Elige el artículo del Inventario.';

  @override
  String get maquetaGuardarPieza => 'Guardar pieza';

  @override
  String get maquetaEditarPiezaTitulo => 'Editar pieza';

  @override
  String get maquetaPiezaNueva => 'Pieza nueva';

  @override
  String get maquetaBasarArticulo => 'Basar en artículo';

  @override
  String get maquetaPiezaNuevaAyuda =>
      'Para un producto que aún no está en tu Inventario. No descuenta stock.';

  @override
  String get maquetaBasadaAyuda =>
      'Usa las unidades disponibles de ese artículo. Su precio en el catálogo no cambia.';

  @override
  String get maquetaCategoria => 'Categoría';

  @override
  String get maquetaArticuloInventario => 'Artículo del Inventario';

  @override
  String get maquetaNombre => 'Nombre';

  @override
  String get maquetaNombreOpcional => 'Nombre (opcional)';

  @override
  String get maquetaEjemploNombre => 'Ej.: Empanadas';

  @override
  String get maquetaPrecioCotizacion => 'Precio para la cotización';

  @override
  String get maquetaBorrarPrecio => 'Borrar el precio';

  @override
  String get maquetaTope => 'Cantidad disponible / Tope (opcional)';

  @override
  String get maquetaTopeVacio => 'Vacío = sin límite';

  @override
  String get maquetaTopeAyuda =>
      'Ej.: 50. Al llegar a esa cantidad se muestra \"Agotado\".';

  @override
  String maquetaUsarPrecioCatalogo(String precio) {
    return 'Usar el precio del catálogo ($precio)';
  }

  @override
  String get maquetaPresupuestoVacio =>
      'Escribe el presupuesto total del cliente.';

  @override
  String get maquetaEnvioVacio =>
      'Escribe el costo de envío y montaje (puede ser 0).';

  @override
  String get maquetaEnvioMayor =>
      'El envío y montaje debe ser menor que el presupuesto.';

  @override
  String get maquetaPresupuestoAyuda =>
      'Reserva primero el envío y el montaje; lo que queda es tu tope para materiales.';

  @override
  String get maquetaPresupuestoTotal => 'Presupuesto total del cliente';

  @override
  String get maquetaEnvioCampo => 'Envío / transporte y mano de obra / montaje';

  @override
  String maquetaTopeMateriales(String tope, String materiales) {
    return 'Tope disponible para materiales: $tope\nYa usas $materiales en el lienzo.';
  }

  @override
  String get maquetaGuardarPresupuesto => 'Guardar presupuesto';

  @override
  String maquetaNombrePorDefecto(String numero) {
    return 'Maqueta $numero';
  }

  @override
  String maquetaMateriales(String cantidad) {
    return 'Materiales ($cantidad)';
  }

  @override
  String get maquetaEnvioMontaje => 'Envío y montaje';

  @override
  String get maquetaTotalIncluido => 'Total todo incluido';

  @override
  String get maquetaGuardaCuenta =>
      'Se guarda en tu cuenta: la reutilizas en otras maquetas, en el teléfono y en la computadora.';

  @override
  String get maquetaGuardaTelefono =>
      'Se guarda solo en este teléfono, para reutilizarla en otras maquetas.';

  @override
  String get recorteNoAbre =>
      'No se pudo abrir la imagen. Revisa tu conexión o prueba con otra foto.';

  @override
  String get recorteFondoQuitado =>
      'Fondo quitado. Si quedó algo, sube la tolerancia o retoca con el borrador.';

  @override
  String get recorteSinFondoLiso =>
      'No encontré un fondo liso en esta foto. Usa el borrador manual.';

  @override
  String get recorteNoQuitaFondo =>
      'No se pudo quitar el fondo. Usa el borrador manual.';

  @override
  String get recorteNadaVisible =>
      'No quedó nada visible. Toca Restablecer o usa Restaurar.';

  @override
  String get recorteNoGuarda =>
      'No se pudo guardar la imagen. Inténtalo de nuevo.';

  @override
  String recorteTitulo(String titulo) {
    return 'Recortar: $titulo';
  }

  @override
  String get recorteRestablecer => 'Restablecer';

  @override
  String get recorteGuardar => 'Guardar recorte';

  @override
  String get recorteQuitarFondo => 'Quitar fondo automático';

  @override
  String get recorteTolerancia => 'Tolerancia';

  @override
  String get recorteBorrar => 'Borrar';

  @override
  String get recorteRestaurar => 'Restaurar';

  @override
  String get recorteDeshacer => 'Deshacer el último trazo';

  @override
  String get recortePincel => 'Pincel';

  @override
  String get recorteAyuda =>
      'Pasa el dedo sobre lo que sobra. Con Restaurar recuperas lo que borraste de más.';

  @override
  String get maquetaHojaCatalogoAyuda =>
      'Tus artículos, piezas y fotos ya subidas. Con las tijeras recortas la foto del catálogo.';

  @override
  String get maquetaHojaCatalogoVacia =>
      'Todavía no tienes artículos activos. Créalos en la pestaña Catálogo.';

  @override
  String get maquetaFondosGuardados => 'Fotos de espacios guardadas';

  @override
  String get maquetaFondosVacio =>
      'Todavía no hay fotos de espacios. Las que subas desde la galería o la cámara se guardan aquí, solo en este teléfono.';

  @override
  String get maquetaEnvioCubreTodo => 'El envío ya cubre todo el presupuesto';

  @override
  String maquetaTePasas(String monto) {
    return 'Te pasas por $monto';
  }

  @override
  String maquetaQuedanMonto(String monto) {
    return 'Quedan $monto';
  }

  @override
  String maquetaMedidorSemantica(
    String materiales,
    String tope,
    String total,
    String presupuesto,
  ) {
    return 'Material $materiales de $tope. Total $total de $presupuesto. Toca para editar el presupuesto.';
  }

  @override
  String get maquetaMaterial => 'Material: ';

  @override
  String maquetaEnvioMontajeMedidor(String monto) {
    return 'Envío/Montaje: $monto';
  }

  @override
  String get maquetaTotalMayus => 'TOTAL: ';

  @override
  String get maquetaAyudaTelefono =>
      'Toca un artículo de abajo para colocarlo. Arrástralo con un dedo; con dos dedos cambias su tamaño y lo giras.';

  @override
  String get maquetaAyudaWebDerecha =>
      'Haz clic en un artículo de la derecha para colocarlo y arrástralo con el mouse. Al seleccionarlo, usa las manijas para girarlo o cambiar su tamaño.';

  @override
  String get maquetaAyudaWebAbajo =>
      'Haz clic en un artículo de abajo para colocarlo y arrástralo con el mouse. Al seleccionarlo, usa las manijas para girarlo o cambiar su tamaño.';

  @override
  String get maquetaSubirFoto => 'Subir Foto';

  @override
  String get maquetaCambiarFoto => 'Cambiar Foto';

  @override
  String get maquetaDuplicar => 'Duplicar';

  @override
  String get maquetaSinPlantillas =>
      'Aún no tienes plantillas. Arma una maqueta en \"Mi espacio\" y toca \"Guardar plantilla\" para reutilizarla con otros clientes.';

  @override
  String maquetaTotalPlantilla(String monto) {
    return 'Total: $monto';
  }

  @override
  String maquetaDesglosePlantilla(String materiales, String envio) {
    return '$materiales en artículos + $envio de envío y montaje';
  }

  @override
  String maquetaFaltan(String cantidad) {
    return '. $cantidad ya no están en el catálogo.';
  }

  @override
  String get maquetaUsarPlantilla => 'Usar plantilla';

  @override
  String get maquetaBorrarPlantilla => 'Borrar plantilla';

  @override
  String get maquetaMiEspacio => 'Mi espacio';

  @override
  String maquetaMisPlantillas(String cantidad) {
    return 'Mis plantillas ($cantidad)';
  }

  @override
  String get maquetaSinFecha => 'Sin fecha: se usa el stock total';

  @override
  String get maquetaElegirFecha => 'Elegir la fecha del evento';

  @override
  String maquetaProduccionDia(String pedidos, String limite) {
    return 'Ese día ya hay $pedidos de $limite pedidos de producción.';
  }

  @override
  String get maquetaProduccionLlenaChip => 'Producción llena';

  @override
  String get maquetaRotar => 'Rotar';

  @override
  String get maquetaCambiarTamano => 'Cambiar tamaño';

  @override
  String get authNombreVacio => 'Escribe el nombre de tu negocio.';

  @override
  String get authTelefonoVacio => 'Escribe el teléfono de tu negocio.';

  @override
  String get authCorreoVacio => 'Escribe tu correo electrónico.';

  @override
  String get authCorreoInvalido =>
      'Revisa el correo: debe tener un formato como nombre@dominio.com.';

  @override
  String get authContrasenaVacia => 'Escribe tu contraseña.';

  @override
  String get authContrasenaCorta => 'Usa al menos 8 caracteres.';

  @override
  String get authCorreoRegistrado =>
      'Escribe el correo con el que te registraste.';

  @override
  String get authCodigoVacio => 'Escribe el código que te envió soporte.';

  @override
  String get authCodigoInvalido =>
      'El código tiene 8 letras y números, como K7PM-3QXD.';

  @override
  String get authNoCoinciden => 'Las contraseñas no coinciden.';

  @override
  String get authDatoVacio =>
      'Escribe el correo o el teléfono con que registraste tu negocio.';

  @override
  String get authTelefonoInvalido =>
      'Revisa el teléfono: usa solo dígitos, espacios, + o guiones.';

  @override
  String get authTipoAcceso => 'Perdí acceso a mi cuenta/correo';

  @override
  String get authTipoUrgente => 'Error urgente en evento de hoy';

  @override
  String get authRecuperacionNeutro =>
      'Si el correo está registrado, te enviaremos un enlace para restablecer tu contraseña. Revisa también la carpeta de spam.';

  @override
  String get authEscribeCorreoDesbloqueo =>
      'Escribe tu correo para comprobar el desbloqueo.';

  @override
  String get authDesbloqueado =>
      'Soporte desbloqueó tu acceso. Ya puedes intentarlo de nuevo.';

  @override
  String get authSinDesbloqueo =>
      'Aún no hay un desbloqueo para este correo. Si ya hablaste con soporte, espera un momento.';

  @override
  String get authNoComprobado =>
      'No pudimos comprobarlo. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get authQuedaUno =>
      'Te queda 1 intento antes de un bloqueo de 15 minutos.';

  @override
  String authQuedan(String cantidad) {
    return 'Te quedan $cantidad intentos antes de un bloqueo de 15 minutos.';
  }

  @override
  String get authCuentaCreada => 'Cuenta creada. Inicia sesión.';

  @override
  String get authCreaCuenta => 'Crea tu cuenta';

  @override
  String get authRecuperaContrasena => 'Recupera tu contraseña';

  @override
  String get authIniciaSesion => 'Inicia sesión';

  @override
  String get authDescRegistro => 'Comienza con los datos de tu negocio.';

  @override
  String get authDescRecuperacion => 'Ingresa el correo asociado a tu cuenta.';

  @override
  String get authDescInicio => 'Ingresa con el correo de tu negocio.';

  @override
  String get authDescWeb =>
      'Entra con la misma cuenta que usas en tu teléfono.';

  @override
  String get authCorreo => 'Correo electrónico';

  @override
  String get authOlvidaste => '¿Olvidaste tu contraseña?';

  @override
  String get authContactarSoporte =>
      '¿Perdiste acceso a tu correo o cuenta? Contactar soporte';

  @override
  String get authTengoCodigo => 'Tengo un código de soporte';

  @override
  String get authAlMenos8 => 'Al menos 8 caracteres.';

  @override
  String get authRecuperarWhatsapp =>
      'No tengo acceso a mi correo (Recuperar por WhatsApp)';

  @override
  String authBloqueo(String tiempo) {
    return 'Por tu seguridad bloqueamos el ingreso tras varios intentos fallidos. Podrás intentarlo de nuevo en $tiempo. Si olvidaste tu contraseña, puedes recuperarla.';
  }

  @override
  String get authYaDesbloquearon => 'Ya me desbloquearon';

  @override
  String get authValidarRegistro => 'Validar registro';

  @override
  String get authValidarCorreo => 'Validar correo';

  @override
  String get authValidarAcceso => 'Validar acceso';

  @override
  String get authSinRegistroWeb =>
      '¿Aún no tienes cuenta? Créala en la app EventaFlex de tu teléfono.';

  @override
  String get authSinCuenta => '¿Aún no tienes cuenta?';

  @override
  String get authCrearCuenta => 'Crear cuenta';

  @override
  String get authVolverInicio => 'Volver a iniciar sesión';

  @override
  String get authIniciarSesion => 'Iniciar sesión';

  @override
  String get authLeeAcepta =>
      'Lee y acepta los documentos para crear tu cuenta.';

  @override
  String get authAceptoTerminos => 'Acepto los Términos y Condiciones.';

  @override
  String get authVerTerminos => 'Ver Términos y Condiciones';

  @override
  String get authAceptoPrivacidad => 'Acepto la Política de Privacidad.';

  @override
  String get authVerPrivacidad => 'Ver Política de Privacidad';

  @override
  String get authAceptoResponsable =>
      'Acepto ser el Responsable del tratamiento de los datos de mis clientes (LOPDP).';

  @override
  String get authMarcaTres =>
      'Marca las tres casillas para continuar con el registro.';

  @override
  String authNoEnviaSolicitud(String error) {
    return 'No se pudo enviar la solicitud. $error';
  }

  @override
  String get authAyudaAcceso => 'Ayuda de acceso';

  @override
  String get authSolicitudEnviada => 'Solicitud enviada';

  @override
  String get authAyudaDesc =>
      'Escríbenos aunque no puedas iniciar sesión. Te responderemos por WhatsApp, teléfono o correo.';

  @override
  String get authEnviadaDesc =>
      'Ya tenemos tu solicitud. Guarda la referencia por si nos escribes de nuevo.';

  @override
  String get authCorreoRegistradoCampo => 'Correo registrado';

  @override
  String get authTelefonoContacto => 'Teléfono o WhatsApp de contacto';

  @override
  String get authTelefonoContactoAyuda =>
      'Por aquí te contactaremos si no puedes usar tu correo.';

  @override
  String get authUrgente => 'Lo atenderemos como urgente.';

  @override
  String get authDescripcion => 'Descripción';

  @override
  String get authDescripcionAyuda => 'Qué pasó, desde cuándo y qué necesitas.';

  @override
  String get authAvisoDatos =>
      'Usaremos estos datos solo para responder tu solicitud.';

  @override
  String get authReferencia => 'Referencia';

  @override
  String authTeContactaremos(String telefono, String correo) {
    return 'Te contactaremos directamente por WhatsApp o teléfono al $telefono, o por correo a $correo.';
  }

  @override
  String get authCasoUrgente => 'Marcamos tu caso como urgente.';

  @override
  String get authSolicitudPendiente =>
      'Sin conexión: la solicitud quedó guardada en el teléfono y se enviará sola al volver la red.';

  @override
  String get authCodigoNoValido =>
      'El correo o el código no son válidos, o el código ya venció. Revísalos o pide uno nuevo a soporte.';

  @override
  String get authDemasiadosIntentos =>
      'Hiciste muchos intentos seguidos. Espera un minuto e inténtalo de nuevo.';

  @override
  String get authSinInternet =>
      'Sin conexión a internet. Conéctate e inténtalo de nuevo.';

  @override
  String get authSoporteNoDisponible =>
      'El servicio de soporte no está disponible ahora. Inténtalo más tarde.';

  @override
  String get authCodigoSoporte => 'Código de soporte';

  @override
  String get authCodigoListo =>
      'Listo: ya puedes entrar con tu contraseña nueva.';

  @override
  String get authCodigoDesc =>
      'Escribe el código que te envió soporte y elige una contraseña nueva.';

  @override
  String get authContrasenaCambio =>
      'Tu contraseña cambió. Por seguridad cerramos las sesiones abiertas en otros teléfonos. El código ya no se puede volver a usar.';

  @override
  String get authIrIniciar => 'Ir a iniciar sesión';

  @override
  String get authCorreoCuenta => 'Correo de tu cuenta';

  @override
  String get authCodigoVence =>
      'Vence 30 minutos después de enviado. Sirve una vez.';

  @override
  String get authContrasenaNueva => 'Contraseña nueva';

  @override
  String get authContrasenaNuevaAyuda =>
      'Al menos 8 caracteres. Solo tú la conocerás.';

  @override
  String get authMostrarContrasena => 'Mostrar contraseña';

  @override
  String get authOcultarContrasena => 'Ocultar contraseña';

  @override
  String get authRepiteContrasena => 'Repite la contraseña nueva';

  @override
  String get authCambiarContrasena => 'Cambiar contraseña';

  @override
  String get authNegocioNoExiste =>
      'No hay ningún negocio activo registrado con esos datos. Revisa que sea el correo o teléfono con que creaste tu cuenta.';

  @override
  String get authDemasiadasConsultas =>
      'Hiciste muchas consultas seguidas. Espera un minuto e inténtalo de nuevo.';

  @override
  String get authNoAbreWhatsapp =>
      'No se pudo abrir WhatsApp. ¿Está instalado en tu teléfono?';

  @override
  String get authRecuperarWhatsappTitulo => 'Recuperar por WhatsApp';

  @override
  String get authWhatsappDesc =>
      'Si ya no puedes abrir tu correo, soporte te enviará un código para que elijas una contraseña nueva.';

  @override
  String get authWhatsappRegistrada =>
      'Tu solicitud quedó registrada. Escríbenos por WhatsApp y te enviaremos tu código.';

  @override
  String get authDatoNegocio => 'Correo o teléfono del negocio';

  @override
  String get authDatoNegocioAyuda => 'El que usaste al registrar tu negocio.';

  @override
  String get authVerificarWhatsapp => 'Verificar y abrir WhatsApp';

  @override
  String get authCodigoWhatsapp =>
      'Soporte confirmará tu identidad por WhatsApp y te enviará un código de 8 caracteres. Vence en 30 minutos y sirve una sola vez.';

  @override
  String get authYaTengoCodigo => 'Ya tengo mi código';

  @override
  String get authAbrirWhatsappOtraVez => 'Abrir WhatsApp otra vez';

  @override
  String get authSincronizacionReiniciada =>
      'Soporte reinició la sincronización de tus datos. La próxima vez que abras la app se limpiará su memoria temporal.';

  @override
  String get authSinPerfil => 'No encontramos el perfil de tu negocio.';

  @override
  String get authSuspendido =>
      'Tu negocio está suspendido. No puedes acceder a sus datos.';

  @override
  String get authBienvenido => 'Bienvenido a EventaFlex';

  @override
  String get authBienvenidaDesc =>
      'Un espacio para organizar tu negocio de eventos.';

  @override
  String get authSesionIniciada => 'Sesión iniciada';

  @override
  String get authCuentaActiva => 'Tu cuenta esta activa.';

  @override
  String get authLema => 'Cotiza, agenda y cobra tus eventos en un solo lugar.';

  @override
  String get authLogoSemantica =>
      'Logo de EventaFlex. Activar para ver el globo explotado';

  @override
  String get errorSinPermiso => 'No tienes permiso para realizar esta acción.';

  @override
  String get errorSinConexion =>
      'Sin conexión a internet. Verifica tu red e inténtalo de nuevo.';

  @override
  String get errorGuardar =>
      'Ocurrió un error al guardar los datos. Inténtalo de nuevo.';

  @override
  String get errorGeneral => 'Ocurrió un error. Inténtalo de nuevo.';

  @override
  String get errorCorreoEnUso =>
      'Ese correo ya está registrado. Inicia sesión o recupera tu contraseña.';

  @override
  String get errorCorreoFormato => 'El correo no tiene un formato válido.';

  @override
  String get errorContrasenaDebil =>
      'La contraseña es muy débil. Usa al menos 8 caracteres.';

  @override
  String get errorCredenciales => 'Correo o contraseña incorrectos.';

  @override
  String get errorCuentaDeshabilitada =>
      'Esta cuenta está deshabilitada. Contacta soporte.';

  @override
  String get errorDemasiadosIntentos =>
      'Demasiados intentos. Espera un momento e inténtalo de nuevo.';

  @override
  String get errorRegistroDeshabilitado =>
      'El registro con correo y contraseña no está habilitado.';

  @override
  String get errorAutenticacion =>
      'Ocurrió un error de autenticación. Inténtalo de nuevo.';

  @override
  String get logoVacia => 'La imagen está vacía.';

  @override
  String get logoNoAbre =>
      'No pudimos abrir esa foto. Prueba con otra o toma una captura de pantalla de ella.';

  @override
  String get logoNoSube =>
      'No se pudo subir la imagen. Revisa tu conexión a internet e inténtalo de nuevo.';

  @override
  String get logoNoValida =>
      'La imagen no es válida. Elige otra en formato JPG o PNG.';

  @override
  String get logoSinRespuesta =>
      'El servicio de imágenes no respondió. Inténtalo más tarde.';

  @override
  String get logoDireccionNoValida =>
      'El servicio de imágenes devolvió una dirección no válida.';

  @override
  String get perfilRevisaDatos => 'Revisa los datos del perfil.';

  @override
  String get perfilLogoNoValido => 'La dirección del logo no es válida.';

  @override
  String get portafolioNoExiste => 'El trabajo ya no existe.';

  @override
  String get imagenNoConfigurado =>
      'El servicio de imágenes no está configurado.';

  @override
  String get imagenRutaNoValida => 'Ruta de imagen no válida.';

  @override
  String get sesionTerminada => 'Tu sesión terminó. Vuelve a iniciar sesión.';

  @override
  String get imagenSinPermiso =>
      'No tienes permiso para ver o guardar esta imagen.';

  @override
  String get imagenCuentaEliminando =>
      'Tu cuenta se está eliminando: ya no se guardan imágenes.';

  @override
  String get imagenPesada => 'La imagen es muy pesada (máximo 1 MB).';

  @override
  String get imagenNoValida => 'El archivo no es una imagen válida.';

  @override
  String get imagenSinRespuesta =>
      'El servicio de imágenes no respondió. Inténtalo de nuevo.';

  @override
  String get borradoEnCurso =>
      'El borrado quedó en curso y tu cuenta está bloqueada para cambios. Vuelve a intentarlo en unos minutos para terminarlo.';

  @override
  String get borradoNoConfigurado => 'Borrado total no configurado.';

  @override
  String borradoSinConexion(String enCurso) {
    return 'Sin conexión con el servicio de borrado. $enCurso';
  }

  @override
  String get borradoConfirma =>
      'Confirma de nuevo tu contraseña e inténtalo otra vez.';

  @override
  String borradoNoPermitido(String correo) {
    return 'No se puede eliminar esta cuenta desde la app. Escríbenos a $correo.';
  }

  @override
  String get bloqueoConfirmaIdentidad =>
      'Confirma tu identidad para activar el bloqueo';

  @override
  String get bloqueoNoGuardado =>
      'No se pudo guardar en el teléfono. Se aplicará solo en esta sesión.';

  @override
  String get bloqueoFinanzas => 'Desbloquea tus finanzas';

  @override
  String get bloqueoApp => 'Desbloquea EventaFlex';

  @override
  String get bloqueoCancelado =>
      'No se confirmó tu identidad. Inténtalo de nuevo.';

  @override
  String get bloqueoSinBiometria =>
      'Este teléfono no tiene huella ni PIN configurado. Actívalo en los ajustes del teléfono.';

  @override
  String get bloqueoError =>
      'No se pudo usar el bloqueo del teléfono. Inténtalo de nuevo.';

  @override
  String get fotoDebeSerJpg =>
      'La foto debe ser JPG. Elige otra foto o tómala con la cámara.';

  @override
  String get fotoPesada =>
      'La foto es muy pesada (máximo 1 MB). Elige otra foto.';

  @override
  String maquetaTopeImagenes(String maximo) {
    return 'Llegaste al máximo de $maximo imágenes entre piezas y recortes. Borra alguna para guardar otra.';
  }

  @override
  String get maquetaSinRecorteSincronizado =>
      'Este artículo no admite recorte sincronizado.';

  @override
  String get maquetaIdPiezaNoValido => 'Id de pieza no válido.';

  @override
  String get notificacionesCanal => 'Recordatorios y eventos';

  @override
  String get notificacionesCanalDetalle =>
      'Avisos de eventos próximos, saldos y recordatorios.';

  @override
  String get vozSoloEspanol => '';

  @override
  String get microfonoAyuda => 'Mantén presionado y arrastra para moverlo';

  @override
  String get microfonoTooltip => 'Flexi, tu asistente';

  @override
  String get documentoIdioma => 'Idioma del documento';

  @override
  String get documentoEspanol => 'Español';

  @override
  String get documentoIngles => 'English';

  @override
  String pdfTituloDocumento(String negocio) {
    return 'Proforma $negocio';
  }

  @override
  String pdfNotas(String notas) {
    return 'Notas: $notas';
  }

  @override
  String get pdfClausulasTitulo => 'Cláusulas de garantía';

  @override
  String get pdfSinClausulas =>
      'El negocio no ha configurado cláusulas de garantía.';

  @override
  String pdfTelefono(String telefono) {
    return 'Tel.: $telefono';
  }

  @override
  String get pdfProforma => 'PROFORMA';

  @override
  String pdfNumero(String numero) {
    return 'N.º $numero';
  }

  @override
  String get pdfCliente => 'Cliente';

  @override
  String get pdfIdentificacion => 'Cédula/RUC';

  @override
  String get pdfCorreo => 'Correo';

  @override
  String get pdfDireccion => 'Dirección';

  @override
  String get pdfEmitida => 'Emitida';

  @override
  String get pdfCantidad => 'Cant.';

  @override
  String get pdfDescripcion => 'Descripción';

  @override
  String get pdfPrecioUnitario => 'P. unitario';

  @override
  String get pdfSubtotal => 'Subtotal';

  @override
  String get pdfDescuentoVolumen => '(desc. por volumen)';

  @override
  String get pdfSubtotalProductos => 'Subtotal productos';

  @override
  String get pdfDescuento => 'Descuento';

  @override
  String get pdfEnvioGratis => 'Envío gratis / Cortesía';

  @override
  String get pdfTransporte => 'Transporte / Envío';

  @override
  String get pdfTotalPagar => 'TOTAL A PAGAR';

  @override
  String get pdfAnticipo => 'Anticipo abonado';

  @override
  String get pdfSaldo => 'SALDO PENDIENTE';

  @override
  String get docCintaAgenda => 'AGENDA ABIERTA';

  @override
  String get docCintaPromocion => 'PROMOCIÓN';

  @override
  String get docCintaAviso => 'AVISO IMPORTANTE';

  @override
  String get docSubtituloAgenda => 'Reserva tu fecha con anticipación';

  @override
  String get docSubtituloPromocion => 'Catálogo destacado';

  @override
  String get docSubtituloAviso => 'Toma nota de estas fechas';

  @override
  String get docCintaNoDisponible => 'FECHAS NO DISPONIBLES';

  @override
  String get docTitularNoDisponible => 'Agenda completa';

  @override
  String get docFraseNoDisponible =>
      'Gracias por preferirnos. Escríbenos para otras fechas.';

  @override
  String get docCintaUltimosCupos => 'ÚLTIMOS CUPOS';

  @override
  String get docTitularUltimosCupos => '¡Quedan pocas fechas!';

  @override
  String get docFraseUltimosCupos => '¡Reserva antes de que se llenen!';

  @override
  String get docCintaSemana => 'ESTA SEMANA';

  @override
  String get docTitularSemana => 'Lo mejor de la semana';

  @override
  String get docFraseSemana => 'Pide el tuyo por WhatsApp';

  @override
  String get docEscribenos => 'Escríbenos por WhatsApp';

  @override
  String get docUltimosCupos => 'Últimos cupos';

  @override
  String get docAgotado => 'Agotado';

  @override
  String docPagina(String actual, String total) {
    return 'Página $actual de $total';
  }

  @override
  String get docSinProductos => 'No hay productos seleccionados.';

  @override
  String get docTrabajos => 'Trabajos realizados';

  @override
  String get docPortafolio => 'Portafolio';

  @override
  String docVigencia(String fecha) {
    return 'Precios vigentes al $fecha';
  }

  @override
  String get docTituloCatalogo => 'Catálogo de productos y servicios';

  @override
  String get docTemporadaDefecto => 'Temporada de celebraciones';

  @override
  String get docSaludoDefecto => '¡Celebremos juntos!';

  @override
  String waHola(String nombre, String firma) {
    return 'Hola$nombre$firma';
  }

  @override
  String waFirma(String negocio) {
    return ', te escribe $negocio';
  }

  @override
  String waCobro(String hola, String saldo, String fecha) {
    return '$hola. Te recuerdo con cariño el saldo pendiente de $saldo de tu evento del $fecha. Puedes avisarme cuando realices el pago. ¡Gracias!';
  }

  @override
  String waSaludo(String hola, String fecha) {
    return '$hola. Te escribo por tu evento del $fecha.';
  }

  @override
  String waEntregaHoy(String hola) {
    return '$hola. Hoy vamos con la entrega de tu pedido. Te escribo cuando estemos en camino. ¡Gracias!';
  }

  @override
  String waEntregaManana(String hola) {
    return '$hola. Mañana vamos con la entrega de tu pedido. Te escribo cuando estemos en camino. ¡Gracias!';
  }

  @override
  String waRetiroHoy(String hola) {
    return '$hola. Hoy pasamos a retirar lo alquilado. Te escribo cuando estemos en camino. ¡Gracias!';
  }

  @override
  String waRetiroManana(String hola) {
    return '$hola. Mañana pasamos a retirar lo alquilado. Te escribo cuando estemos en camino. ¡Gracias!';
  }

  @override
  String waCotizacionDetallada(
    String hola,
    String fecha,
    String detalle,
    String total,
  ) {
    return '$hola 😊\nEsta es tu cotización para el $fecha:\n$detalle\nTotal: $total\nCon un anticipo te separo la fecha. Si quieres ajustamos algo para que se acomode a tu presupuesto.';
  }

  @override
  String waArticulosMas(String cantidad) {
    return '• y $cantidad artículos más';
  }

  @override
  String waMaqueta(String total) {
    return 'Así quedaría la decoración de tu evento. Total todo incluido: $total (artículos, envío y montaje).';
  }

  @override
  String get waVistaPrevia => 'Mensaje para tu cliente';

  @override
  String get waVistaPreviaAyuda =>
      'Revisa el mensaje; podrás editarlo antes de enviarlo.';

  @override
  String get waAbrir => 'Abrir WhatsApp';

  @override
  String get hrTitulo => 'Indicaciones del evento';

  @override
  String get hrCliente => 'Cliente';

  @override
  String get hrTelefono => 'Teléfono';

  @override
  String get hrFecha => 'Fecha';

  @override
  String get hrHora => 'Hora de llegada';

  @override
  String get hrLugar => 'Lugar';

  @override
  String get hrDireccion => 'Dirección';

  @override
  String get hrMapa => 'Mapa';

  @override
  String get hrArticulos => 'Artículos';

  @override
  String get hrNotas => 'Notas especiales';

  @override
  String get hrPendientes => 'Por hacer';

  @override
  String get anularGasto => 'Anular gasto';

  @override
  String get anularGastoPregunta => '¿Anular este gasto?';

  @override
  String get anularGastoAyuda =>
      'Queda visible en la lista con su motivo, pero deja de sumar. No se puede deshacer.';

  @override
  String get motivoAnulacion => 'Motivo';

  @override
  String get motivoAnulacionCorto =>
      'Explica el motivo (al menos 3 caracteres).';

  @override
  String get registrarCorreccion => 'Registrar el gasto corregido';

  @override
  String get registrarCorreccionAyuda =>
      'Luego escribes el monto o concepto correcto; se guarda enlazado al anulado.';

  @override
  String get botonAnular => 'Anular';

  @override
  String get gastoAnulado => 'Gasto anulado.';

  @override
  String get gastoAnuladoCorregido => 'Gasto anulado y corrección registrada.';

  @override
  String gastoAnuladoEtiqueta(String fecha, String motivo) {
    return 'Anulado · $motivo · $fecha';
  }

  @override
  String gastoAnuladoSinFecha(String motivo) {
    return 'Anulado · $motivo';
  }

  @override
  String get gastoCorrigeA => 'Corrige un gasto anulado';

  @override
  String gastoNoAnulado(String error) {
    return 'No se anuló: $error';
  }

  @override
  String get gastosFinalizado =>
      'El evento ya terminó: no se agregan gastos nuevos, pero puedes anular uno y registrar su corrección.';

  @override
  String get finanzasPorMes => 'Finanzas por mes';

  @override
  String get verPorMes => 'Ver por mes';

  @override
  String get pestanaGananciaEventos => 'Ganancia por eventos';

  @override
  String get pestanaCobradoMes => 'Cobrado en el mes';

  @override
  String get pestanaPorConciliar => 'Pendientes';

  @override
  String gananciaEventosMesAyuda(String mes) {
    return 'Ganancia por eventos del mes: eventos Confirmados o Finalizados con fecha en $mes, lo cobrado de cada uno menos sus gastos (sin los anulados), aunque el dinero llegara otro mes.';
  }

  @override
  String cobradoMesAyuda(String mes) {
    return 'Pagos recibidos en $mes según su fecha, de cualquier evento: incluye anticipos de eventos de otros meses.';
  }

  @override
  String conciliarMesAyuda(String mes) {
    return 'Pendientes / por conciliar: reservas de $mes con saldo y cotizaciones cuya fecha ya pasó.';
  }

  @override
  String sinEventosMes(String mes) {
    return 'No hay eventos Confirmados ni Finalizados en $mes.';
  }

  @override
  String sinPagosMes(String mes) {
    return 'No se registraron pagos en $mes.';
  }

  @override
  String sinConciliarMes(String mes) {
    return 'Nada por conciliar en $mes.';
  }

  @override
  String reservasConSaldo(String saldo) {
    return 'Reservas con saldo: $saldo';
  }

  @override
  String get cotizacionesVencidas => 'Cotizaciones con fecha pasada';

  @override
  String pagoDeEvento(String fecha, String evento) {
    return '$fecha · Evento del $evento';
  }

  @override
  String eventoGananciaDetalle(String fecha, String cobrado, String gastos) {
    return '$fecha · Cobrado $cobrado · Gastos $gastos';
  }

  @override
  String get cifraOculta => 'Oculto';

  @override
  String get maquetaAdornos => 'Adornos rápidos';

  @override
  String get adornoNuevo => 'Nuevo adorno';

  @override
  String get adornoTipo => 'Tipo';

  @override
  String get adornoColores => 'Colores (uno o dos)';

  @override
  String get adornoModo => 'Cómo cuenta en la cotización';

  @override
  String get adornoRamo => 'Ramo de flores';

  @override
  String get adornoRacimo => 'Racimo de globos';

  @override
  String get adornoColumna => 'Columna de globos';

  @override
  String get adornoGuirnalda => 'Guirnalda de globos';

  @override
  String get adornoLazo => 'Lazo';

  @override
  String get colorAzulNoche => 'Azul noche';

  @override
  String get colorLila => 'Lila suave';

  @override
  String get colorMenta => 'Menta';

  @override
  String get colorAmbar => 'Ámbar';

  @override
  String get colorCoral => 'Coral';

  @override
  String get colorBlanco => 'Blanco';

  @override
  String get adornoModoVisual => 'Solo visual (\$0)';

  @override
  String get adornoModoEnlazado => 'Artículo del catálogo';

  @override
  String get adornoModoEstimado => 'Precio estimado';

  @override
  String get adornoModoVisualAyuda =>
      'Se ve en la maqueta y en la imagen, pero no suma ni pasa a la cotización.';

  @override
  String get adornoModoEnlazadoAyuda =>
      'Cuenta como una unidad del artículo, con su precio y su stock del día.';

  @override
  String get adornoModoEstimadoAyuda =>
      'Suma al presupuesto y llega a la cotización marcado como precio estimado.';

  @override
  String get adornoArticulo => 'Artículo';

  @override
  String get adornoSinArticulos =>
      'Aún no hay artículos activos en el catálogo.';

  @override
  String get adornoPrecio => 'Precio estimado por unidad';

  @override
  String get adornoFaltaColor => 'Elige uno o dos colores.';

  @override
  String get adornoFaltaArticulo => 'Elige el artículo del catálogo.';

  @override
  String get adornoFaltaPrecio =>
      'Escribe un precio mayor que \$0 y hasta \$1.000.000,00.';

  @override
  String get adornoColocar => 'Colocar';

  @override
  String get adornoSoloVisual => 'Solo dibujo';

  @override
  String get precioEstimadoEtiqueta => 'Precio estimado';

  @override
  String get confirmarPrecio => 'Confirmar precio';

  @override
  String get confirmarPrecioAyuda =>
      'Escribe el precio final: la línea deja de estar marcada como estimada.';

  @override
  String get precioConfirmado => 'Precio confirmado.';

  @override
  String get adornoConLazo => 'Con lazo';

  @override
  String get adornoConLazoAyuda =>
      'Añade un lazo del segundo color en la base.';

  @override
  String get exportarTitulo => '¿Cómo quieres compartir la maqueta?';

  @override
  String get exportarJpeg => 'Imagen para WhatsApp';

  @override
  String get exportarJpegAyuda =>
      'JPEG de 1080 px con tu logo y el nombre del negocio.';

  @override
  String get exportarPdf => 'Plano en PDF A4';

  @override
  String get exportarPdfAyuda =>
      'Ficha con cantidades, acabados, medidas y ubicación de cada elemento.';

  @override
  String get exportarMedidasAyuda =>
      'Medidas del espacio (opcionales). Sin ellas, la ficha indica solo la zona de cada elemento.';

  @override
  String get exportarAncho => 'Ancho';

  @override
  String get exportarFondo => 'Fondo';

  @override
  String get exportarMedidaInvalida =>
      'Escribe metros entre 0,5 y 200, por ejemplo 6,5.';

  @override
  String get exportarGenerarPdf => 'Generar PDF';

  @override
  String get maquetaNoGeneraPdf =>
      'No se pudo generar el PDF. Inténtalo de nuevo.';

  @override
  String get planoTitulo => 'Plano de la decoración';

  @override
  String planoTituloDocumento(String negocio) {
    return 'Plano · $negocio';
  }

  @override
  String get planoSinMedidas =>
      'Sin medidas del espacio: la ubicación se indica por zonas.';

  @override
  String planoMedidas(String medidas) {
    return 'Espacio: $medidas. Medidas aproximadas, como guía visual; no es un plano técnico.';
  }

  @override
  String planoAnchoEspacio(String metros) {
    return '$metros de ancho';
  }

  @override
  String planoFondoEspacio(String metros) {
    return '$metros de fondo';
  }

  @override
  String get planoEspacioTitulo => 'Maqueta del espacio';

  @override
  String get planoAdornosTitulo => 'Adornos (capa adicional)';

  @override
  String get planoSinEspacio =>
      'Aún no hay artículos del espacio en la maqueta.';

  @override
  String get planoColElemento => 'Elemento';

  @override
  String get planoColCantidad => 'Cant.';

  @override
  String get planoColAcabado => 'Acabado';

  @override
  String get planoColMedida => 'Medida';

  @override
  String get planoColUbicacion => 'Ubicación propuesta';

  @override
  String get planoColSubtotal => 'Subtotal';

  @override
  String get planoDelCatalogo => 'Del catálogo';

  @override
  String get planoPiezaPropia => 'Pieza propia';

  @override
  String get planoConLazo => 'con lazo';

  @override
  String planoAncho(String metros) {
    return '≈ $metros de ancho';
  }

  @override
  String planoDesdeIzquierda(String metros) {
    return '$metros desde la izquierda';
  }

  @override
  String planoDesdeFondo(String metros) {
    return '$metros desde el fondo';
  }

  @override
  String get zonaFondo => 'Fondo';

  @override
  String get zonaCentro => 'Centro';

  @override
  String get zonaFrente => 'Frente';

  @override
  String get ladoIzquierda => 'izquierda';

  @override
  String get ladoDerecha => 'derecha';

  @override
  String get planoArticulos => 'Artículos';

  @override
  String get planoEnvio => 'Envío y montaje';

  @override
  String get planoTotal => 'Total';

  @override
  String get planoPresupuesto => 'Presupuesto del cliente';

  @override
  String planoNotaEstimado(String etiqueta) {
    return '($etiqueta): precio por confirmar con el negocio.';
  }
}
