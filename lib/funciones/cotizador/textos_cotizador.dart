// Textos del Cotizador en el idioma elegido (DERCAS 19.8, v2.32). La lógica
// conserva sus textos en español (voz, PDF y pruebas); aquí se muestran los
// de los .arb. El PDF y los mensajes al cliente se traducen en el paso 4.
import '../../l10n/textos.dart';
import '../../logica/cotizacion.dart';
import '../../logica/perfil_rubro.dart';

/// " / día", " c/u"… (como ModalidadCobro.sufijo).
String sufijoPrecio(Textos t, String regla) => switch (regla) {
      'dia' => t.sufijoDia,
      'hora' => t.sufijoHora,
      'paquete' => t.sufijoPaquete,
      _ => t.sufijoUnidad,
    };

/// Nombre de la modalidad según el rubro (como PerfilRubro.etiquetaModalidad).
String modalidadRubro(Textos t, String regla, String rubro) =>
    switch (PerfilRubro.etiquetaModalidad(regla, rubro)) {
      'Por evento' => t.modalidadPorEvento,
      'Por día / noche' => t.modalidadPorDiaNoche,
      'Por unidad / porción' => t.modalidadPorUnidadPorcion,
      'Por persona / platillo' => t.modalidadPorPersona,
      'Paquete temático' => t.modalidadPaqueteTematico,
      'Por evento / unidad' => t.modalidadPorEventoUnidad,
      'Por jornada / noche' => t.modalidadPorJornada,
      'Paquete (comida, piscina…)' => t.modalidadPaqueteOtro,
      'Por unidad' => t.modalidadPorUnidad,
      'Por día' => t.modalidadPorDia,
      'Por horas' => t.modalidadPorHoras,
      'Por paquete' => t.modalidadPorPaquete,
      final otro => otro,
    };

/// Alerta de capacidad, o null si hay cupo (como alertaCapacidad, DERCAS 14).
String? alertaCapacidadTraducida(Textos t, ResultadoCapacidad r) {
  final partes = <String>[
    if (r.superaProduccion) t.limiteProduccionAlcanzado('${r.pedidosProduccion}', '${r.limiteProduccion}'),
    for (final f in r.faltantesStock.entries) t.stockInsuficiente(f.key, '${f.value}'),
  ];
  return partes.isEmpty ? null : partes.join('\n');
}

/// Mismas reglas que Envio.validar.
String? validarEnvio(Textos t, {required String concepto, required int? centavos}) {
  if (Envio.validar(concepto: concepto, centavos: centavos) == null) return null;
  final c = concepto.trim();
  if (centavos == null || centavos <= 0) return t.envioMontoInvalido;
  if (centavos > Envio.maxCentavos) return t.envioMontoAlto;
  if (c.isEmpty) return t.envioSinConcepto;
  return t.envioConceptoLargo('${Envio.maxConcepto}');
}

/// Insignia de stock libre del día en el Cotizador.
String stockLibreDia(Textos t, int libres) => switch (libres) {
      0 => t.sinStockDia,
      <= 3 => t.ultimasDia('$libres'),
      _ => t.libresDia('$libres'),
    };

/// Concepto del envío en el documento para el cliente: el texto prellenado
/// "Envío y montaje" se guarda en español y se muestra en el idioma del
/// documento (DERCAS 19.8); lo que escribió el dueño va tal cual.
String conceptoEnvio(Textos t, String concepto) =>
    concepto == 'Envío y montaje' ? t.maquetaEnvioMontaje : concepto;
