import 'dart:convert';

/// Hoja de ruta para ayudantes (DERCAS 14.2, v2.16): checklist operativo
/// de cada evento y mensaje de indicaciones **sin precios ni ganancias**.
/// El checklist se guarda solo en el teléfono (no es parte de Firestore).
class TareaRuta {
  const TareaRuta(this.texto, {this.hecha = false});

  final String texto;
  final bool hecha;

  TareaRuta copiar({String? texto, bool? hecha}) => TareaRuta(texto ?? this.texto, hecha: hecha ?? this.hecha);

  Map<String, Object> aMapa() => {'texto': texto, 'hecha': hecha};

  static TareaRuta? desdeMapa(Object? m) {
    if (m is! Map) return null;
    final texto = m['texto'];
    if (texto is! String || texto.trim().isEmpty) return null;
    return TareaRuta(texto, hecha: m['hecha'] == true);
  }
}

class HojaRuta {
  const HojaRuta({this.tareas = const [], this.horaLlegada = '', this.cerradoEn = ''});

  final List<TareaRuta> tareas;

  /// Hora de llegada para el ayudante (`HH:MM`), opcional. El evento no
  /// tiene campo de hora en Firestore (DERCAS 22.1).
  final String horaLlegada;

  /// Cierre rápido (v2.18): fecha y hora ISO en que el dueño marcó el
  /// evento como recogido o cerrado; '' si sigue abierto. Solo en el
  /// teléfono: no cambia el `estado` del evento en Firestore.
  final String cerradoEn;

  bool get cerrado => cerradoEn.isNotEmpty;

  static const maxTareas = 50;
  static const maxTexto = 80;

  int get hechas => tareas.where((t) => t.hecha).length;

  /// Porcentaje entero completado (0 si no hay tareas).
  int get porcentaje => tareas.isEmpty ? 0 : hechas * 100 ~/ tareas.length;

  double get fraccion => tareas.isEmpty ? 0 : hechas / tareas.length;

  HojaRuta copiar({List<TareaRuta>? tareas, String? horaLlegada, String? cerradoEn}) => HojaRuta(
        tareas: tareas ?? this.tareas,
        horaLlegada: horaLlegada ?? this.horaLlegada,
        cerradoEn: cerradoEn ?? this.cerradoEn,
      );

  String aJson() => jsonEncode({
        'tareas': [for (final t in tareas) t.aMapa()],
        'horaLlegada': horaLlegada,
        if (cerrado) 'cerradoEn': cerradoEn,
      });

  /// Lee lo guardado; ante cualquier dato dañado devuelve una hoja vacía.
  static HojaRuta desdeJson(String? texto) {
    if (texto == null || texto.isEmpty) return const HojaRuta();
    try {
      final m = jsonDecode(texto);
      if (m is! Map) return const HojaRuta();
      final lista = m['tareas'];
      final hora = m['horaLlegada'];
      final cerrado = m['cerradoEn'];
      return HojaRuta(
        tareas: [
          if (lista is List)
            for (final t in lista.take(maxTareas)) ?TareaRuta.desdeMapa(t),
        ],
        horaLlegada: hora is String && ValidacionHojaRuta.hora(hora) == null ? hora : '',
        cerradoEn: cerrado is String && DateTime.tryParse(cerrado) != null ? cerrado : '',
      );
    } catch (_) {
      return const HojaRuta();
    }
  }

  /// Tareas sugeridas a partir de los artículos del evento (sin precios).
  static List<TareaRuta> sugeridas(List<String> articulos) => [
        const TareaRuta('Confirmar hora y dirección con el cliente'),
        for (final a in articulos) TareaRuta(_corto('Alistar y cargar $a')),
        const TareaRuta('Montaje en el lugar'),
        const TareaRuta('Retiro y conteo de artículos'),
      ];

  static String _corto(String t) => t.length <= maxTexto ? t : '${t.substring(0, maxTexto - 1)}…';
}

class ValidacionHojaRuta {
  ValidacionHojaRuta._();

  static String? tarea(String texto) {
    final t = texto.trim();
    if (t.isEmpty) return 'Escribe la tarea.';
    if (t.length > HojaRuta.maxTexto) return 'Máximo ${HojaRuta.maxTexto} caracteres.';
    return null;
  }

  /// `HH:MM` de 24 horas, o vacío.
  static String? hora(String texto) {
    final t = texto.trim();
    if (t.isEmpty) return null;
    final m = RegExp(r'^([01]?\d|2[0-3]):([0-5]\d)$').firstMatch(t);
    return m == null ? 'Usa el formato 24 h, por ejemplo 15:30.' : null;
  }

  /// Hora que el asistente de voz deja en las notas ("Hora: 17:00", F13).
  static String horaDeNotas(String notas) =>
      RegExp(r'Hora: ([01]\d|2[0-3]):([0-5]\d)').firstMatch(notas)?.group(0)?.substring(6) ?? '';

