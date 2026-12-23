// Textos de Perfil, Seguridad, Privacidad y Soporte en el idioma elegido
// (DERCAS 19.8, v2.32). La lógica conserva sus textos en español; aquí se
// aplican las mismas reglas con los mensajes de los .arb. Lo que se guarda
// (rubro, categoría de soporte, prioridad) no cambia: solo cambia lo que se ve.
import '../../../l10n/textos.dart';
import '../../../logica/perfil_rubro.dart';
import '../../../logica/rubros.dart';
import '../../../logica/soporte.dart';
import '../../../logica/soporte_remoto.dart';
import '../../../logica/validacion_perfil.dart';

/// Nombre visible de una opción de rubro (se guarda el nombre en español).
String nombreRubro(Textos t, String rubro) => switch (rubro) {
      'Eventos y Alquiler de Mobiliario' => t.rubroMobiliario,
      'Repostería y Postres' => t.rubroReposteria,
      'Catering y Banquetes' => t.rubroCatering,
      'Decoración' => t.rubroDecoracion,
      Rubros.otro => t.rubroOtro,
      // Un rubro escrito por el dueño es un dato del negocio: no se traduce.
      _ => rubro,
    };

/// Nombre y ayuda del límite de producción diario según el rubro (DERCAS 14).
({String etiqueta, String ayuda}) limiteProduccion(Textos t, String rubro) => switch (PerfilRubro.tipoDe(rubro)) {
      TipoRubro.mobiliario => (etiqueta: t.limiteMontajes, ayuda: t.limiteMontajesMobiliario),
      TipoRubro.decoracion => (etiqueta: t.limiteMontajes, ayuda: t.limiteMontajesDecoracion),
      TipoRubro.reposteria => (etiqueta: t.limitePedidos, ayuda: t.limitePedidosAyuda),
      TipoRubro.catering => (etiqueta: t.limiteBanquetes, ayuda: t.limiteBanquetesAyuda),
      TipoRubro.otro => (etiqueta: t.limiteServicios, ayuda: t.limiteServiciosAyuda),
    };

/// Mismas reglas que ValidacionPerfil.
String? validarObligatorio(Textos t, String? valor) => (valor ?? '').trim().isEmpty ? t.perfilCompletaCampo : null;

String? validarLimite(Textos t, String? valor) => ValidacionPerfil.limite(valor) == null ? null : t.perfilLimiteInvalido;

/// Mismas reglas que Rubros.validarRubro.
String? validarRubro(Textos t, String? valor) {
  final texto = (valor ?? '').trim();
  if (texto.isEmpty) return t.rubroEligeOEscribe;
  if (texto.length > Rubros.maxRubro) return t.maximoCaracteres('${Rubros.maxRubro}');
  return null;
}

/// Mismas reglas que Rubros.anadir, sin añadir: el mensaje si no se puede.
String? errorCategoria(Textos t, List<String> categorias, String nueva) {
  final texto = nueva.trim();
  if (texto.isEmpty) return t.categoriaEscribe;
  if (texto.length > Rubros.maxCategoria) return t.maximoCaracteres('${Rubros.maxCategoria}');
  if (categorias.length >= Rubros.maxCategorias) return t.categoriaMaximo('${Rubros.maxCategorias}');
  if (categorias.any((c) => c.toLowerCase() == texto.toLowerCase())) return t.categoriaRepetida;
  return null;
}

/// Tipos de problema de Soporte, en el orden de CategoriaSoporte.etiquetas.
String categoriaSoporte(Textos t, String clave) => switch (clave) {
      'tecnico' => t.soporteCategoriaTecnico,
      'cobro' => t.soporteCategoriaCobro,
      'acceso' => t.soporteCategoriaAcceso,
      'consulta' => t.soporteCategoriaConsulta,
      _ => CategoriaSoporte.etiquetas[clave] ?? clave,
    };

/// Subtipo técnico (v2.27).
String subtipoTecnico(Textos t, String clave) => switch (clave) {
      'sincronizacion' => t.subtipoSincronizacion,
      'almacenamiento' => t.subtipoAlmacenamiento,
      'red' => t.subtipoRed,
      'otro' => t.subtipoOtro,
      _ => SubtipoTecnico.etiquetas[clave] ?? clave,
    };

String prioridadSoporte(Textos t, String clave) => switch (clave) {
      PrioridadSoporte.critica => t.soportePrioridadCritica,
      PrioridadSoporte.media => t.soportePrioridadMedia,
      PrioridadSoporte.baja => t.soportePrioridadBaja,
      _ => clave,
    };

String ayudaPrioridad(Textos t, String clave) => switch (clave) {
      PrioridadSoporte.critica => t.soportePrioridadCriticaAyuda,
      PrioridadSoporte.media => t.soportePrioridadMediaAyuda,
      _ => t.soportePrioridadBajaAyuda,
    };

String estadoTicket(Textos t, String estado) => switch (estado) {
      'abierto' => t.ticketAbierta,
      'respondido' => t.ticketRespondida,
      'cerrado' => t.ticketCerrada,
      _ => estado,
    };

/// Mismas reglas que ValidacionSoporte.mensaje.
String? validarMensajeSoporte(Textos t, String? v) {
  final texto = (v ?? '').trim();
  if (texto.length < ValidacionSoporte.minMensaje) return t.soporteMensajeCorto('${ValidacionSoporte.minMensaje}');
  if (texto.length > ValidacionSoporte.maxMensaje) return t.recordatorioMaximo('${ValidacionSoporte.maxMensaje}');
  return null;
}

/// Mismas reglas que ValidacionSoporte.telefono.
String? validarTelefonoSoporte(Textos t, String? v) {
  final texto = (v ?? '').trim();
  if (texto.isEmpty) return t.soporteTelefonoVacio;
  if (texto.length > ValidacionSoporte.maxTelefono) return t.recordatorioMaximo('${ValidacionSoporte.maxTelefono}');
  return ValidacionSoporte.telefono(texto) == null ? null : t.soporteTelefonoInvalido;
}
