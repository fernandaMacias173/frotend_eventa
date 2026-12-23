// Textos de la navegación y del Dashboard en el idioma elegido (DERCAS 19.8,
// v2.32). La lógica (logica/) es Dart puro y conserva sus textos en español
// para el asistente; aquí la interfaz arma los suyos desde los .arb.
import '../../../core/utilidades/dinero.dart';
import '../../../core/utilidades/fechas.dart';
import '../../../l10n/textos.dart';
import '../../../logica/alertas.dart';
import '../../../logica/conexion.dart';
import '../../../logica/perfil_rubro.dart';
import '../../../logica/plan_notificaciones.dart' show TextosNotificaciones, ValidacionRecordatorio;

/// Etiquetas cortas de la barra inferior, en el orden de las pestañas.
List<String> etiquetasDestinos(Textos t) => [t.navInicio, t.navAgenda, t.navCotizador, t.navCatalogo, t.navClientes];

/// Títulos completos de cada pestaña (cabecera, menú lateral y lector de pantalla).
List<String> titulosDestinos(Textos t) => [t.navInicio, t.navAgenda, t.navCotizador, t.tituloCatalogo, t.tituloClientes];

/// Guía breve de cada pestaña, en el mismo orden.
List<String> guiasDestinos(Textos t) => [t.guiaInicio, t.guiaAgenda, t.guiaCotizador, t.guiaCatalogo, t.guiaClientes];

/// "Hoy", "Mañana", "En N días" o la fecha.
String cuandoTraducido(Textos t, String fechaClave, String hoy) => switch (Alertas.diasHasta(fechaClave, hoy)) {
      0 => t.cuandoHoy,
      1 => t.cuandoManana,
      final int n => t.cuandoEnDias('$n'),
      null => Fechas.legible(fechaClave),
    };

/// Título y detalle de una alerta del Dashboard.
(String, String) textoAlerta(Textos t, Alerta a, String hoy) => switch (a.tipo) {
      TipoAlerta.conflicto when a.produccion => (
          t.alertaConflictoProduccion(Fechas.legible(a.fechaClave)),
          t.alertaConflictoProduccionDetalle('${a.cantidad}', '${a.limite}'),
        ),
      TipoAlerta.conflicto => (
          t.alertaConflictoStock(Fechas.legible(a.fechaClave)),
          t.alertaConflictoStockDetalle(a.articulo ?? t.alertaUnArticulo, '${a.cantidad}', '${a.limite}'),
        ),
      // El título del recordatorio lo escribió el dueño: no se traduce.
      TipoAlerta.recordatorioHoy => (a.titulo, t.alertaParaHoy),
      TipoAlerta.recordatorioVencido => (a.titulo, t.alertaVencidoDesde(Fechas.legible(a.fechaClave))),
      TipoAlerta.saldoPendiente => (
          t.alertaCobrarSaldo(a.cliente, Dinero.formatear(a.centavos)),
          t.alertaCobrarSaldoDetalle(
            cuandoTraducido(t, a.fechaClave, hoy).toLowerCase(),
            Fechas.legible(a.fechaClave),
          ),
        ),
      TipoAlerta.eventoProximo => (
          t.alertaEventoProximo(cuandoTraducido(t, a.fechaClave, hoy), a.cliente),
          Fechas.larga(a.fechaClave),
        ),
    };

/// Mensaje del indicador de conexión (DERCAS 16).
String mensajeConexion(Textos t, EstadoConexion e) => switch (e) {
      EstadoConexion.enLinea => '',
      EstadoConexion.sinConexion => t.conexionSinRed,
      EstadoConexion.sincronizando => t.conexionSincronizando,
      EstadoConexion.sincronizado => t.conexionSincronizado,
      EstadoConexion.pendiente => t.conexionPendiente,
    };

/// "Recogido"/"Cerrado" según el rubro (alquiler o servicio).
String estadoCierre(Textos t, String rubro) => PerfilRubro.seRecoge(rubro) ? t.cierreRecogido : t.cierreCerrado;

/// "Marcar recogido"/"Marcar cerrado" según el rubro.
String accionCierre(Textos t, String rubro) =>
    PerfilRubro.seRecoge(rubro) ? t.cierreMarcarRecogido : t.cierreMarcarCerrado;

/// Atajos del formulario de recordatorio (DERCAS 9).
List<String> sugerenciasRecordatorio(Textos t) =>
    [t.recordatorioSugerencia1, t.recordatorioSugerencia2, t.recordatorioSugerencia3];

/// Misma regla que ValidacionRecordatorio.titulo, con el mensaje traducido.
String? validarRecordatorio(Textos t, String texto) {
  final v = texto.trim();
  if (v.isEmpty) return t.recordatorioVacio;
  if (v.length > ValidacionRecordatorio.maxTitulo) return t.recordatorioMaximo('${ValidacionRecordatorio.maxTitulo}');
  return null;
}

/// Notificaciones del teléfono en el idioma elegido. Al cambiar de idioma el
/// plan cambia y el servicio las reprograma.
class TextosNotificacionesApp extends TextosNotificaciones {
  const TextosNotificacionesApp(this.t);

  final Textos t;

  @override
  String recordatorio() => t.notifRecordatorio;
  @override
  String eventoDe(String cliente) => t.notifEventoDe(cliente);
  @override
  String vispera(String cliente) => t.notifVispera(cliente);
  @override
  String visperaDetalle() => t.notifVisperaDetalle;
  @override
  String saldo(String cliente) => t.notifSaldo(cliente);
  @override
  String saldoDetalle(String monto, String fecha) => t.notifSaldoDetalle(monto, fecha);
}
