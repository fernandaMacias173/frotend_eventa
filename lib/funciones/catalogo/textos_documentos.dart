// Textos fijos del flyer, las tarjetas para Estados y el catálogo PDF en el
// idioma del documento (DERCAS 19.8). Se llaman con los textos del idioma
// elegido en la vista previa; fechas y dinero lo siguen con
// IdiomaActual.enIdioma. Lo que escribió el dueño va tal cual.
import '../../core/idioma.dart';
import '../../core/utilidades/fechas.dart';
import '../../l10n/textos.dart';
import '../../logica/flyer.dart';
import '../../logica/tarjetas_estado.dart';

String cintaAnuncio(Textos t, TipoAnuncio a) => switch (a) {
      TipoAnuncio.agendaAbierta => t.docCintaAgenda,
      TipoAnuncio.promocion => t.docCintaPromocion,
      TipoAnuncio.aviso => t.docCintaAviso,
    };

String subtituloAnuncio(Textos t, TipoAnuncio a) => switch (a) {
      TipoAnuncio.agendaAbierta => t.docSubtituloAgenda,
      TipoAnuncio.promocion => t.docSubtituloPromocion,
      TipoAnuncio.aviso => t.docSubtituloAviso,
    };

/// Eslogan vacío: el subtítulo del tipo de anuncio (como Flyers.eslogan).
String esloganDocumento(Textos t, String escrito, TipoAnuncio a) {
  final e = escrito.trim().replaceAll(RegExp(r'\s+'), ' ');
  return e.isEmpty ? subtituloAnuncio(t, a) : e;
}

String cintaTarjeta(Textos t, TipoTarjeta k) => switch (k) {
      TipoTarjeta.noDisponible => t.docCintaNoDisponible,
      TipoTarjeta.ultimosCupos => t.docCintaUltimosCupos,
      TipoTarjeta.semana => t.docCintaSemana,
    };

String titularTarjeta(Textos t, TipoTarjeta k) => switch (k) {
      TipoTarjeta.noDisponible => t.docTitularNoDisponible,
      TipoTarjeta.ultimosCupos => t.docTitularUltimosCupos,
      TipoTarjeta.semana => t.docTitularSemana,
    };

String fraseTarjeta(Textos t, TipoTarjeta k) => switch (k) {
      TipoTarjeta.noDisponible => t.docFraseNoDisponible,
      TipoTarjeta.ultimosCupos => t.docFraseUltimosCupos,
      TipoTarjeta.semana => t.docFraseSemana,
    };

/// Texto que acompaña al color del día (nunca solo color).
String etiquetaCupo(Textos t, DiaCupo d) => d.lleno ? t.docAgotado : t.docUltimosCupos;

/// "WhatsApp 0991234567" o, sin teléfono, la invitación a escribir.
String contactoWhatsapp(Textos t, String telefono) =>
    telefono.isEmpty ? t.docEscribenos : 'WhatsApp $telefono';

(int, int)? _diaMes(String clave) {
  final p = clave.split('-');
  if (p.length != 3) return null;
  final m = int.tryParse(p[1]), d = int.tryParse(p[2]);
  if (m == null || d == null || m < 1 || m > 12) return null;
  return (d, m);
}

/// Rango de fechas del aviso: en español como Flyers.textoFechas; en inglés
/// `December 20`, `December 20–24` o `December 28 – January 3`.
String fechasDocumento(String desde, String hasta) {
  if (!IdiomaActual.ingles) return Flyers.textoFechas(desde, hasta);
  final a = _diaMes(desde), b = _diaMes(hasta);
  if (a == null || b == null) return '';
  if (desde == hasta) return '${Fechas.nombreMes(a.$2)} ${a.$1}';
  if (a.$2 == b.$2) return '${Fechas.nombreMes(a.$2)} ${a.$1}–${b.$1}';
  return '${Fechas.nombreMes(a.$2)} ${a.$1} – ${Fechas.nombreMes(b.$2)} ${b.$1}';
}

/// "Sáb 20 dic" o, en inglés, "Sat Dec 20".
String diaCortoDocumento(String clave) {
  if (!IdiomaActual.ingles) return TarjetasEstado.diaCorto(clave);
  final p = clave.split('-');
  if (p.length != 3) return clave;
  final d = DateTime.utc(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
  const dias = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  return '${dias[d.weekday - 1]} ${Fechas.nombreMes(d.month).substring(0, 3)} ${d.day}';
}