  /// Hora de servicio de catering (v2.18): escribe o reemplaza "Hora: HH:MM"
  /// al inicio de las notas, el mismo formato que lee la hoja de ruta.
  /// Con [hora] vacía la quita.
  static String conHora(String notas, String hora) {
    final sin = notas.replaceFirst(RegExp(r'Hora: ([01]\d|2[0-3]):[0-5]\d\s*'), '').trim();
    if (hora.isEmpty) return sin;
    return sin.isEmpty ? 'Hora: $hora' : 'Hora: $hora\n$sin';
  }
}

/// Datos operativos que se comparten con el ayudante. A propósito **no**
/// tiene campos de dinero: el mensaje nunca puede llevar precios, totales,
/// pagos, saldos, gastos ni ganancias.
/// Etiquetas de las indicaciones; por defecto en español (DERCAS 19.8).
class EtiquetasIndicaciones {
  const EtiquetasIndicaciones({
    this.titulo = 'Indicaciones del evento',
    this.cliente = 'Cliente',
    this.telefono = 'Teléfono',
    this.fecha = 'Fecha',
    this.hora = 'Hora de llegada',
    this.lugar = 'Lugar',
    this.direccion = 'Dirección',
    this.mapa = 'Mapa',
    this.articulos = 'Artículos',
    this.notas = 'Notas especiales',
    this.pendientes = 'Por hacer',
  });

  final String titulo, cliente, telefono, fecha, hora, lugar, direccion, mapa, articulos, notas, pendientes;
}

class IndicacionesAyudante {
  const IndicacionesAyudante({
    required this.nombreNegocio,
    required this.clienteNombre,
    required this.telefonoCliente,
    required this.fechaTexto,
    required this.horaLlegada,
    required this.lugar,
    required this.direccion,
    required this.articulos,
    required this.notas,
    required this.pendientes,
    this.latitud,
    this.longitud,
  });

  final String nombreNegocio;
  final String clienteNombre;
  final String telefonoCliente;
  final String fechaTexto;
  final String horaLlegada;
  final String lugar;
  final String direccion;

  /// Desglose sin precio ("50 Sillas", "5 Carpas × 2 días").
  final List<String> articulos;
  final String notas;

  /// Tareas del checklist que aún no se completan.
  final List<String> pendientes;
  final double? latitud;
  final double? longitud;

  /// Enlace universal gratuito de Google Maps (F12), sin API key ni
  /// facturación: con coordenadas marca el punto; si no, busca la dirección.
  /// https://developers.google.com/maps/documentation/urls/get-started
  static String? enlaceMapa({double? latitud, double? longitud, String direccion = ''}) {
    final d = direccion.trim();
    final consulta = latitud != null && longitud != null ? '$latitud,$longitud' : d;
    if (consulta.isEmpty) return null;
    return Uri.https('www.google.com', '/maps/search/', {'api': '1', 'query': consulta}).toString();
  }

  /// Notas sin la línea de hora que deja el asistente (ya va aparte).
  static String _notasLimpias(String notas) => notas
      .replaceAll(RegExp(r'(?:\s*·\s*)?Hora: \d{2}:\d{2}'), '')
      .trim();

  String mensaje([EtiquetasIndicaciones e = const EtiquetasIndicaciones()]) {
    final b = StringBuffer();
    void linea(String etiqueta, String valor) {
      if (valor.trim().isNotEmpty) b.writeln('$etiqueta: ${valor.trim()}');
    }

    b.writeln(nombreNegocio.trim().isEmpty ? '*${e.titulo}*' : '*${e.titulo} · ${nombreNegocio.trim()}*');
    linea(e.cliente, clienteNombre);
    linea(e.telefono, telefonoCliente);
    linea(e.fecha, fechaTexto);
    linea(e.hora, horaLlegada);
    linea(e.lugar, lugar);
    linea(e.direccion, direccion);
    final mapa = enlaceMapa(
      latitud: latitud,
      longitud: longitud,
      direccion: [direccion.trim(), lugar.trim()].where((t) => t.isNotEmpty).join(', '),
    );
    if (mapa != null) b.writeln('${e.mapa}: $mapa');
    if (articulos.isNotEmpty) {
      b
        ..writeln()
        ..writeln('*${e.articulos}*');
      for (final a in articulos) {
        b.writeln('• $a');
      }
    }
    final n = _notasLimpias(notas);
    if (n.isNotEmpty) {
      b
        ..writeln()
        ..writeln('*${e.notas}*')
        ..writeln(n);
    }
    if (pendientes.isNotEmpty) {
      b
        ..writeln()
        ..writeln('*${e.pendientes}*');
      for (final p in pendientes) {
        b.writeln('☐ $p');
      }
    }
    return b.toString().trimRight();
  }
}
