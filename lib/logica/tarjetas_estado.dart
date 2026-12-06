/// Tarjetas visuales 1:1 para Estados de WhatsApp (DERCAS 12.4, RF-08, F11).
///
/// Lógica pura: sin Flutter ni Firebase. Las tarjetas usan plantillas
/// cerradas (sin editor libre) y datos reales: los días bloqueados y el
/// semáforo de la Agenda (14) y los ítems activos del catálogo.
library;

import '../core/utilidades/fechas.dart';
import 'flyer.dart' show Flyers;
import 'ocupacion_dia.dart';

/// Los tres casos de 12.4.
enum TipoTarjeta {
  noDisponible('Fechas no disponibles', 'FECHAS NO DISPONIBLES', 'Agenda completa', 'Gracias por preferirnos. Escríbenos para otras fechas.'),
  ultimosCupos('Últimos cupos', 'ÚLTIMOS CUPOS', '¡Quedan pocas fechas!', '¡Reserva antes de que se llenen!'),
  semana('Paquetes de la semana', 'ESTA SEMANA', 'Lo mejor de la semana', 'Pide el tuyo por WhatsApp');

  const TipoTarjeta(this.nombre, this.cinta, this.titular, this.frase);

  /// Etiqueta del selector.
  final String nombre;

  /// Texto de la cinta de la tarjeta.
  final String cinta;

  /// Titular grande fijo de la plantilla.
  final String titular;

  /// Frase de apoyo fija de la plantilla.
  final String frase;
}

/// Plantillas cerradas: solo cambian los datos (19.3).
enum PlantillaTarjeta {
  menta('Menta'),
  noche('Noche'),
  lila('Lila');

  const PlantillaTarjeta(this.nombre);
  final String nombre;

  /// Fondo Azul noche: texto Blanco. En las demás, texto Azul noche.
  bool get oscura => this == PlantillaTarjeta.noche;
}

/// Rango de días seguidos (`AAAA-MM-DD`).
class RangoDias {
  const RangoDias(this.desde, this.hasta);
  final String desde;
  final String hasta;

  /// "Del 20 al 24 de diciembre" o "El 20 de diciembre".
  String get texto => Flyers.textoFechas(desde, hasta);

  @override
  bool operator ==(Object other) => other is RangoDias && other.desde == desde && other.hasta == hasta;

  @override
  int get hashCode => Object.hash(desde, hasta);

  @override
  String toString() => '$desde..$hasta';
}

/// Día casi lleno (o lleno) del semáforo.
class DiaCupo {
  const DiaCupo(this.fechaClave, this.nivel);
  final String fechaClave;
  final NivelDia nivel;

  bool get lleno => nivel == NivelDia.rojo;

  /// Texto que acompaña al color (nunca solo color).
  String get etiqueta => lleno ? 'Agotado' : 'Últimos cupos';
}

class TarjetasEstado {
  TarjetasEstado._();

  /// Lienzo lógico 360 × 360 capturado con `pixelRatio` 3 → PNG 1080 × 1080.
  static const lado = 1080;
  static const ladoLogico = 360.0;
  static const pixelRatio = 3.0;

  /// Días que se miran hacia adelante.
  static const diasBloqueados = 60;
  static const diasCupos = 30;

  /// Máximos que caben legibles en la tarjeta.
  static const maxRangos = 4;
  static const maxDias = 6;
  static const maxItems = 6;

  /// Días en Rojo (bloqueados por stock o producción) desde [hoy], unidos
  /// en rangos de días seguidos. Solo cuentan Reserva parcial y Confirmado,
  /// porque así se calcula el semáforo (RN-02).
  static List<RangoDias> rangosBloqueados(
    Map<String, OcupacionDia> ocupacion, {
    required String hoy,
    int dias = diasBloqueados,
  }) {
    final limite = Fechas.sumarDias(hoy, dias);
    final rojos = [
      for (final o in ocupacion.values)
        if (o.nivel == NivelDia.rojo && o.fechaClave.compareTo(hoy) >= 0 && o.fechaClave.compareTo(limite) < 0)
          o.fechaClave,
    ]..sort();
    final rangos = <RangoDias>[];
    for (final d in rojos) {
      if (rangos.isNotEmpty && Fechas.sumarDias(rangos.last.hasta, 1) == d) {
        rangos[rangos.length - 1] = RangoDias(rangos.last.desde, d);
      } else {
        rangos.add(RangoDias(d, d));
      }
    }
    return rangos.take(maxRangos).toList();
  }

  /// Próximos días en Amarillo (casi llenos) y Rojo (agotados) desde [hoy].
  /// Sin ningún Amarillo no hay "últimos cupos" que anunciar: lista vacía.
  static List<DiaCupo> ultimosCupos(
    Map<String, OcupacionDia> ocupacion, {
    required String hoy,
    int dias = diasCupos,
  }) {
    final limite = Fechas.sumarDias(hoy, dias);
    final lista = [
      for (final o in ocupacion.values)
        if (o.nivel != NivelDia.verde && o.fechaClave.compareTo(hoy) >= 0 && o.fechaClave.compareTo(limite) < 0)
          DiaCupo(o.fechaClave, o.nivel),
    ]..sort((a, b) => a.fechaClave.compareTo(b.fechaClave));
    if (!lista.any((d) => !d.lleno)) return const [];
    return lista.take(maxDias).toList();
  }

  /// Agrega o quita un ítem sin pasar de [maxItems]; null si ya está lleno.
  static List<String>? alternar(List<String> elegidos, String id) {
    if (elegidos.contains(id)) return [...elegidos]..remove(id);
    if (elegidos.length >= maxItems) return null;
    return [...elegidos, id];
  }

  /// "Sáb 20 dic" para la lista de días.
  static String diaCorto(String clave) {
    final p = clave.split('-');
    if (p.length != 3) return clave;
    final d = DateTime.utc(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
    const dias = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];
    const meses = ['ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic'];
    return '${dias[d.weekday - 1]} ${d.day} ${meses[d.month - 1]}';
  }

  /// ¿Se puede generar? Mensaje claro si faltan datos reales.
  static String? problema(TipoTarjeta tipo, {required int rangos, required int dias, required int items}) =>
      switch (tipo) {
        TipoTarjeta.noDisponible when rangos == 0 =>
          'No tienes fechas bloqueadas en los próximos $diasBloqueados días.',
        TipoTarjeta.ultimosCupos when dias == 0 =>
          'No hay fechas casi llenas en los próximos $diasCupos días.',
        TipoTarjeta.semana when items == 0 => 'Elige al menos 1 producto o paquete activo.',
        _ => null,
      };

  /// Aviso no bloqueante: ¿ya se generó una tarjeta hoy? (12.4).
  static bool yaGeneradaHoy(String? ultima, String hoy) => ultima == hoy;

  /// `estado_ultimos_cupos_dulces_ana.png` (sin tildes ni espacios).
  static String nombreArchivo(String negocio, TipoTarjeta tipo) {
    final base = Flyers.nombreArchivo(negocio).replaceFirst('flyer_', '');
    final t = switch (tipo) {
      TipoTarjeta.noDisponible => 'no_disponible',
      TipoTarjeta.ultimosCupos => 'ultimos_cupos',
      TipoTarjeta.semana => 'semana',
    };
    return 'estado_${t}_$base';
  }
}
