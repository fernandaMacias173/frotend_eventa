// Textos de la Agenda en el idioma elegido (DERCAS 19.8, v2.32). La lógica
// conserva sus textos en español (voz, PDF y pruebas); aquí se muestran los
// de los .arb. Lo que se guarda (estado, notas de pago) no cambia.
import '../../datos/servicios/ubicacion_gps.dart';
import '../../l10n/textos.dart';
import '../../logica/cotizacion.dart';
import '../../logica/etiqueta_dia.dart';
import '../../logica/hoja_ruta.dart';
import '../../logica/ocupacion_dia.dart';

/// Nombre visible del estado de un evento (DERCAS 15).
String estadoEvento(Textos t, String estado) => switch (estado) {
      EstadosEvento.borrador => t.estadoBorrador,
      EstadosEvento.enviado => t.estadoEnviada,
      EstadosEvento.reservaParcial => t.estadoReservaParcial,
      EstadosEvento.confirmado => t.estadoConfirmada,
      EstadosEvento.finalizado => t.estadoFinalizada,
      EstadosEvento.cancelado => t.estadoCancelada,
      _ => EstadosEvento.etiquetas[estado] ?? estado,
    };

/// Semáforo del día: el texto que acompaña siempre al color (DERCAS 14).
String nivelDia(Textos t, OcupacionDia d) => d.conflicto
    ? t.nivelConflicto
    : switch (d.nivel) {
        NivelDia.verde => t.nivelDisponible,
        NivelDia.amarillo => t.nivelCasiLleno,
        NivelDia.rojo => t.nivelLleno,
      };

/// Lo que lee el lector de pantalla para un día del calendario.
String resumenDia(Textos t, OcupacionDia? d) {
  if (d == null) return t.diaSinEventos;
  final nivel = nivelDia(t, d);
  if (d.eventosActivos == 0) return t.diaAlquilerEnCurso(nivel);
  return d.eventosActivos == 1 ? t.diaUnEvento(nivel) : t.diaEventos(nivel, '${d.eventosActivos}');
}

/// Etiqueta corta del día. Las palabras clave detectadas se traducen; si la
/// etiqueta sale de las notas o de un artículo, es un dato del negocio.
String etiquetaDia(Textos t, EtiquetaDia e) {
  final texto = switch (e.texto) {
        'XV Años' => t.etiquetaXv,
        'Boda' => t.etiquetaBoda,
        'Baby shower' => t.etiquetaBabyShower,
        'Revelación' => t.etiquetaRevelacion,
        'Cumple' => t.etiquetaCumple,
        'Bautizo' => t.etiquetaBautizo,
        'Comunión' => t.etiquetaComunion,
        'Confirmación' => t.etiquetaConfirmacion,
        'Graduación' => t.etiquetaGraduacion,
        'Aniversario' => t.etiquetaAniversario,
        'Despedida' => t.etiquetaDespedida,
        'Corporativo' => t.etiquetaCorporativo,
        'Navidad' => t.etiquetaNavidad,
        'Pastel' => t.etiquetaPastel,
        'Bocaditos' => t.etiquetaBocaditos,
        'Catering' => t.etiquetaCatering,
        'Fiesta' => t.etiquetaFiesta,
        'Evento' => t.etiquetaEvento,
        final otro => otro,
      };
  return e.extra == 0 ? texto : '$texto +${e.extra}';
}

/// "2 días", "3 horas" (mismas reglas que ModalidadCobro.duracion).
String duracionLinea(Textos t, String regla, int n) => regla == 'dia'
    ? (n == 1 ? t.duracionDia('$n') : t.duracionDias('$n'))
    : (n == 1 ? t.duracionHora('$n') : t.duracionHoras('$n'));

/// `50 Bocadillos` o `5 Carpas × 2 days` (como ModalidadCobro.desglose).
String desgloseLinea(Textos t, LineaCotizacion l) {
  final base = '${l.cantidad} ${l.nombre}';
  return l.usaDuracion ? '$base × ${duracionLinea(t, l.reglaCobro, l.duracion)}' : base;
}

String metodoPago(Textos t, String metodo) => switch (metodo) {
      MetodosPago.efectivo => t.metodoEfectivo,
      MetodosPago.transferencia => t.metodoTransferencia,
      _ => t.metodoSinEspecificar,
    };

/// Las notas automáticas de un pago se guardan en español; se muestran
/// traducidas. Una nota escrita por el dueño no se traduce.
String notaPago(Textos t, String nota) => switch (nota) {
      'Saldo' => t.pagoNotaSaldo,
      'Abono' => t.pagoNotaAbono,
      _ => nota,
    };

String fallaGps(Textos t, FallaUbicacion f) => switch (f) {
      FallaUbicacion.servicioApagado => t.gpsApagado,
      FallaUbicacion.permisoDenegado => t.gpsSinPermiso,
      FallaUbicacion.permisoBloqueado => t.gpsBloqueado,
      FallaUbicacion.sinSenal => t.gpsSinSenal,
    };

/// Mismas reglas que ValidacionHojaRuta.tarea.
String? validarTarea(Textos t, String texto) {
  if (ValidacionHojaRuta.tarea(texto) == null) return null;
  return texto.trim().isEmpty ? t.tareaEscribe : t.recordatorioMaximo('${HojaRuta.maxTexto}');
}

/// Mismas reglas que ValidacionHojaRuta.hora.
String? validarHora(Textos t, String texto) => ValidacionHojaRuta.hora(texto) == null ? null : t.horaFormato;
